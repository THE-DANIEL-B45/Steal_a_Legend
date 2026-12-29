--!strict
-- Céu do mapa inteiro: bandos, criaturas gigantes, meteoros e constelações.
-- As quantidades, cores e velocidades ficam em Config/Places/Heavens.
local Workspace = game:GetService("Workspace")

local Kit = require(script.Parent.Parent:WaitForChild("Kit"))

local TAU = math.pi * 2
local SPARKLE = "rbxasset://textures/particles/sparkles_main.dds"

type Range = { number }
-- Um grupo que atravessa o céu. `pose` recebe o ponto do caminho (frente em Z negativo) e o progresso, de 0 a 1.
type Act = {
	speed: number,
	half: number,
	depth: Range,
	height: Range,
	nightLift: number?,
	when: ("night" | "day")?,
	pose: (base: CFrame, progress: number, context: Kit.Context) -> (),
	hide: () -> (),
}

local random = Random.new()
local Heavens = {}

local function between(range: Range): number
	return random:NextNumber(range[1], range[2])
end

local function angles(x: number, y: number, z: number): CFrame
	return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
end

-- Nada no céu faz sombra no mapa: a sombra de peças em movimento custa caro.
local function piece(sx: number, sy: number, sz: number, x: number, y: number, z: number, color: Color3, extra: Kit.Extra?): Kit.Piece
	local options: Kit.Extra = extra or {}
	options.shadow = false
	return Kit.piece(sx, sy, sz, x, y, z, color, options)
end

-- Asas para cima (graus): `wing` é a junta de dentro e `tip`, a ponta.
local function wings(wing: number, tip: number): { [string]: CFrame }
	return {
		wingL = angles(0, 0, -wing),
		wingR = angles(0, 0, wing),
		tipL = angles(0, 0, -tip),
		tipR = angles(0, 0, tip),
	}
end

-- A ponta da asa atrasa em relação à base, como numa ave de verdade.
local function flap(beat: number, power: number, rest: number): { [string]: CFrame }
	return wings(rest + math.sin(beat * TAU) * power, math.sin(beat * TAU - 1) * power * 0.8)
end

local function wingJoints(root: number, elbow: number, y: number, z: number): { [string]: Kit.Joint }
	return {
		wingL = { pivot = Vector3.new(-root, y, z) },
		wingR = { pivot = Vector3.new(root, y, z) },
		tipL = { pivot = Vector3.new(-elbow, y, z), parent = "wingL" },
		tipR = { pivot = Vector3.new(elbow, y, z), parent = "wingR" },
	}
end

local function hideAll(rigs: { Kit.Rig })
	for _, rig in rigs do
		rig.hide()
	end
end

local function createTrail(part: BasePart, from: Vector3, to: Vector3, color: Color3, seconds: number): Trail
	local trail = Instance.new("Trail")
	for index, position in { from, to } do
		local attachment = Instance.new("Attachment")
		attachment.Position = position
		attachment.Parent = part
		if index == 1 then
			trail.Attachment0 = attachment
		else
			trail.Attachment1 = attachment
		end
	end
	trail.Color = ColorSequence.new(color)
	trail.Transparency = NumberSequence.new(0.15, 1)
	trail.LightInfluence = 0
	trail.Lifetime = seconds
	trail.FaceCamera = false
	trail.Enabled = false
	trail.Parent = part
	return trail
end

-- Só liga depois da primeira pose: ligado antes, riscaria o céu desde o esconderijo.
local function setTrails(trails: { Trail }, enabled: boolean)
	for _, trail in trails do
		if trail.Enabled ~= enabled then
			trail.Enabled = enabled
			if not enabled then
				trail:Clear()
			end
		end
	end
end

-- Fila de travessias: uma por vez, com uma pausa entre elas. À noite, só as que são da noite.
local function runLane(kit: Kit.Kit, config: any, options: { firstDelay: number, pause: Range }, acts: { Act })
	local index = 0
	local current: Act?
	local startsAt: number?
	local position, direction = Vector3.zero, Vector3.xAxis
	local wasDark = false

	local function choose(dark: boolean): Act?
		for _ = 1, #acts do
			index = index % #acts + 1
			local act = acts[index]
			if act.when == nil or (act.when == "night") == dark then
				return act
			end
		end
		return nil
	end
	local function finish()
		if current then
			current.hide()
			current = nil
		end
		startsAt = nil
	end
	-- A rota fica parada no mundo, à frente de onde o jogador olha neste instante.
	local function start(act: Act, context: Kit.Context)
		local ahead = if Workspace.CurrentCamera.CFrame.LookVector.Z > 0 then 1 else -1
		local z = math.clamp(context.eye.Z + ahead * between(act.depth), config.limits.far, config.limits.near)
		local y = between(act.height) + (act.nightLift or 0) * context.night
		direction = Vector3.xAxis * -ahead
		position = Vector3.new(0, y, z) - direction * act.half
		current = act
	end

	kit:onSleep(finish)
	kit:move(nil, function(_, context)
		local dark = context.night > config.dark
		local now = context.time
		local beginning = startsAt or now + options.firstDelay
		if not current and dark and not wasDark then
			beginning = math.min(beginning, now + 1) -- a noite é curta
		end
		wasDark = dark
		startsAt = beginning
		if now < beginning then
			return
		end
		if not current then
			local act = choose(dark)
			if not act then
				startsAt = now + 1
				return
			end
			start(act, context)
			startsAt = now
			beginning = now
		end
		local act = current :: Act
		local progress = (now - beginning) * act.speed / (act.half * 2)
		if progress >= 1 then
			finish()
			startsAt = now + between(options.pause)
			return
		end
		act.pose(CFrame.lookAlong(position + direction * progress * act.half * 2, direction), progress, context)
	end)
