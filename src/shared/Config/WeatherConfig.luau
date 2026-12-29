--!strict
-- Clima de cada região, só visual: neve, areia ao vento e pétalas. Tudo [TESTAR].
local rgb = Color3.fromRGB

local CIRCLE = "rbxasset://textures/whiteCircle.png"
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"

-- Some no começo e no fim da vida, para nada piscar.
local function fading(alpha: number): NumberSequence
	return NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.12, alpha),
		NumberSequenceKeypoint.new(0.85, alpha),
		NumberSequenceKeypoint.new(1, 1),
	})
end

-- Alterna entre redondo e fino: a pétala parece virar no ar.
local function fluttering(): NumberSequence
	local points = {}
	for index = 0, 10 do
		table.insert(points, NumberSequenceKeypoint.new(index / 10, if index % 2 == 0 then 0.35 else 1.1))
	end
	return NumberSequence.new(points)
end

export type Layer = {
	size: Vector3, -- caixa de onde as partículas saem
	center: Vector3, -- a partir do chão, no meio da região
	follows: boolean?, -- acompanha o jogador, sem sair da região
	properties: { [string]: any }, -- do ParticleEmitter
}
export type Petals = {
	count: number,
	radius: number, -- em volta do jogador
	height: { number },
	fallSpeed: { number }, -- studs por segundo
	sway: { number }, -- studs para cada lado
	drift: Vector3, -- vento, em studs por segundo
	restSeconds: number, -- parada no chão antes de sumir
	size: Vector3,
	colors: { Color3 },
}
export type Weather = {
	layers: { Layer },
	gust: { everySeconds: { number }, seconds: number, strength: number }?, -- rajada: quantas vezes mais partículas
	petals: Petals?, -- pétalas de verdade, que pousam no chão
}

local function falling(color: Color3, rate: number, size: { number }, speed: { number }, seconds: number, alpha: number): { [string]: any }
	return {
		Texture = CIRCLE,
		Color = ColorSequence.new(color),
		Rate = rate,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, (size[1] + size[2]) / 2, (size[2] - size[1]) / 2),
			NumberSequenceKeypoint.new(1, (size[1] + size[2]) / 2, (size[2] - size[1]) / 2),
		}),
		Speed = NumberRange.new(speed[1], speed[2]),
		Lifetime = NumberRange.new(seconds * 0.85, seconds),
		Transparency = fading(alpha),
		EmissionDirection = Enum.NormalId.Bottom,
		SpreadAngle = Vector2.new(12, 12),
		LightInfluence = 1,
	}
end

local function blowing(texture: string, color: Color3, rate: number, size: NumberSequence, speed: { number }, seconds: { number }, alpha: number): { [string]: any }
	return {
		Texture = texture,
		Color = ColorSequence.new(color),
		Rate = rate,
		Size = size,
		Speed = NumberRange.new(speed[1], speed[2]),
		Lifetime = NumberRange.new(seconds[1], seconds[2]),
		Transparency = fading(alpha),
		EmissionDirection = Enum.NormalId.Right,
		SpreadAngle = Vector2.new(3, 3),
		LightInfluence = 1,
	}
end

local function with(properties: { [string]: any }, extra: { [string]: any }): { [string]: any }
	for name, value in extra do
		properties[name] = value
	end
	return properties
end

