--!strict
-- Luz e cores do dia, aplicadas por client/World/Sky quando o jogo abre: no modo de edição não aparecem.
-- A noite e o Eclipse partem daqui. Tudo [TESTAR].
local rgb = Color3.fromRGB

return table.freeze({
	clockTime = 14,
	geographicLatitude = 25, -- inclina o sol, para as sombras aparecerem no corredor
	day = {
		Brightness = 2.4, -- força do sol: alto demais, o mármore vira um branco só
		-- Cor do que está na sombra: clara e azulada. Cinza e escura, o jogo parece sem vida.
		Ambient = rgb(118, 116, 132),
		OutdoorAmbient = rgb(132, 136, 158),
		ColorShift_Top = rgb(60, 40, 10), -- sol levemente dourado
		ExposureCompensation = 0,
	},
	atmosphere = {
		Density = 0.22, -- mais que isso, o fundo do mapa fica lavado
		Offset = 0.1,
		Color = rgb(190, 220, 255),
		Decay = rgb(120, 170, 235),
	},
	bloom = { Intensity = 0.4, Size = 24, Threshold = 2 }, -- só o que já brilha: cristais, chamas, Neon
	sunRays = { Intensity = 0.06, Spread = 0.5 },
	-- As cores da imagem final. Saturation é o ajuste do "vibrante".
	colorCorrection = {
		Saturation = 0.15,
		Contrast = 0.1,
		TintColor = rgb(255, 251, 243),
	},
})