end

local function gooseDesign(look: any, beak: Color3): Kit.Design
	return {
		joints = wingJoints(0.7, 3.4, 0.4, -0.2),
		pieces = {
			piece(1.8, 1.6, 4.4, 0, 0, 0, look.body),
			piece(0.8, 0.8, 2.6, 0, 0.55, -3, look.body, { turn = Vector3.new(16, 0, 0) }),
			piece(1.1, 1, 1.4, 0, 1, -4.6, look.body),
			piece(0.6, 0.4, 1, 0, 0.85, -5.7, beak),
			piece(1.6, 0.4, 2, 0, 0.2, 3, look.tip, { turn = Vector3.new(8, 0, 0) }),
			piece(2.9, 0.35, 2.4, -2, 0.4, -0.2, look.body, { joint = "wingL" }),
			piece(2.9, 0.35, 2.4, 2, 0.4, -0.2, look.body, { joint = "wingR" }),
			piece(3, 0.28, 1.7, -4.7, 0.4, 0.15, look.tip, { joint = "tipL", turn = Vector3.new(0, 14, 0) }),
			piece(3, 0.28, 1.7, 4.7, 0.4, 0.15, look.tip, { joint = "tipR", turn = Vector3.new(0, -14, 0) }),
		},
	}
end

local function createGeese(kit: Kit.Kit, options: any): Act
	local rigs: { Kit.Rig } = {}
	for index = 1, options.count do
		local look = options.looks[(index - 1) % #options.looks + 1]
		table.insert(rigs, kit:rig(gooseDesign(look, options.beak), options.scale * kit:between(0.92, 1.1)))
	end
	return {
		speed = options.speed,
		half = options.half,
		depth = options.depth,
		height = options.height,
		when = "day",
		hide = function()
			hideAll(rigs)
		end,
		pose = function(base, _, context)
			local time = context.time
			for index, rig in rigs do
				local row = index // 2
				local side = if index % 2 == 0 then -1 else 1
				-- A batida corre pelo V, do líder às pontas; de vez em quando todos planam.
				local beat = time * options.flaps - row * 0.13
				local power = if (time * 0.17 - row * 0.03) % 1 < 0.25 then 7 else 34
				local lift = -math.sin(beat * TAU) * 0.018 * power + math.sin(time * 0.9 + index * 1.9) * 0.9
				rig.pose(
					base * CFrame.new(side * row * options.spacing * 0.6, lift - side * row * options.lean, row * options.spacing),
					flap(beat, power, 8)
				)
			end
		end,
	}
end

local function irisDesign(color: Color3, accent: Color3, beak: Color3): Kit.Design
	return {
		joints = wingJoints(0.4, 9, 0.3, 0),
		pieces = {
			piece(1.1, 1.1, 2.4, 0, 0, 0, color),
			piece(0.4, 0.4, 0.8, 0, 0.2, -1.5, beak),
			piece(0.7, 0.2, 2.2, 0, 0.1, 2, accent, { turn = Vector3.new(10, 0, 0) }),
			piece(2.6, 0.22, 1.6, -1.6, 0.3, 0, accent, { joint = "wingL", turn = Vector3.new(0, 12, 0) }),
			piece(2.6, 0.22, 1.6, 1.6, 0.3, 0, accent, { joint = "wingR", turn = Vector3.new(0, -12, 0) }),
		},
	}
end

local function createIris(kit: Kit.Kit, options: any): Act
	local rigs: { Kit.Rig } = {}
	local trails: { Trail } = {}
	local colors = options.colors
	for index = 1, options.count do
		local color = colors[(index - 1) % #colors + 1]
		local rig = kit:rig(irisDesign(color, colors[index % #colors + 1], options.beak), options.scale * kit:between(0.9, 1.15))
		table.insert(rigs, rig)
		table.insert(trails, createTrail(rig.parts[1], Vector3.new(0, 0.7, 2), Vector3.new(0, -0.7, 2), color, options.trailSeconds))
	end
	return {
		speed = options.speed,
		half = options.half,
		depth = options.depth,
		height = options.height,
		when = "day",
		hide = function()
			setTrails(trails, false)
			hideAll(rigs)
		end,
		pose = function(base, progress, context)
			local time = context.time
			local spread = 0.72 + 0.28 * math.sin(time * 1.5) -- a nuvem se abre e se fecha
			local swarm = options.swarm * spread
			for index, rig in rigs do
				local phase = index * 2.4
				local function spot(at: number): Vector3
					return Vector3.new(
						math.sin(at * 0.8 + phase * 1.7) * swarm.Z,
						math.sin(at * 1.1 + phase) * swarm.Y,
						math.cos(at * 0.6 + phase * 0.55) * swarm.X
					)
				end
				local here, soon = spot(time), spot(time + 0.1) - Vector3.zAxis * options.speed * 0.1
				rig.pose(
					base * CFrame.lookAt(here, soon),
					flap(time * options.flaps + phase, 48, 6)
				)
			end
			setTrails(trails, progress > 0.02)
		end,
	}
end

local function pegasusDesign(options: any): Kit.Design
	local coat, mane, hoof, feather = options.coat, options.mane, options.hoof, options.feather
	local joints = wingJoints(1.1, 4.4, 1, -0.6)
	joints.neck = { pivot = Vector3.new(0, 0.6, -2.2) }
	joints.tail = { pivot = Vector3.new(0, 0.7, 2.7) }
	local pieces = {
		piece(2.3, 2.4, 5.4, 0, 0, 0, coat),
		piece(1.3, 3.2, 1.7, 0, 1.9, -3, coat, { joint = "neck", turn = Vector3.new(-32, 0, 0) }),
		piece(1.2, 1.2, 2.5, 0, 3.3, -4.6, coat, { joint = "neck", turn = Vector3.new(-14, 0, 0) }),
		piece(1.35, 0.45, 0.5, 0, 3.5, -4.4, Color3.fromRGB(35, 25, 60), { joint = "neck" }), -- os dois olhos
		piece(0.6, 3.6, 1.1, 0, 2.7, -2.4, mane, { joint = "neck", turn = Vector3.new(-32, 0, 0) }),
		piece(0.8, 1, 3.6, 0, 0.4, 4.2, mane, { joint = "tail", turn = Vector3.new(-24, 0, 0) }),
	}
	for _, side in { -1, 1 } do
		local letter = if side < 0 then "L" else "R"
		for _, z in { -2, 2 } do
			local name = `leg{letter}{if z < 0 then "F" else "B"}`
			joints[name] = { pivot = Vector3.new(side * 0.75, -1, z) }
			table.insert(pieces, piece(0.75, 3.2, 0.8, side * 0.75, -2.4, z, if z < 0 then coat else hoof, { joint = name }))
		end
		table.insert(pieces, piece(3.4, 0.45, 2.6, side * 2.7, 1, -0.6, coat, { joint = "wing" .. letter }))
		table.insert(pieces, piece(3, 0.35, 1.3, side * 2.7, 0.95, 1.1, feather, { joint = "wing" .. letter }))
		table.insert(pieces, piece(4.2, 0.35, 2.1, side * 6.3, 1, -0.1, feather, {
			joint = "tip" .. letter,
			turn = Vector3.new(0, side * -16, 0),
		}))
	end
	return { joints = joints, pieces = pieces }
end

local function createPegasus(kit: Kit.Kit, options: any): Act
	local rigs: { Kit.Rig } = {}
	local trails: { Trail } = {}
	for _ = 1, options.count do
		local rig = kit:rig(pegasusDesign(options), options.scale)
		table.insert(rigs, rig)
		for index, color in options.rainbow do
			local top = 2.6 - (index - 1) * 1.1
			table.insert(trails, createTrail(rig.parts[1], Vector3.new(0, top, 5), Vector3.new(0, top - 1.1, 5), color, options.trailSeconds))
		end
	end
	return {
		speed = options.speed,
		half = options.half,
		depth = options.depth,
		height = options.height,
		nightLift = options.nightLift,
		hide = function()
			setTrails(trails, false)
			hideAll(rigs)
		end,
		pose = function(base, progress, context)
			for index, rig in rigs do
				local time = context.time + index * 0.45
				local beat, stride = time * options.flaps, time * options.gallop
				local joints = flap(beat, 32, 16)
				joints.neck = angles(math.sin(stride * TAU) * 7, 0, 0)
				joints.tail = angles(math.sin(stride * TAU + 1) * 12, 0, 0)
				joints.legLF = angles(18 + math.sin(stride * TAU) * 42, 0, 0)
				joints.legRF = angles(18 + math.sin(stride * TAU + 0.9) * 42, 0, 0)
				joints.legLB = angles(-14 - math.sin(stride * TAU) * 38, 0, 0)
				joints.legRB = angles(-14 - math.sin(stride * TAU + 0.9) * 38, 0, 0)
				local wave = time * 0.9
				rig.pose(
					base
						* CFrame.new((index - 1) * -13, math.sin(wave) * 3 + (index - 1) * 6, (index - 1) * 27)
						* angles(math.cos(wave) * 5, 0, 0),
					joints
				)
			end
			setTrails(trails, progress > 0.02)
		end,
	}
end

local function whaleDesign(options: any): Kit.Design
	local back, crown, tail, belly = options.back, options.crown, options.tail, options.belly
	local coral, star = options.coral, options.starDay
	local diamond = Vector3.new(45, 0, 0)
	local pieces = {
		-- Cabeça e queixo.
		piece(22, 14, 30, 0, 1, -37, back, { joint = "head" }),
		piece(16, 19, 27, 0, 1.6, -35, crown, { joint = "head" }),
		piece(17, 9, 8, 0, 1.5, -55, back, { joint = "head" }),
		piece(20, 6, 38, 0, -7.6, -37.5, belly, { joint = "jaw" }),
		-- Corpo, afinando até a cauda.
		piece(26, 17, 28, 0, 0, -10, back),
		piece(19, 23, 26, 0, 1, -10, crown),
		piece(21, 6, 30, 0, -9, -8, belly),
		piece(21, 14, 24, 0, 0.6, 14, back, { joint = "tail1" }),
		piece(15, 18.6, 22, 0, 1.4, 13, crown, { joint = "tail1" }),
		piece(16, 5, 22, 0, -7.2, 14, belly, { joint = "tail1" }),
		piece(14, 11, 22, 0, 1.2, 34, back, { joint = "tail2" }),
		piece(9, 14, 20, 0, 1.6, 33, crown, { joint = "tail2" }),
		piece(9, 3, 18, 0, -4.8, 32, belly, { joint = "tail2" }),
		piece(7.5, 7, 18, 0, 1.8, 51, tail, { joint = "tail3" }),
	}
	local function add(...: Kit.Piece)
		for _, item in { ... } do
			table.insert(pieces, item)
		end
	end
	for _, side in { -1, 1 } do
		local letter = if side < 0 then "L" else "R"
		add(
			piece(16, 2.4, 9, side * 8, 1.8, 62, tail, { joint = "fluke", turn = Vector3.new(0, side * -28, 0) }),
			piece(10, 1.8, 6, side * 18, 1.8, 68, options.line, { joint = "fluke", turn = Vector3.new(0, side * -42, 0) }),
			-- Olho grande e escuro, com um brilho.
			piece(1, 4.6, 4.6, side * 11, -0.5, -45, Color3.fromRGB(18, 14, 45), { joint = "head", turn = diamond }),
			piece(1, 1.6, 1.6, side * 11.4, 0.7, -46, Color3.fromRGB(255, 245, 210), { joint = "head", neon = true }),
			-- Nadadeira em dois pedaços.
			piece(17, 2.4, 10, side * 19, -6, -20, tail, { joint = "fin" .. letter, turn = Vector3.new(0, side * -18, 0) }),
			piece(12, 1.8, 7, side * 32, -6, -14.5, options.line, { joint = "finTip" .. letter, turn = Vector3.new(0, side * -32, 0) }),
			-- Risco de luz que separa as costas da barriga.
			piece(0.8, 1, 28, side * 11, -4.4, -37, options.line, { joint = "head", neon = true }),
			piece(0.8, 1, 28, side * 13, -5.6, -10, options.line, { neon = true }),
			piece(0.8, 1, 22, side * 10.5, -4, 14, options.line, { joint = "tail1", neon = true })
		)
	end
	for _, item in {
		{ -40, 11.6, 5, "head" }, { -29, 12, 7, "head" }, { -15, 13.2, 9, "" }, { 0, 13, 7, "" }, { 14, 11, 5.5, "tail1" },
	} :: { { any } } do
		local size = item[3]
		add(piece(2.4, size, size, 0, item[2], item[1], coral, { turn = diamond, joint = item[4] }))
	end
	-- Constelação no flanco: vem por último, porque muda de cor à noite.
	for _, side in { -1, 1 } do
		for _, item in {
			{ -31, 4.5, 2.4, 11.1, "head" }, { -18, 2, 3, 13.1, "" }, { -7, 5.6, 2.2, 13.1, "" },
			{ 1, 0.5, 2.6, 13.1, "" }, { 11, 4, 3, 10.6, "tail1" }, { 21, 1, 2.2, 10.6, "tail1" },
		} :: { { any } } do
			add(piece(0.7, item[3], item[3], side * item[4], item[2], item[1], star, { neon = true, turn = diamond, joint = item[5] }))
		end
	end
	return {
		joints = {
			head = { pivot = Vector3.new(0, 0, -23) },
			jaw = { pivot = Vector3.new(0, -5, -22), parent = "head" },
			tail1 = { pivot = Vector3.new(0, 0, 3) },
			tail2 = { pivot = Vector3.new(0, 1, 24), parent = "tail1" },
			tail3 = { pivot = Vector3.new(0, 1.5, 43), parent = "tail2" },
			fluke = { pivot = Vector3.new(0, 1.8, 59), parent = "tail3" },
			finL = { pivot = Vector3.new(-12, -6, -22) },
			finR = { pivot = Vector3.new(12, -6, -22) },
			finTipL = { pivot = Vector3.new(-27, -6, -17), parent = "finL" },
			finTipR = { pivot = Vector3.new(27, -6, -17), parent = "finR" },
		},
		pieces = pieces,
	}
end

-- O filhote usa as mesmas juntas da mãe, com um terço das peças.
local function calfDesign(options: any): Kit.Design
	local skin, belly = options.calf, options.calfBelly
	local eye = Color3.fromRGB(18, 14, 45)
	return {
		joints = whaleDesign(options).joints,
		pieces = {
			piece(24, 20, 34, 0, 1, -34, skin, { joint = "head" }),
			piece(20, 6, 34, 0, -9, -36, belly, { joint = "jaw" }),
			piece(22, 18, 30, 0, 0.6, -8, skin),
			piece(17, 13, 26, 0, 1, 15, skin, { joint = "tail1" }),
			piece(10, 8, 26, 0, 1.4, 38, skin, { joint = "tail2" }),
			piece(20, 3, 12, -9, 1.8, 58, belly, { joint = "tail3", turn = Vector3.new(0, 30, 0) }),
			piece(20, 3, 12, 9, 1.8, 58, belly, { joint = "tail3", turn = Vector3.new(0, -30, 0) }),
			piece(20, 3, 12, -18, -6, -18, belly, { joint = "finL", turn = Vector3.new(0, 22, 0) }),
			piece(20, 3, 12, 18, -6, -18, belly, { joint = "finR", turn = Vector3.new(0, -22, 0) }),
			piece(1, 7, 7, -12, 0, -42, eye, { joint = "head" }),
			piece(1, 7, 7, 12, 0, -42, eye, { joint = "head" }),
		},
	}
end

-- O corpo ondula da cabeça à cauda, cada junta um pouco depois da anterior.
local function swim(time: number, power: number): { [string]: CFrame }
	local function wave(lag: number, degrees: number): CFrame
		return angles(math.sin(time * TAU - lag) * degrees * power, 0, 0)
	end
	local fin = math.sin(time * TAU * 0.8) * 20 * power
	return {
		head = wave(-0.9, 3.5),
		jaw = angles(-3 - 3 * math.sin(time * 1.7), 0, 0),
		tail1 = wave(0.5, 5),
		tail2 = wave(1.2, 8),
		tail3 = wave(1.9, 10),
		fluke = wave(2.7, 17),
		finL = angles(0, 0, 14 - fin),
		finR = angles(0, 0, -14 + fin),
		finTipL = angles(0, 0, 8 - fin * 0.7),
		finTipR = angles(0, 0, -8 + fin * 0.7),
	}
end

local function createStardust(part: BasePart, position: Vector3, properties: { [string]: any }): ParticleEmitter
	local attachment = Instance.new("Attachment")
	attachment.Position = position
	attachment.Parent = part
	local emitter: any = Instance.new("ParticleEmitter")
	emitter.Texture = SPARKLE
	emitter.LightEmission = 1
	emitter.LightInfluence = 0
	emitter.Enabled = false
	for name, value in properties do
		emitter[name] = value
	end
	emitter.Parent = attachment
	return emitter
end

local function createWhale(kit: Kit.Kit, options: any): Act
	local design = whaleDesign(options)
	local whale = kit:rig(design, options.scale)
	local calf = kit:rig(calfDesign(options), options.calfScale)
	kit:nightGlow(table.move(whale.parts, #whale.parts - 11, #whale.parts, 1, {}), options.starDay, options.starNight)
	local colors = ColorSequence.new(options.starNight, options.crown)
	local wake = createStardust(whale.parts[14], Vector3.new(0, 0, 8), {
		Rate = 9,
		Lifetime = NumberRange.new(3, 5),
		Speed = NumberRange.new(1, 4),
		SpreadAngle = Vector2.new(180, 180),
		Size = NumberSequence.new(5, 0),
		Color = colors,
	})
	-- Esguicho de estrelas, no meio da travessia.
	local jet = createStardust(whale.parts[2], Vector3.new(0, 10, 4), {
		Rate = 34,
		Lifetime = NumberRange.new(1.6, 2.6),
		Speed = NumberRange.new(26, 36),
		SpreadAngle = Vector2.new(16, 16),
		Acceleration = Vector3.new(0, -22, 0),
		Size = NumberSequence.new(3.5, 5.5),
		Transparency = NumberSequence.new(0, 1),
		Color = colors,
	})
	return {
		speed = options.speed,
		half = options.half,
		depth = options.depth,
		height = options.height,
		nightLift = options.nightLift,
		hide = function()
			wake.Enabled = false
			jet.Enabled = false
			whale.hide()
			calf.hide()
		end,
		pose = function(base, progress, context)
			local time = context.time
			-- Sobe e desce como quem respira; no alto, vira a barriga para o jogador.
			local wave = progress * TAU * 1.5 - 1.6
			local show = math.max(0, 1 - math.abs(progress - 0.5) / 0.14)
			show = show * show * (3 - 2 * show)
			whale.pose(
				base * CFrame.new(0, math.sin(wave) * -7, 0) * angles(math.cos(wave) * -6, 0, 5 + show * 16),
				swim(time * 0.2, 1)
			)
			local small = time * 0.45
			calf.pose(
				base
					* CFrame.new(20, math.sin(time * 0.6) * 5 - 24, 72 + math.sin(time * 0.35) * 14)
					* angles(math.cos(time * 0.6) * 9, 0, math.sin(time * 0.5) * 14),
				swim(small, 1.3)
			)
			wake.Enabled = progress > 0.02
			jet.Enabled = progress > 0.4 and progress < 0.5
		end,
	}
end

local function mantaDesign(look: any): Kit.Design
	local back, belly = look.back, look.belly
	local pieces = {
		piece(5, 2, 9, 0, 0, 0, back),
		piece(3.4, 1, 7, 0, -1.1, -0.6, belly),
		piece(0.7, 0.7, 11, 0, 0.2, 9.5, belly, { joint = "tail" }),
	}
	for _, side in { -1, 1 } do
		local letter = if side < 0 then "L" else "R"
		table.insert(pieces, piece(1, 1, 3, side * 1.7, -0.2, -5.6, belly, { turn = Vector3.new(0, side * 10, 0) }))
		table.insert(pieces, piece(6, 1.2, 6.8, side * 4.8, 0, 0, back, { joint = "wing" .. letter, turn = Vector3.new(0, side * -8, 0) }))
		table.insert(pieces, piece(5.6, 0.8, 3.8, side * 10, 0, 1.2, belly, { joint = "tip" .. letter, turn = Vector3.new(0, side * -24, 0) }))
	end
	local joints = wingJoints(2.2, 7.4, 0, 0)
	joints.tail = { pivot = Vector3.new(0, 0.2, 4) }
	return { joints = joints, pieces = pieces }
end

local function createMantas(kit: Kit.Kit, options: any): Act
	local rigs: { Kit.Rig } = {}
	for index, scale in options.scale do
		table.insert(rigs, kit:rig(mantaDesign(options.looks[(index - 1) % #options.looks + 1]), scale))
	end
	return {
		speed = options.speed,
		half = options.half,
		depth = options.depth,
		height = options.height,
		when = "day",
		hide = function()
			hideAll(rigs)
		end,
		pose = function(base, _, context)
			for index, rig in rigs do
				local time = context.time - index * 0.9
				local joints = flap(time * 0.32, 26, 4)
				joints.tail = angles(math.sin(time * 1.4) * 10, math.sin(time * 0.9) * 12, 0)
				rig.pose(
					base
						* CFrame.new((index % 2) * 18 - 9, math.sin(time * 0.7) * 6 - (index - 1) * 7, (index - 1) * 44)
						* angles(math.cos(time * 0.7) * 8, 0, 26 + math.sin(time * 0.5) * 12),
					joints
				)
			end
		end,
	}
end

local function eagleDesign(options: any): Kit.Design
	local pieces = {
		piece(2, 2, 5.4, 0, 0, 0, options.body),
		piece(1.7, 1.7, 2, 0, 0.6, -3.4, options.head),
		piece(0.7, 0.8, 1.2, 0, 0.35, -4.8, options.gold, { turn = Vector3.new(-14, 0, 0) }),
		piece(3, 0.4, 2.6, 0, 0.2, 4, options.head, { joint = "tail" }),
	}
	for _, side in { -1, 1 } do
		local letter = if side < 0 then "L" else "R"
		table.insert(pieces, piece(0.6, 0.9, 1.4, side * 0.7, -1.2, 1, options.gold))
		table.insert(pieces, piece(4.4, 0.6, 3.4, side * 3, 0.7, -0.4, options.wing, { joint = "wing" .. letter }))
		table.insert(pieces, piece(0.6, 0.7, 3.5, side * 5.1, 0.72, -0.4, options.gold, { joint = "wing" .. letter }))
		table.insert(pieces, piece(4.2, 0.45, 2.8, side * 7.2, 0.7, 0, options.wing, { joint = "tip" .. letter, turn = Vector3.new(0, side * -10, 0) }))
		table.insert(pieces, piece(2.6, 0.35, 2.2, side * 10, 0.7, 0.8, options.tip, { joint = "tip" .. letter, turn = Vector3.new(0, side * -24, 0) }))
	end
	local joints = wingJoints(0.9, 5.2, 0.7, 0)
	joints.tail = { pivot = Vector3.new(0, 0.2, 2.7) }
	return { joints = joints, pieces = pieces }
end

-- A águia de Zeus: plana em círculos na frente da praça e sobe para longe quando anoitece.
local function createEagle(kit: Kit.Kit, options: any)
	local rig = kit:rig(eagleDesign(options), options.scale)
	kit:move(rig, function(_, context)
		if context.night >= 1 then
			rig.hide()
			return
		end
		local time = context.time
		local angle = time * options.speed / options.radius
		local arm = Vector3.new(math.cos(angle), 0, math.sin(angle))
		local position = options.center + arm * options.radius
		position += Vector3.yAxis * (math.sin(time * 0.4) * 3 + context.night * 220)
		local gust = time % 7
		local power = if gust < 2 then math.sin(gust / 2 * math.pi) else 0
		local joints = wings(9 + math.sin(gust * 1.5 * TAU) * 34 * power, 5 + math.sin(gust * 1.5 * TAU - 1) * 26 * power)
		joints.tail = angles(0, 0, math.sin(time * 0.8) * 14)
		rig.pose(CFrame.lookAlong(position, Vector3.new(-arm.Z, 0, arm.X)) * angles(0, 0, -20), joints)
	end, true)
end

local function sheepDesign(options: any): Kit.Design
	local dark = Color3.fromRGB(60, 45, 70)
	return {
		joints = {
			head = { pivot = Vector3.new(0, 1, -4) },
			legs = { pivot = Vector3.new(0, -2, 0) },
		},
		pieces = {
			piece(7.4, 6.6, 9.4, 0, 0, 0, options.wool),
			piece(9, 4.4, 6.6, 0, 0.4, 0.6, options.shade),
			piece(5.4, 8, 6.4, 0, 0.3, 0.4, options.wool),
			piece(3.6, 3.8, 3, 0, 1.2, -5.8, options.face, { joint = "head" }),
			piece(4.4, 1.8, 3.4, 0, 3.4, -5.4, options.wool, { joint = "head" }),
			piece(6.4, 2, 1.6, 0, 1.6, -5, options.horn, { joint = "head" }),
			piece(0.9, 1.1, 0.9, -1.4, 1.7, -7, dark, { joint = "head" }),
			piece(0.9, 1.1, 0.9, 1.4, 1.7, -7, dark, { joint = "head" }),
			piece(4.8, 2.6, 5.6, 0, -4, 0.2, options.face, { joint = "legs" }),
			piece(2.4, 2.4, 2, 0, 1.4, 5.2, options.shade),
		},
	}
end

local function createSheep(kit: Kit.Kit, options: any)
	local design = sheepDesign(options)
	for index, item in options.flock do
		local rig = kit:rig(design, item.scale)
		local spot: Vector3 = item.position
		-- Meio virado para o corredor, para o rosto aparecer.
		local yaw = if spot.Z > 0 then 60 else -125
		local direction = if spot.Z > 0 then -1 else 1
		kit:move(rig, function(_, context)
			local time = context.time
			local x = (spot.X + direction * time * options.speed + options.half) % (options.half * 2) - options.half
			local hop = ((time + index * 7) % options.hopEvery) / options.hopSeconds
			local jumping = hop < 1
			local lift = if jumping then 4 * hop * (1 - hop) * options.hopHeight else 0
			local tilt = if jumping then (1 - 2 * hop) * 20 else math.sin(time * 0.5 + index) * 3
			rig.pose(
				CFrame.new(x, spot.Y + lift + math.sin(time * 0.4 + index * 2) * 3, spot.Z) * angles(0, yaw, 0) * angles(tilt, 0, 0),
				{
					head = angles(math.sin(time * 0.7 + index) * 9, math.sin(time * 0.31 + index) * 22, 0),
					legs = angles(if jumping then -tilt * 1.4 else 0, 0, 0),
				}
			)
		end)
	end
end

local function createMeteor(kit: Kit.Kit, options: any)
	local diamond = Vector3.new(0, 0, 45)
	local rig = kit:rig({
		pieces = {
			piece(4.6, 4.6, 8, 0, 0, 0, options.head, { neon = true, turn = diamond }),
			piece(3, 3, 22, 0, 0, 13, options.middle, { neon = true, turn = diamond }),
			piece(1.5, 1.5, 30, 0, 0, 36, options.tail, { neon = true, turn = diamond }),
		},
	}, options.scale)
	local startsAt: number?
	local from, direction = Vector3.zero, Vector3.xAxis
	local shown = 0
	local function fade(alpha: number)
		if alpha ~= shown then
			shown = alpha
			for _, part in rig.parts do
				part.Transparency = alpha
			end
		end
	end
	kit:onSleep(function()
		rig.hide()
		startsAt = nil
	end)
	kit:move(nil, function(_, context)
		local began = startsAt
		if not began then
			if context.night > options.from then
				startsAt = context.time + random:NextNumber(0, options.every[2])
				local side = if random:NextNumber() < 0.5 then -1 else 1
				local fall = math.rad(options.fall * random:NextNumber(0.8, 1.2))
				direction = Vector3.new(side * math.cos(fall), -math.sin(fall), 0)
				from = Vector3.new(
					-side * options.half * random:NextNumber(0, 1),
					between(options.height),
					context.eye.Z - between(options.depth)
				)
			end
			return
		end
		local progress = (context.time - began) / options.seconds
		if progress < 0 then
			return
		elseif progress >= 1 then
			rig.hide()
			startsAt = nil
			return
		end
		fade(math.clamp(math.max(1 - progress / 0.12, (progress - 0.75) / 0.25), 0, 1))
		rig.pose(CFrame.lookAlong(from + direction * progress * options.seconds * options.speed, direction))
	end)
end

-- Cada estrela acende na sua vez enquanto escurece; depois, as linhas ligam a figura.
local function createConstellations(kit: Kit.Kit, options: any)
	local lights: { { part: BasePart, from: number, alpha: number, pulse: number, line: boolean } } = {}
	for index, figure in options.figures do
		local pieces: { Kit.Piece } = {}
		local stars: { { number } } = figure.stars
		for order, star in stars do
			local size = if order % 3 == 1 then 7.5 else 5
			table.insert(pieces, piece(size, size, 1, star[1], star[2], 0, options.star, { neon = true, alpha = 1, turn = Vector3.new(0, 0, 45) }))
		end
		for _, line in figure.lines do
			local from, to = stars[line[1]], stars[line[2]]
			local x, y = to[1] - from[1], to[2] - from[2]
			table.insert(pieces, piece(
				math.sqrt(x * x + y * y) - 9, 1.5, 0.6,
				(from[1] + to[1]) / 2, (from[2] + to[2]) / 2, 0,
				options.line,
				{ neon = true, alpha = 1, turn = Vector3.new(0, 0, math.deg(math.atan2(y, x))) }
			))
		end
		for order, part in kit:build(pieces, kit:at(figure.x, figure.y, options.z), options.scale) do
			local line = order > #stars
			local share = if line then (order - #stars) / #figure.lines else order / #stars
			table.insert(lights, {
				part = part,
				from = if line then 0.65 + share * 0.25 else 0.3 + share * 0.3,
				alpha = 1,
				pulse = index * 1.4 + (if line then 0 else order * 1.7),
				line = line,
			})
		end
	end
	kit:move(nil, function(_, context)
		for _, light in lights do
			local shine = math.clamp((context.night - light.from) / 0.1, 0, 1)
			local rest = if light.line then options.lineAlpha else 0.1
			local twinkle = 0.15 * math.sin(context.time * 1.8 + light.pulse)
			local alpha = math.clamp(1 - shine * (1 - rest - twinkle), 0, 1)
			if math.abs(alpha - light.alpha) > 0.03 or alpha == 1 and light.alpha ~= 1 then
				light.alpha = alpha
				light.part.Transparency = alpha
			end
		end
	end)
end

function Heavens.build(kit: Kit.Kit, config: any)
	kit:animals(function()
		runLane(kit, config, config.near, {
			createGeese(kit, config.geese),
			createPegasus(kit, config.pegasus),
			createIris(kit, config.iris),
		})
	end)
	kit:animals(function()
		runLane(kit, config, config.far, {
			createWhale(kit, config.whale),
			createMantas(kit, config.mantas),
		})
	end)
	kit:animals(createEagle, config.eagle)
	kit:animals(createSheep, config.sheep)
	for _ = 1, config.meteors.count do
		createMeteor(kit, config.meteors)
	end
	createConstellations(kit, config.constellations)
end

return Heavens