return {
	visibleFrom = 140, -- studs além da divisa da região em que o efeito já aparece

	-- Pelo número da região.
	regions = {
		-- Reinos Nórdicos: neve
		[5] = {
			layers = {
				{ -- flocos pequenos, na região toda
					size = Vector3.new(162, 1, 140),
					center = Vector3.new(0, 38, 0),
					properties = with(falling(rgb(255, 255, 255), 88, { 0.18, 0.34 }, { 7, 10 }, 5, 0.1), { Acceleration = Vector3.new(0.9, 0, 0.3) }),
				},
				{ -- flocos grandes, perto do jogador
					size = Vector3.new(60, 1, 60),
					center = Vector3.new(0, 24, 0),
					follows = true,
					properties = with(falling(rgb(240, 248, 255), 8, { 0.26, 0.42 }, { 4.5, 6.5 }, 5, 0.05), { Acceleration = Vector3.new(-0.5, 0, 0.4) }),
				},
				{ -- névoa gelada rente ao chão
					size = Vector3.new(112, 1, 128),
					center = Vector3.new(-21, 1.5, 0),
					properties = with(blowing(SMOKE, rgb(235, 245, 255), 4, NumberSequence.new(7, 13), { 4, 8 }, { 4, 6 }, 0.88), { RotSpeed = NumberRange.new(-12, 12), Rotation = NumberRange.new(0, 360) }),
				},
			},
		},
		-- Deserto Egípcio: areia ao vento
		[6] = {
			layers = {
				{ -- grãos, riscos finos que cruzam a região
					size = Vector3.new(98, 15, 140),
					center = Vector3.new(-34, 8, 0),
					properties = with(blowing(CIRCLE, rgb(255, 238, 190), 480, NumberSequence.new(0.2), { 40, 60 }, { 0.8, 1.3 }, 0.15), {
						Orientation = Enum.ParticleOrientation.VelocityParallel,
						Squash = NumberSequence.new(-2.4), -- negativo estica na direção do vento
					}),
				},
				{ -- nuvens de poeira
					size = Vector3.new(84, 8, 128),
					center = Vector3.new(-39, 5, 0),
					properties = with(blowing(SMOKE, rgb(226, 178, 100), 38, NumberSequence.new(6, 14), { 16, 26 }, { 2, 3 }, 0.72), { RotSpeed = NumberRange.new(-20, 20), Rotation = NumberRange.new(0, 360) }),
				},
				{ -- areia que corre rente ao chão
					size = Vector3.new(98, 0.5, 140),
					center = Vector3.new(-34, 0.8, 0),
					properties = with(blowing(SMOKE, rgb(255, 236, 185), 64, NumberSequence.new(1.8, 3.4), { 26, 38 }, { 1.2, 1.9 }, 0.6), {
						Orientation = Enum.ParticleOrientation.VelocityParallel,
						Squash = NumberSequence.new(-1.5),
					}),
				},
			},
			gust = { everySeconds = { 6, 12 }, seconds = 3.5, strength = 2.4 },
		},
		-- Floresta dos Yokais: pétalas de cerejeira
		[7] = {
			layers = {
				{
					size = Vector3.new(162, 1, 140),
					center = Vector3.new(0, 36, 0),
					properties = with(falling(rgb(255, 158, 196), 17, { 0.3, 0.48 }, { 3.5, 5 }, 9, 0.05), {
						Acceleration = Vector3.new(0.35, 0, 0.1),
						Squash = fluttering(),
						Rotation = NumberRange.new(0, 360),
						RotSpeed = NumberRange.new(-110, 110),
					}),
				},
				{
					size = Vector3.new(162, 1, 140),
					center = Vector3.new(0, 36, 0),
					properties = with(falling(rgb(255, 214, 230), 15, { 0.26, 0.42 }, { 3.5, 5 }, 9, 0.05), {
						Acceleration = Vector3.new(0.2, 0, -0.15),
						Squash = fluttering(),
						Rotation = NumberRange.new(0, 360),
						RotSpeed = NumberRange.new(-110, 110),
					}),
				},
			},
			petals = {
				count = 10,
				radius = 32,
				height = { 10, 24 },
				fallSpeed = { 2.4, 4 },
				sway = { 0.6, 1.6 },
				drift = Vector3.new(1.1, 0, 0.3),
				restSeconds = 4,
				size = Vector3.new(0.55, 0.07, 0.36),
				colors = { rgb(255, 150, 190), rgb(255, 183, 210), rgb(255, 214, 230) },
			},
		},
	} :: { [number]: Weather },
}
