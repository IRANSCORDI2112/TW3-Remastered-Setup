// SkyrimTW3 - tons inspirados em Skyrim para The Witcher 3 (SDR)
// Um unico passe e uma unica leitura de textura por pixel: custo minimo de GPU.

texture SkyrimTW3_CorTex : COLOR;
sampler SkyrimTW3_Cor { Texture = SkyrimTW3_CorTex; };

void SkyrimTW3_VS(uint id : SV_VertexID, out float4 pos : SV_Position, out float2 uv : TEXCOORD)
{
	uv = float2((id == 2) ? 2.0 : 0.0, (id == 1) ? 2.0 : 0.0);
	pos = float4(uv * float2(2.0, -2.0) + float2(-1.0, 1.0), 0.0, 1.0);
}

uniform float Intensidade <
	ui_type = "slider"; ui_min = 0.0; ui_max = 1.0;
	ui_label = "Intensidade geral";
	ui_tooltip = "0 = imagem original, 1 = efeito completo";
> = 1.0;

uniform float TomNordico <
	ui_type = "slider"; ui_min = 0.0; ui_max = 1.0;
	ui_label = "Tom nordico";
	ui_tooltip = "Filtro cinza-azulado de Skyrim";
> = 0.55;

uniform float Saturacao <
	ui_type = "slider"; ui_min = 0.0; ui_max = 1.0;
	ui_label = "Saturacao";
	ui_tooltip = "1 = original, menor = mais acinzentado";
> = 0.62;

uniform float Vegetacao <
	ui_type = "slider"; ui_min = 0.0; ui_max = 1.0;
	ui_label = "Vegetacao de tundra";
	ui_tooltip = "Apaga verdes e amarelos, como a relva seca de Skyrim";
> = 0.40;

uniform float LuzDifusa <
	ui_type = "slider"; ui_min = 0.0; ui_max = 1.0;
	ui_label = "Luz difusa";
	ui_tooltip = "Clareia sombras e meios-tons, como em ceu nublado";
> = 0.35;

uniform float ProtegerFogo <
	ui_type = "slider"; ui_min = 0.0; ui_max = 1.0;
	ui_label = "Proteger fogo e pele";
	ui_tooltip = "Mantem o calor de tochas, magias de fogo e rostos";
> = 0.60;

float3 SkyrimTW3_PS(float4 pos : SV_Position, float2 uv : TEXCOORD) : SV_Target
{
	static const float3 PESOS = float3(0.2126, 0.7152, 0.0722);

	float3 original = tex2D(SkyrimTW3_Cor, uv).rgb;
	float3 c = original;

	// Mascara das cores realmente quentes (fogo, pele), medida na imagem original
	float quente = smoothstep(0.15, 0.50, c.r - c.b) * smoothstep(0.02, 0.18, c.r - c.g);
	float protecao = 1.0 - ProtegerFogo * quente;

	// Mascara de verdes e amarelos (relva, folhas, musgo)
	float planta = smoothstep(0.02, 0.16, min(c.r, c.g) - c.b);

	// Luz de ceu nublado: preto e branco puros ficam no lugar
	float3 inv = 1.0 - c;
	c += LuzDifusa * c * inv * inv * inv;

	// Cores apagadas, com perda extra na vegetacao
	float luma = dot(c, PESOS);
	float sat = Saturacao * (1.0 - Vegetacao * planta);
	c = lerp(luma.xxx, c, lerp(1.0, sat, protecao));

	// Aco azulado nas sombras, cinza-ciano nas luzes; nulo no preto e no branco
	float3 tom = lerp(float3(-0.16, 0.01, 0.20), float3(-0.13, 0.02, 0.10), smoothstep(0.10, 0.60, luma));
	c += tom * (TomNordico * protecao * 2.0 * luma * (1.0 - luma));

	c = lerp(original, c, Intensidade);

	// Dithering de 1 nivel (8 bits) contra faixas no ceu e na neblina
	float ruido = frac(52.9829189 * frac(dot(pos.xy, float2(0.06711056, 0.00583715))));
	return saturate(c + (ruido - 0.5) / 255.0);
}

technique SkyrimTW3 <
	ui_label = "Skyrim TW3";
	ui_tooltip = "Tons inspirados em Skyrim para The Witcher 3, com custo minimo";
>
{
	pass
	{
		VertexShader = SkyrimTW3_VS;
		PixelShader = SkyrimTW3_PS;
	}
}
