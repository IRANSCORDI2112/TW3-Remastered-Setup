// SuaveTW3 - cores suaves para The Witcher 3 (SDR)
// Um unico passe e uma unica leitura de textura por pixel: custo minimo de GPU.

texture SuaveTW3_CorTex : COLOR;
sampler SuaveTW3_Cor { Texture = SuaveTW3_CorTex; };

void SuaveTW3_VS(uint id : SV_VertexID, out float4 pos : SV_Position, out float2 uv : TEXCOORD)
{
	uv = float2((id == 2) ? 2.0 : 0.0, (id == 1) ? 2.0 : 0.0);
	pos = float4(uv * float2(2.0, -2.0) + float2(-1.0, 1.0), 0.0, 1.0);
}

uniform float Intensidade <
	ui_type = "slider"; ui_min = 0.0; ui_max = 1.0;
	ui_label = "Intensidade geral";
	ui_tooltip = "0 = imagem original, 1 = efeito completo";
> = 1.0;

uniform float Sombras <
	ui_type = "slider"; ui_min = 0.0; ui_max = 1.0;
	ui_label = "Suavizar sombras";
	ui_tooltip = "Abre as sombras sem lavar o preto";
> = 0.30;

uniform float AltasLuzes <
	ui_type = "slider"; ui_min = 0.0; ui_max = 1.0;
	ui_label = "Suavizar altas luzes";
	ui_tooltip = "Reduz o brilho agressivo de ceu, neve e sol";
> = 0.30;

uniform float CoresFortes <
	ui_type = "slider"; ui_min = 0.0; ui_max = 0.6;
	ui_label = "Suavizar cores fortes";
	ui_tooltip = "Reduz a saturacao apenas das cores exageradas";
> = 0.22;

uniform float CoresFracas <
	ui_type = "slider"; ui_min = 0.0; ui_max = 0.5;
	ui_label = "Realcar cores fracas";
	ui_tooltip = "Da vida as cores apagadas";
> = 0.12;

uniform float TomQuente <
	ui_type = "slider"; ui_min = 0.0; ui_max = 1.0;
	ui_label = "Luz quente / sombra fria";
	ui_tooltip = "Dourado leve nas luzes e azul leve nas sombras";
> = 0.40;

float3 SuaveTW3_PS(float4 pos : SV_Position, float2 uv : TEXCOORD) : SV_Target
{
	float3 original = tex2D(SuaveTW3_Cor, uv).rgb;
	float3 c = original;

	// Curva suave: preto e branco puros ficam no lugar
	float3 inv = 1.0 - c;
	c += Sombras * c * inv * inv * inv - AltasLuzes * c * c * c * inv;

	// Saturacao seletiva: segura as cores fortes, realca as fracas
	float luma = dot(c, float3(0.2126, 0.7152, 0.0722));
	float sat = max(c.r, max(c.g, c.b)) - min(c.r, min(c.g, c.b));
	c = lerp(luma.xxx, c, lerp(1.0 + CoresFracas, 1.0 - CoresFortes, smoothstep(0.10, 0.70, sat)));

	// Tom dividido, nulo no preto e no branco
	float3 tom = lerp(float3(-0.05, 0.00, 0.07), float3(0.08, 0.02, -0.08), smoothstep(0.15, 0.75, luma));
	c += tom * (TomQuente * 2.0 * luma * (1.0 - luma));

	c = lerp(original, c, Intensidade);

	// Dithering de 1 nivel (8 bits) contra faixas no ceu e na neblina
	float ruido = frac(52.9829189 * frac(dot(pos.xy, float2(0.06711056, 0.00583715))));
	return saturate(c + (ruido - 0.5) / 255.0);
}

technique SuaveTW3 <
	ui_label = "Suave TW3";
	ui_tooltip = "Cores suaves para The Witcher 3, com custo minimo";
>
{
	pass
	{
		VertexShader = SuaveTW3_VS;
		PixelShader = SuaveTW3_PS;
	}
}
