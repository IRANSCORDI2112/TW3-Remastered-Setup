// FrioTW3 - tons frios para The Witcher 3 (SDR)
// Um unico passe e uma unica leitura de textura por pixel: custo minimo de GPU.

texture FrioTW3_CorTex : COLOR;
sampler FrioTW3_Cor { Texture = FrioTW3_CorTex; };

void FrioTW3_VS(uint id : SV_VertexID, out float4 pos : SV_Position, out float2 uv : TEXCOORD)
{
	uv = float2((id == 2) ? 2.0 : 0.0, (id == 1) ? 2.0 : 0.0);
	pos = float4(uv * float2(2.0, -2.0) + float2(-1.0, 1.0), 0.0, 1.0);
}

uniform float Intensidade <
	ui_type = "slider"; ui_min = 0.0; ui_max = 1.0;
	ui_label = "Intensidade geral";
	ui_tooltip = "0 = imagem original, 1 = efeito completo";
> = 1.0;

uniform float Frieza <
	ui_type = "slider"; ui_min = 0.0; ui_max = 1.0;
	ui_label = "Frieza";
	ui_tooltip = "Temperatura da imagem: quanto maior, mais azulada";
> = 0.55;

uniform float SombrasAzuis <
	ui_type = "slider"; ui_min = 0.0; ui_max = 1.0;
	ui_label = "Sombras azuis";
	ui_tooltip = "Azul-petroleo extra nas sombras";
> = 0.40;

uniform float ProtegerQuentes <
	ui_type = "slider"; ui_min = 0.0; ui_max = 1.0;
	ui_label = "Proteger fogo e pele";
	ui_tooltip = "Mantem o calor de tochas, magias de fogo e rostos";
> = 0.60;

uniform float Saturacao <
	ui_type = "slider"; ui_min = 0.0; ui_max = 1.5;
	ui_label = "Saturacao";
	ui_tooltip = "1 = original, menor = mais sombrio";
> = 0.90;

uniform float Contraste <
	ui_type = "slider"; ui_min = 0.0; ui_max = 1.0;
	ui_label = "Contraste";
	ui_tooltip = "Curva em S suave: preto e branco puros ficam no lugar";
> = 0.15;

float3 FrioTW3_PS(float4 pos : SV_Position, float2 uv : TEXCOORD) : SV_Target
{
	static const float3 PESOS = float3(0.2126, 0.7152, 0.0722);

	float3 original = tex2D(FrioTW3_Cor, uv).rgb;
	float3 c = original;

	// Mascara das cores realmente quentes (fogo, pele), medida na imagem original
	float quente = smoothstep(0.15, 0.50, c.r - c.b) * smoothstep(-0.02, 0.10, c.r - c.g);
	float protecao = 1.0 - ProtegerQuentes * quente;

	// Contraste
	c = lerp(c, c * c * (3.0 - 2.0 * c), Contraste);

	// Balanco de branco em luz quase linear, sem alterar o brilho.
	// Perde forca perto do branco para manter neve, nuvens e textos limpos.
	float3 lin = c * c;
	float brilho = dot(lin, PESOS);
	float forca = Frieza * protecao * (1.0 - 0.6 * smoothstep(0.55, 1.0, brilho));
	float3 frio = lin * lerp(float3(1.0, 1.0, 1.0), float3(0.70, 1.00, 1.45), forca);
	frio *= brilho / max(dot(frio, PESOS), 1e-5);
	c = sqrt(frio);

	// Saturacao: fogo e pele perdem menos cor
	float luma = dot(c, PESOS);
	c = lerp(luma.xxx, c, lerp(1.0, Saturacao, protecao));

	// Azul-petroleo nas sombras, nulo no preto puro
	float sombra = luma * (1.0 - smoothstep(0.10, 0.60, luma));
	c += float3(-0.22, 0.02, 0.30) * (SombrasAzuis * protecao * sombra);

	c = lerp(original, c, Intensidade);

	// Dithering de 1 nivel (8 bits) contra faixas no ceu e na neblina
	float ruido = frac(52.9829189 * frac(dot(pos.xy, float2(0.06711056, 0.00583715))));
	return saturate(c + (ruido - 0.5) / 255.0);
}

technique FrioTW3 <
	ui_label = "Frio TW3";
	ui_tooltip = "Tons frios para The Witcher 3, com custo minimo";
>
{
	pass
	{
		VertexShader = FrioTW3_VS;
		PixelShader = FrioTW3_PS;
	}
}
