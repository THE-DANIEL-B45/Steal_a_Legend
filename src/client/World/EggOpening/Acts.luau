--!strict
-- As seis maneiras de o ovo rachar, uma por raridade, da mais simples à mais absurda.
-- Cada função segura até o instante em que a criatura sai; o que ainda voa termina sozinho (EggOpening).
-- Os tempos e as forças estão em EggOpenConfig. Nada aqui pode depender da criatura: só da raridade.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local EggOpenConfig = require(Shared:WaitForChild("Config"):WaitForChild("EggOpenConfig"))

local GameSounds = require(script.Parent.Parent.Parent:WaitForChild("UI"):WaitForChild("GameSounds"))
local EggCopy = require(script.Parent:WaitForChild("EggCopy"))
local OpeningFx = require(script.Parent:WaitForChild("OpeningFx"))

export type Copy = typeof(EggCopy.new(1, "Comum", "Nenhum", function()
	return nil
end))
export type Fx = typeof(OpeningFx.new())
export type Show = { copy: Copy, fx: Fx, act: EggOpenConfig.Act }

local random = Random.new()
local up = Vector3.yAxis
local play = GameSounds.play

-- Um passo da animação: `step` é o número dele em EggOpenConfig. Chama `draw` a cada quadro, de 0 a 1.
local function run(show: Show, step: number, draw: (progress: number, elapsed: number) -> ())
	local seconds = show.act.seconds * show.act.steps[step]
	local elapsed = 0
	repeat
		elapsed += RunService.RenderStepped:Wait()
		draw(math.min(elapsed / seconds, 1), elapsed)
	until elapsed >= seconds
end

local function smooth(progress: number): number
	return progress * progress * (3 - 2 * progress)
end

-- Tremor do ovo no lugar, em graus.
local function wobble(elapsed: number, degrees: number, speed: number): CFrame
	local angle = math.rad(degrees)
	return CFrame.Angles(math.sin(elapsed * speed) * angle, 0, math.cos(elapsed * speed * 1.31) * angle)
end

-- Chama `run` uma vez quando o progresso passa de cada marca de `count` partes iguais.
local function newTicker(count: number, call: (index: number) -> ()): (progress: number) -> ()
	local done = 0
	return function(progress)
		while done < count and progress >= done / count do
			done += 1
			call(done)
		end
	end
end

local function dust(show: Show, position: Vector3, count: number, size: number)
	show.fx:sparks(position, count, {
		texture = "smoke",
		colors = { show.act.light[2] },
		size = size,
		speed = { 2, 7 },
		seconds = 0.7,
		drag = 4,
		clear = 0.65,
	})
end

local function glitter(show: Show, position: Vector3, count: number, speed: number, size: number, gravity: number?)
	show.fx:sparks(position, count, {
		texture = "sparkle",
		colors = show.act.light,
		size = size,
		speed = { speed * 0.4, speed },
		seconds = 0.95,
		drag = 2.5,
		gravity = gravity,
	})
end

-- Luz de dentro do ovo, que acompanha o centro dele.
local function addLight(show: Show): PointLight
	local light = Instance.new("PointLight")
	light.Color = show.act.light[2]
	light.Range = 16
	light.Brightness = 0
	light.Shadows = false
	light.Parent = show.copy.core
	return light
end

local function finale(show: Show)
	local act = show.act
	play(act.open)
	show.fx:shake(act.shake, 0.55)
	show.fx:flash(act.light[1], act.flash, 0.5)
end

-- Bicadas de dentro para fora: a cada uma, uma rachadura escura e um pedaço que salta. No fim, desmorona.
local function comum(show: Show)
	local copy, fx, act = show.copy, show.fx, show.act
	local face = copy:getFace()
	local color = EggOpenConfig.crackColor
	local paths = {
		{ Vector2.new(face + 5, 0.52), Vector2.new(face + 62, 0.8) },
		{ Vector2.new(face + 5, 0.52), Vector2.new(face - 66, 0.36) },
		{ Vector2.new(face + 5, 0.52), Vector2.new(face - 20, 0.93) },
	}
	for peck, path in paths do
		local crack = copy:addCrack(path[1], path[2], 6, 13, color, false)
		local side = if peck % 2 == 0 then -1 else 1
		play("hatchCrack", peck / 3)
		if peck >= 2 then
			copy:split(act.core, false)
			-- Os pedaços bicados saltam na direção de quem olha.
			local popped = 0
			for _, chunk in copy.chunks do
				local away = math.abs((chunk.degrees - face + 180) % 360 - 180)
				if (chunk.row == 3 or (peck == 3 and chunk.row == 2)) and away < 30 and popped < 2 then
					popped += 1
					copy:release(chunk, copy:outward(chunk) * act.throw[1] * 0.8 + up * act.throw[2])
				end
			end
		end
		dust(show, copy:getCenter(), 3, 0.7)
		run(show, peck, function(progress)
			copy:grow(crack, progress * 4)
			local jolt = (1 - progress) ^ 2
			copy.body = CFrame.new(0, math.sin(math.min(progress * 2, 1) * math.pi) * act.lift * peck / 2, 0)
				* CFrame.Angles(0, 0, math.sin(progress * 16) * jolt * 0.2 * side)
		end)
	end

	-- A tampa vira para trás e o resto cai para os lados.
	play("hatchShell")
	local lean = CFrame.Angles(0, math.rad(face), 0)
	run(show, 4, function(progress)
		local open = progress ^ 1.6
		local hinge = lean * CFrame.new(0, copy.height * 0.5, copy.scale * 0.95)
		local turn = hinge * CFrame.Angles(open * 1.5, 0, 0) * hinge:Inverse()
		for _, chunk in copy.chunks do
			if chunk.row >= 3 then
				chunk.pose = turn * chunk.home
			end
		end
	end)
	dust(show, copy:getCenter(), 8, 1.4)
	glitter(show, copy:getCenter(), 14, 13, 0.45)
	copy:burst(act.throw[1], act.throw[2])
	finale(show)
end

-- Quica cada vez mais alto; a rachadura dá a volta na cintura; a tampa estoura para cima como uma rolha.
local function incomum(show: Show)
	local copy, fx, act = show.copy, show.fx, show.act
	local face = copy:getFace()
	local floor = copy.rest * CFrame.new(0, 0.15, 0)
	for hop = 1, 3 do
		local from = face - 180 + (hop - 1) * 120
		local crack = copy:addCrack(Vector2.new(from, 0.57), Vector2.new(from + 120, 0.57), 10, 11, act.light[2], true)
		play("hatchHop", (hop - 1) / 2)
		run(show, hop, function(progress)
			copy.body = CFrame.new(0, math.sin(progress * math.pi) * act.lift * hop / 3, 0)
				* CFrame.Angles(0, smooth(progress) * math.rad(120), math.sin(progress * math.pi * 2) * 0.16)
		end)
		copy.body = CFrame.identity
		-- Bateu no chão: racha mais um terço.
		copy:split(act.core, true)
		copy:grow(crack, 1)
		play("hatchCrack", hop / 3)
		fx:wave(floor, act.light, 0.8, 1.8 + hop * 0.7, 0.35, 0.35)
		dust(show, floor.Position, 4, 0.9)
		fx:shake(act.shake * hop / 3, 0.2)
	end

	-- A pressão sobe: a tampa treme.
	play("hatchCharge", 0.2)
	run(show, 4, function(progress, elapsed)
		copy.body = wobble(elapsed, 5 * progress, 55)
		for _, chunk in copy.chunks do
			if chunk.row >= 3 then
				chunk.pose = CFrame.new(0, progress * 0.3 * math.abs(math.sin(elapsed * 40)), 0) * chunk.home
			end
		end
	end)

	-- Ploc! A tampa inteira vira um foguete, girando, e o chafariz sai da parte de baixo.
	copy.body = CFrame.identity
	play("hatchCork")
	play("hatchShell")
	fx:shake(act.shake, 0.3)
	local mouth = copy:getCenter() + up * 0.3
	glitter(show, mouth, 20, 22, 0.6)
	fx:wave(CFrame.new(mouth), act.light, 0.6, 3, 0.4, 0.4)
	fx:stream(act.seconds * act.steps[5] * 0.95, Vector3.new(0.9, 0.2, 0.9), {
		texture = "sparkle",
		colors = act.light,
		size = 0.75,
		speed = { 13, 21 },
		seconds = 0.9,
		spread = 16,
		gravity = 34,
		drag = 0,
		rate = 75,
	}, function()
		return mouth
	end)
	local bloomed = false
	run(show, 5, function(progress)
		copy.coreSize = 0.8 - 0.5 * smooth(progress)
		for _, chunk in copy.chunks do
			if chunk.row >= 3 then
				local height = 6.5 * (1 - (1 - progress) ^ 2)
				chunk.pose = CFrame.new(0, height, 0)
					* CFrame.new(0, copy.height * 0.75, 0)
					* CFrame.Angles(progress * 9, progress * 14, 0)
					* CFrame.new(0, -copy.height * 0.75, 0)
					* chunk.home
			else
				-- Pétalas: cada lado abre a partir do pé.
				local open = smooth(math.clamp((progress - 0.45) / 0.55, 0, 1))
				local petal = CFrame.Angles(0, math.rad(math.round(chunk.degrees / 72) * 72), 0) * CFrame.new(0, 0, -0.55 * copy.scale)
				chunk.pose = petal * CFrame.Angles(-open * 1.25, 0, 0) * petal:Inverse() * chunk.home
			end
		end
		if progress > 0.45 and not bloomed then
			bloomed = true
			play("hatchCrack", 1)
		end
	end)
	glitter(show, mouth, 24, 20, 0.7)
	copy:burst(act.throw[1], act.throw[2])
	finale(show)
end

-- Um pião: sobe girando, a espiral azul dá duas voltas e a casca se desenrola em um redemoinho.
local function raro(show: Show)
	local copy, fx, act = show.copy, show.fx, show.act
	local face = copy:getFace()
	local spiral = copy:addCrack(Vector2.new(face, 0.05), Vector2.new(face + 800, 0.95), 46, 5, act.light[2], true)
	local yaw = 0
	local center = copy:getCenter() + up * act.lift
	play("hatchSpin")
	local tick = newTicker(6, function(index)
		play("hatchCrack", index / 6)
	end)
	run(show, 1, function(progress, elapsed)
		yaw = -progress ^ 2.4 * 26
		copy.body = CFrame.new(0, smooth(progress) * act.lift, 0) * CFrame.Angles(0, yaw, 0) * wobble(elapsed, 3, 30)
		copy:grow(spiral, progress * 1.05)
		tick(progress)
	end)

	-- Descasca de cima para baixo. Cada pedaço entra na órbita e se afasta do ovo enquanto gira.
	copy:split(act.core, true)
	local light = addLight(show)
	play("hatchSwirl")
	fx:shake(act.shake * 0.6, 0.3)
	local order = table.clone(copy.chunks)
	table.sort(order, function(a, b)
		return if a.row ~= b.row then a.row > b.row else a.degrees < b.degrees
	end)
	local setLow, removeLow = fx:circle(act.light)
	local setHigh, removeHigh = fx:circle(act.light)
	fx:stream(act.seconds * act.steps[2], Vector3.one * 2.4, {
		texture = "sparkle",
		colors = act.light,
		size = 0.5,
		speed = { 2, 5 },
		seconds = 0.6,
		rate = 45,
	}, function()
		return center
	end)
	local peel = newTicker(7, function(index)
		play("hatchCrack", 0.4 + index / 12)
	end)
	run(show, 2, function(progress, elapsed)
		copy.body = CFrame.new(0, act.lift, 0) * CFrame.Angles(0, yaw - elapsed * 11, 0)
		peel(progress)
		for index, chunk in order do
			local out = math.clamp((progress - (index - 1) / #order * 0.72) / 0.28, 0, 1)
			if out > 0 then
				local eased = 1 - (1 - out) ^ 2
				local home = chunk.home
				local radius = 1 + eased * (1.1 + index % 3 * 0.35)
				chunk.pose = CFrame.Angles(0, -eased * 2.6, 0)
					* (home.Rotation * CFrame.Angles(eased * 2, eased * 5, 0) + Vector3.new(home.X * radius, home.Y + eased * (index % 5 - 2) * 0.24, home.Z * radius))
			end
		end
		light.Brightness = act.brightness * progress
		copy.coreSize = 1 - 0.35 * progress + 0.06 * math.sin(elapsed * 30)
		local tilt = CFrame.new(center) * CFrame.Angles(0, elapsed * 5, 0)
		setLow(tilt * CFrame.Angles(0.35, 0, 0), 2.7 * progress + 0.4, 0.3, 0.15)
		setHigh(tilt * CFrame.Angles(-0.4, 0, 0.2), 2.2 * progress + 0.4, 0.2, 0.15)
	end)

	-- Um instante apertando, e tudo é lançado de lado, na direção do giro.
	local spun = copy.body
	run(show, 3, function(progress, elapsed)
		copy.swell = 1 - 0.55 * smooth(progress)
		copy.body = spun * CFrame.Angles(0, -elapsed * 20, 0)
		copy.coreSize = 0.65 + 0.5 * progress
		setLow(CFrame.new(center), 3.1 * (1 - progress) + 0.3, 0.3, 0.1)
		setHigh(CFrame.new(center), 2.6 * (1 - progress) + 0.3, 0.2, 0.1)
	end)
	removeLow()
	removeHigh()
	copy.swell = 1
	for _, chunk in copy.chunks do
		local out = copy:outward(chunk) * Vector3.new(1, 0.4, 1)
		local side = out:Cross(up)
		copy:release(chunk, (out * 0.6 + side * 0.9) * act.throw[1] * random:NextNumber(0.6, 1.1) + up * act.throw[2] * random:NextNumber(0.2, 1.3))
	end
	copy:clearCenter()
	play("hatchShatter")
	fx:wave(CFrame.new(center), act.light, 0.5, 6, 0.8, 0.5)
	fx:wave(CFrame.new(center) * CFrame.Angles(0.5, 0, 0.3), act.light, 0.5, 4.5, 0.4, 0.6)
	glitter(show, center, 45, 30, 0.85)
	finale(show)
end

-- Raios abrem a casca no ar; tudo é engolido por um buraco negro; silêncio; e volta em uma supernova.
local function epico(show: Show)
	local copy, fx, act = show.copy, show.fx, show.act
	local face = copy:getFace()
	local floor = copy.rest.Position + up * 0.1
	local cracks = {}
	for index = 1, 7 do
		local degrees = face + index * 360 / 7
		cracks[index] = copy:addCrack(Vector2.new(degrees, 0.5), Vector2.new(degrees + random:NextNumber(-35, 35), if index % 2 == 0 then 0.96 else 0.05), 6, 14, act.light[2], true)
	end
	local function strike(from: Vector3)
		fx:bolt(function()
			return from
		end, function()
			return copy:getCenter() + (from - copy:getCenter()).Unit * 0.9
		end, act.light, 0.28, 0.24, 0.55)
	end
	-- Raios sobem do chão e racham o ovo, que flutua.
	local zap = newTicker(7, function(index)
		local angle = index * 2.4
		play("hatchZap", index / 7)
		play("hatchCrack", index / 7)
		strike(floor + Vector3.new(math.cos(angle), 0, math.sin(angle)) * 2.6)
		glitter(show, copy:getCenter(), 6, 12, 0.5)
		copy:grow(cracks[index], 1)
		fx:shake(0.08, 0.15)
	end)
	run(show, 1, function(progress, elapsed)
		copy.body = CFrame.new(0, smooth(progress) * act.lift, 0) * CFrame.Angles(0, elapsed * 0.7, 0) * wobble(elapsed, 4, 45)
		zap(progress)
	end)

	-- A casca se abre inteira e os pedaços ficam suspensos, com raios saltando do meio para eles.
	copy:split(act.core, true)
	local light = addLight(show)
	local yaw = act.seconds * act.steps[1] * 0.7
	play("hatchShell")
	play("hatchSwirl")
	fx:wave(CFrame.new(copy:getCenter()), act.light, 0.8, 4, 0.5, 0.45)
	local arc = newTicker(11, function(index)
		local chunk = copy.chunks[random:NextInteger(1, #copy.chunks)]
		play("hatchZap", random:NextNumber())
		fx:bolt(function()
			return copy:getCenter()
		end, function()
			local middle = up * copy.height / 2
			return (copy.rest * copy.body * CFrame.new(middle + (chunk.pose.Position - middle) * copy.swell)).Position
		end, act.light, 0.22, 0.2, 0.35)
		if index % 4 == 0 then
			fx:shake(0.1, 0.15)
		end
	end)
	run(show, 2, function(progress, elapsed)
		local open = 1 - (1 - math.min(progress * 2.2, 1)) ^ 3
		copy.swell = 1 + open * 0.95 + math.sin(elapsed * 9) * 0.05
		copy.body = CFrame.new(0, act.lift, 0) * CFrame.Angles(0, yaw + elapsed * 1.4, 0)
		copy.coreSize = 1 - 0.3 * open + 0.12 * math.sin(elapsed * 26)
		light.Brightness = act.brightness * open
		for index, chunk in copy.chunks do
			local spin = elapsed * (0.6 + index % 4 * 0.35)
			chunk.pose = chunk.home * CFrame.Angles(spin * open * 0.5, spin * open, 0)
		end
		arc(progress)
	end)

	-- O buraco negro: tudo é sugado em espiral, e o anel de luz gira em volta dele.
	copy:dropAura()
	play("hatchSuck")
	local core = copy.core :: Part
	core.Material = Enum.Material.SmoothPlastic
	core.Color = EggOpenConfig.hole
	local center = copy:getCenter()
	local setDisk, removeDisk = fx:circle(act.light)
	local setHalo, removeHalo = fx:circle(act.light)
	yaw += act.seconds * act.steps[2] * 1.4
	run(show, 3, function(progress, elapsed)
		for index, chunk in copy.chunks do
			local pulled = math.clamp((progress - index % 7 * 0.05) / 0.62, 0, 1) ^ 2.2
			local pose = chunk.home
			local middle = up * copy.height / 2
			chunk.pose = CFrame.new(middle)
				* CFrame.Angles(0, pulled * 5, 0)
				* CFrame.new((pose.Position - middle) * (1 - pulled) * 1.95 / math.max(copy.swell, 0.01))
				* pose.Rotation
				* CFrame.Angles(pulled * 6, pulled * 4, 0)
			if pulled >= 0.93 then
				EggCopy.setExtrasVisible(chunk, false)
			end
		end
		copy.body = CFrame.new(0, act.lift, 0) * CFrame.Angles(0, yaw + elapsed * 3, 0)
		copy.coreSize = 0.75 + 0.35 * math.sin(math.min(progress * 1.3, 1) * math.pi * 0.5)
		light.Brightness = act.brightness * (1 - progress)
		local disk = CFrame.new(center) * CFrame.Angles(0.42, elapsed * 9, 0.12)
		setDisk(disk, 3.4 - 1.9 * progress, 0.75, 0.05)
		setHalo(disk, 2.4 - 1.25 * progress, 0.3, 0)
	end)

	-- Encolhe até quase sumir. Um instante de silêncio...
	run(show, 4, function(progress, elapsed)
		copy.coreSize = 1.1 * (1 - progress) ^ 2 + 0.06
		local disk = CFrame.new(center) * CFrame.Angles(0.42, elapsed * 14, 0.12)
		setDisk(disk, 1.5 * (1 - progress) + 0.1, 0.5 * (1 - progress) + 0.08, 0)
		setHalo(disk, 1.15 * (1 - progress) + 0.05, 0.2, 0)
	end)
	removeDisk()
	removeHalo()

	-- ...e a supernova: os pedaços saem todos do mesmo ponto.
	copy.swell = 1
	for _, chunk in copy.chunks do
		EggCopy.setExtrasVisible(chunk, true)
		chunk.pose = CFrame.new(up * copy.height / 2) * chunk.home.Rotation
	end
	copy:burst(act.throw[1], act.throw[2])
	play("hatchBoom")
	play("hatchShatter")
	for index = 0, 2 do
		fx:wave(CFrame.new(center) * CFrame.Angles(index * 1.05, index * 0.8, 0), act.light, 0.4, 7.5 - index, 0.9, 0.55 + index * 0.08)
	end
	for index = 1, 5 do
		local angle = index * 1.257
		fx:bolt(function()
			return center
		end, function()
			return center + Vector3.new(math.cos(angle) * 5, random:NextNumber(-0.5, 3), math.sin(angle) * 5)
		end, act.light, 0.4, 0.35, 0.8)
	end
	glitter(show, center, 60, 42, 1.1)
	dust(show, center, 12, 3)
	finale(show)
end

-- A casca vira ouro de baixo para cima, feixes de sol furam as rachaduras, três raios caem do céu e ela vira fogos.
local function lendario(show: Show)
	local copy, fx, act = show.copy, show.fx, show.act
	local face = copy:getFace()
	local gold = EggOpenConfig.gold
	local floor = copy.rest * CFrame.new(0, 0.15, 0)
	local count = EggOpenConfig.rays
	copy:split(act.core, true)
	local light = addLight(show)

	-- O banho de ouro.
	play("hatchGold")
	fx:stream(act.seconds * act.steps[1], Vector3.new(3, 0.2, 3), {
		texture = "sparkle",
		colors = act.light,
		size = 0.7,
		speed = { 4, 9 },
		seconds = 0.8,
		spread = 8,
		rate = 40,
		drag = 0,
	}, function()
		return floor.Position
	end)
	local setGold, removeGold = fx:circle(act.light)
	local goldAt = 0 -- o último pedaço que virou ouro
	run(show, 1, function(progress, elapsed)
		local line = progress * 1.15
		for index, chunk in copy.chunks do
			if chunk.home.Y / copy.height <= line then
				for number, piece in chunk.panels do
					if piece.part.Material ~= Enum.Material.Metal then
						piece.part.Material = Enum.Material.Metal
						piece.part.Color = gold[(index + number) % 2 + 1]
						piece.part.Reflectance = 0.12
						goldAt = os.clock()
					end
				end
				for _, piece in chunk.extras do
					piece.part.Color = piece.part.Color:Lerp(gold[1], 0.12)
				end
			end
		end
		local pop = math.exp((goldAt - os.clock()) * 6)
		copy.body = CFrame.new(0, smooth(progress) * act.lift * 0.4, 0) * CFrame.Angles(0, progress ^ 2 * 2, 0) * wobble(elapsed, 2 + pop * 4, 38)
		setGold(copy.rest * copy.body * CFrame.new(0, math.min(line, 1) * copy.height, 0), 1.55 * copy.scale, 0.4, 0.1 + math.max(progress - 0.8, 0) * 4.5)
	end)
	removeGold()

	-- Os feixes: um por rachadura, e giram com o ovo.
	local rays: { { from: Attachment, to: Attachment, beam: Beam, direction: Vector3, born: number } } = {}
	local cracks = {}
	for index = 1, count do
		local degrees = face + index * 360 * 0.382
		local y = 0.2 + (index * 0.618 % 1) * 0.65
		cracks[index] = copy:addCrack(Vector2.new(degrees - 30, y - 0.13), Vector2.new(degrees + 30, y + 0.13), 6, 15, act.light[1], true)
	end
	local yaw = 2
	local seconds = act.seconds * act.steps[2]
	local shoot = newTicker(count, function(index)
		local degrees = math.rad(face + index * 360 * 0.382)
		local y = 0.2 + (index * 0.618 % 1) * 0.65
		local direction = (CFrame.Angles(0, degrees, 0) * CFrame.Angles((y - 0.4) * 1.3, 0, 0)).LookVector
		local from, to = fx:point(), fx:point()
		local beam = OpeningFx.beam(from, to, act.light, 0.15, 1.9)
		beam.Transparency = NumberSequence.new(0.1, 1)
		table.insert(rays, { from = from, to = to, beam = beam, direction = direction, born = index / count })
		copy:grow(cracks[index], 1)
		play("hatchCrack", index / count)
		play("hatchRay", index / count)
		fx:shake(0.06, 0.15)
	end)
	local function moveRays(progress: number, strength: number)
		local base = copy.rest * copy.body
		local center = copy:getCenter()
		for _, ray in rays do
			local grown = math.clamp((progress - ray.born) * 6 + 0.35, 0, 1) * strength
			local direction = base:VectorToWorldSpace(ray.direction)
			ray.from.WorldPosition = center + direction * 0.7
			ray.to.WorldPosition = center + direction * (0.8 + 7.5 * grown)
			ray.beam.Width1 = 1.9 * grown
		end
	end
	play("hatchCharge", 0.5)
	run(show, 2, function(progress, elapsed)
		yaw = 2 + elapsed * 0.8 + progress ^ 3 * 5
		copy.body = CFrame.new(0, act.lift * (0.4 + 0.6 * smooth(progress)), 0) * CFrame.Angles(0, yaw, 0) * wobble(elapsed, 2 + 3 * progress, 50)
		copy.swell = 1 + 0.12 * progress + 0.03 * math.sin(elapsed * 22)
		copy.coreSize = 1 + 0.1 * progress
		light.Brightness = act.brightness * progress
		shoot(progress)
		moveRays(progress, 1)
	end)

	-- Três raios de sol caem do céu; a cada um, a casca abre mais.
	local center = copy:getCenter()
	local bolts = newTicker(3, function(index)
		play("hatchThunder", index / 3)
		play("hatchShell")
		fx:column(floor.Position, 26, 1.6 + index * 0.9, act.light, 0.55)
		fx:bolt(function()
			return center + Vector3.new(random:NextNumber(-2, 2), 16, random:NextNumber(-2, 2))
		end, function()
			return center
		end, act.light, 0.5, 0.3, 1.1)
		fx:wave(floor, act.light, 0.6, 2.5 + index * 1.4, 0.6, 0.45)
		glitter(show, center, 12, 24, 0.8, 20)
		fx:shake(act.shake * index / 4, 0.3)
	end)
	run(show, 3, function(progress, elapsed)
		bolts(progress)
		local since = progress * 3 % 1
		copy.swell = 1.12 + math.floor(math.min(progress * 3, 2.99)) * 0.2 + 0.22 * (1 - since) ^ 3 + 0.03 * math.sin(elapsed * 40)
		copy.body = CFrame.new(0, act.lift, 0) * CFrame.Angles(0, yaw + elapsed * (5 + progress * 7), 0) * wobble(elapsed, 5, 60)
		moveRays(2, 1 + 0.35 * progress)
	end)

	-- Fogos: a casca sobe em arco e cai como chuva de ouro, com estouros em volta.
	for _, ray in rays do
		ray.from:Destroy()
		ray.to:Destroy()
	end
	copy.swell = 1
	copy:burst(act.throw[1], act.throw[2], EggOpenConfig.shardSeconds * 1.5, EggOpenConfig.gravity * 0.75)
	play("hatchBoom")
	play("hatchShatter")
	fx:column(floor.Position, 40, 5, act.light, 0.9)
	fx:wave(CFrame.new(center), act.light, 0.6, 9, 1.2, 0.6)
	fx:wave(floor, act.light, 0.6, 7, 0.8, 0.8)
	glitter(show, center, 60, 44, 1.2, 30)
	for index = 1, EggOpenConfig.fireworks do
		local angle = index * 2.4
		local spot = center + Vector3.new(math.cos(angle) * 4.6, 1.5 + index % 3 * 1.2, math.sin(angle) * 4.6)
		local lit = false
		fx:over(0.12 + index * 0.16, function(progress)
			if progress >= 1 and not lit then
				lit = true
				play("hatchFirework", index / EggOpenConfig.fireworks)
				glitter(show, spot, 22, 17, 0.75, 14)
				fx:wave(CFrame.new(spot) * CFrame.Angles(angle, 0, 1), act.light, 0.2, 1.9, 0.3, 0.35)
			end
		end)
	end
	finale(show)
end

-- Três batidas de coração, a casca explode e o tempo para; os pedaços viram uma fênix que bate as asas, se fecha
-- como um casulo de fogo e explode até o céu.
local function mitico(show: Show)
	local copy, fx, act = show.copy, show.fx, show.act
	local face = copy:getFace()
	local floor = copy.rest * CFrame.new(0, 0.12, 0)
	local middle = up * copy.height / 2

	-- O círculo no chão, com pontas de luz que giram.
	local rings = {}
	for index = 1, 3 do
		local set, remove = fx:circle(act.light)
		rings[index] = { set = set, remove = remove }
	end
	local spikes: { { from: Attachment, to: Attachment } } = {}
	for _ = 1, 10 do
		local from, to = fx:point(), fx:point()
		local beam = OpeningFx.beam(from, to, act.light, 0.5, 0.05)
		beam.Transparency = NumberSequence.new(0.1, 0.8)
		table.insert(spikes, { from = from, to = to })
	end
	local startedAt = os.clock()
	local function drawCircle(size: number, height: number)
		local clock = os.clock() - startedAt
		for index, ring in rings do
			ring.set(floor * CFrame.new(0, 0.05 * index, 0) * CFrame.Angles(0, clock * index, 0), (1.5 + index * 0.75) * size, 0.12 + 0.1 * index, 0.05)
		end
		for index, spike in spikes do
			local at = floor * CFrame.Angles(0, index / #spikes * math.pi * 2 + clock * 1.1, 0) * CFrame.new(0, 0, -3 * size)
			spike.from.CFrame = CFrame.new(at.Position)
			spike.to.CFrame = CFrame.new((at * CFrame.new(0, height * (0.7 + 0.3 * math.sin(clock * 9 + index * 2)), -0.5)).Position)
		end
	end
	local function removeCircle()
		for _, ring in rings do
			ring.remove()
		end
		for _, spike in spikes do
			spike.from:Destroy()
			spike.to:Destroy()
		end
	end

	-- As batidas: a cada uma o ovo incha, a luz pulsa e a rede de rachaduras avança.
	local cracks = {}
	for beat = 1, 3 do
		for index = 1, 4 do
			local degrees = face + index * 90 + beat * 30
			table.insert(cracks, { beat = beat, crack = copy:addCrack(Vector2.new(degrees, 0.48), Vector2.new(degrees + 45 - beat * 22, if (index + beat) % 2 == 0 then 0.97 else 0.04), 6, 13, act.light[2], true) })
		end
	end
	copy:split(act.core, true)
	local light = addLight(show)
	fx:stream(act.seconds * (act.steps[1] + act.steps[2]), Vector3.new(6, 0.2, 6), {
		texture = "sparkle",
		colors = act.light,
		size = 0.6,
		speed = { 3, 7 },
		seconds = 1.2,
		spread = 6,
		drag = 0,
		rate = 45,
	}, function()
		return floor.Position
	end)
	local beatAt = 0
	local beats = newTicker(3, function(beat)
		beatAt = os.clock()
		play("hatchHeart", beat / 3)
		play("hatchCrack", beat / 3)
		play("hatchShell", beat / 3)
		for _, entry in cracks do
			if entry.beat == beat then
				copy:grow(entry.crack, 1)
			end
		end
		fx:wave(floor, act.light, 0.8, 3 + beat * 1.3, 0.5 + beat * 0.15, 0.6)
		fx:wave(CFrame.new(copy:getCenter()), act.light, 1, 2 + beat * 0.8, 0.35, 0.45)
		glitter(show, copy:getCenter(), 8 * beat, 16, 0.7)
		fx:shake(0.1 * beat, 0.3)
	end)
	run(show, 1, function(progress, elapsed)
		beats(progress)
		local pulse = math.exp((beatAt - os.clock()) * 4.5)
		copy.swell = 1 + pulse * (0.16 + 0.12 * progress)
		copy.coreSize = 1 + pulse * 0.2
		light.Brightness = act.brightness * (0.25 + 0.5 * pulse)
		copy.body = CFrame.new(0, act.lift * smooth(progress), 0) * wobble(elapsed, 1 + 4 * progress, 45)
		drawCircle(math.min(progress * 5, 1), 0.6 + 1.6 * progress)
	end)

	-- Explode... e o tempo para: os pedaços ficam parados no ar.
	copy:dropAura()
	local center = copy:getCenter()
	play("hatchShatter")
	play("hatchFreeze")
	fx:shake(0.35, 0.3)
	fx:wave(CFrame.new(center), act.light, 0.6, 5.5, 0.8, 0.4)
	glitter(show, center, 30, 30, 0.9)
	copy.body = CFrame.new(0, act.lift, 0)
	copy.swell = 1
	local frozen: { CFrame } = {}
	for index, chunk in copy.chunks do
		local away = (chunk.home.Position - middle).Unit
		local distance = random:NextNumber(1.7, 3.3)
		frozen[index] = CFrame.new(middle + away * Vector3.new(1, 0.75, 1) * distance)
			* chunk.home.Rotation
			* CFrame.Angles(random:NextNumber(-1.5, 1.5), random:NextNumber(-1.5, 1.5), random:NextNumber(-1.5, 1.5))
	end
	run(show, 2, function(progress, elapsed)
		-- Quase todo o caminho nos primeiros instantes; depois só deslizam.
		local out = 1 - (1 - math.min(progress * 5, 1)) ^ 3 * 0.9 - 0.1 * (1 - progress)
		for index, chunk in copy.chunks do
			chunk.pose = chunk.home:Lerp(frozen[index], out) * CFrame.Angles(0, elapsed * 0.25, 0)
		end
		copy.coreSize = 0.8 - 0.1 * progress
		light.Brightness = act.brightness * 0.5
		drawCircle(1, 2.2)
	end)

	-- Os pedaços pegam fogo e viram penas: metade para cada asa, e quatro para a cauda.
	play("hatchFlame")
	local turn = CFrame.Angles(0, math.rad(face), 0) -- de frente para quem olha
	local colors = EggOpenConfig.feathers
	local feathers: { { side: number, along: number, tail: boolean } } = {}
	local perWing = (#copy.chunks - 5) / 2
	for index, chunk in copy.chunks do
		local tail = index > perWing * 2
		local side = if index % 2 == 0 then 1 else -1
		local along = if tail then (index - perWing * 2 - 1) / 4 else math.floor((index - 1) / 2) / (perWing - 1)
		feathers[index] = { side = side, along = along, tail = tail }
		-- Os enfeites queimam; as placas esticam e viram fogo.
		for _, piece in chunk.extras do
			piece.part:Destroy()
		end
		table.clear(chunk.extras)
		for number, piece in chunk.panels do
			local color = if along < 0.5 then colors[1]:Lerp(colors[2], along * 2) else colors[2]:Lerp(colors[3], along * 2 - 1)
			local length = if tail then 2.6 else 1.25 + 1.5 * along
			piece.part.Material = Enum.Material.Neon
			piece.part.Color = if number == 1 then color else color:Lerp(colors[1], 0.5)
			piece.part.Size = if number == 1 then Vector3.new(0.42, length, 0.12) else Vector3.new(0.3, length * 0.6, 0.16)
			piece.offset = CFrame.new(0, if number == 1 then -length / 2 else -length * 0.3, if number == 1 then 0 else -0.08)
		end
	end
	local span = EggOpenConfig.wingSpan
	-- `flap`: ângulo da asa em radianos; `fold`: de 0, aberta, a 1, fechada em volta do ovo.
	local function feather(index: number, flap: number, fold: number): CFrame
		local info = feathers[index]
		if info.tail then
			local fan = (info.along - 0.5) * 1.1
			return turn * CFrame.new(fan * 0.9, copy.height * 0.28, 0.25) * CFrame.Angles(0.25, 0, fan * (1 - fold))
		end
		local along = info.along
		local angle = flap * (0.35 + 0.65 * along)
		local reach = 0.45 + span * along
		local x = reach * math.cos(angle)
		local y = copy.height * 0.55 + 1.25 * math.sin(along * 2.4) + reach * math.sin(angle)
		-- Fechada, a asa abraça o ovo.
		local wrap = along * 3.2 * info.side
		local open = turn * CFrame.new(info.side * x, y, 0.15) * CFrame.Angles(0, 0, info.side * (0.12 + 0.95 * along + angle * 0.6))
		local closed = turn * CFrame.Angles(0, wrap, 0) * CFrame.new(info.side * 0.1, copy.height * (0.95 - 0.15 * (along * 4 % 1)), 1.25) * CFrame.Angles(0.1, 0, 0)
		return open:Lerp(closed, fold)
	end
	run(show, 3, function(progress)
		for index, chunk in copy.chunks do
			local along = feathers[index].along
			local arrive = smooth(math.clamp((progress - along * 0.3) / 0.7, 0, 1))
			chunk.pose = frozen[index]:Lerp(feather(index, 0.35, 0), arrive)
		end
		copy.coreSize = 0.7 + 0.15 * progress
		light.Brightness = act.brightness * (0.5 + 0.5 * progress)
		drawCircle(1, 2.2)
	end)
	fx:stream(act.seconds * (act.steps[4] + act.steps[5] * 0.6), Vector3.new(2.2, 2.2, 2.2), {
		texture = "fire",
		colors = { colors[1], colors[3] },
		size = 1.5,
		speed = { 3, 6 },
		seconds = 0.5,
		spread = 25,
		rate = 38,
		clear = 0.35,
	}, function()
		return copy:getCenter()
	end)

	-- A fênix bate as asas e sobe.
	local flaps = EggOpenConfig.flaps
	local gust = newTicker(flaps, function(index)
		play("hatchWings", index / flaps)
		fx:wave(floor, act.light, 1, 6 + index, 0.8, 0.6)
		dust(show, floor.Position, 8, 2)
		fx:shake(0.18, 0.3)
	end)
	run(show, 4, function(progress)
		gust(progress)
		local beat = progress * flaps * math.pi * 2
		local flap = 0.35 + 0.75 * math.sin(beat - 0.6) * math.min(progress * 8, 1)
		for index, chunk in copy.chunks do
			chunk.pose = feather(index, flap, 0)
		end
		copy.body = CFrame.new(0, act.lift + 0.45 * progress + 0.3 * math.cos(beat), 0)
		copy.coreSize = 0.85 + 0.08 * math.sin(beat * 2)
		drawCircle(1 + 0.12 * math.sin(beat), 2.4)
	end)

	-- Fecha-se como um casulo e concentra tudo.
	play("hatchSuck")
	local last = 0.35 + 0.75 * math.sin(flaps * math.pi * 2 - 0.6)
	run(show, 5, function(progress, elapsed)
		local fold = smooth(math.min(progress * 1.5, 1))
		for index, chunk in copy.chunks do
			chunk.pose = feather(index, last, fold)
		end
		copy.swell = 1 - 0.2 * progress
		copy.coreSize = 0.85 - 0.25 * fold
		copy.body = CFrame.new(0, act.lift + 0.75 - 0.5 * progress, 0) * CFrame.Angles(0, progress ^ 2 * 7, 0) * wobble(elapsed, 4 * progress, 70)
		drawCircle(1 - 0.75 * progress, 2.4 + 2 * progress)
	end)
	removeCircle()

	-- A explosão final: uma coluna até o céu, ondas para todos os lados e penas de fogo que caem devagar.
	center = copy:getCenter()
	copy.swell = 1
	copy:burst(act.throw[1], act.throw[2], EggOpenConfig.shardSeconds * 1.8, EggOpenConfig.gravity * 0.45)
	play("hatchBoom")
	play("hatchThunder", 0)
	fx:column(floor.Position, 90, 8, act.light, 1.3)
	for index = 0, 3 do
		fx:wave(CFrame.new(center) * CFrame.Angles(index * 0.8, index, 0), act.light, 0.5, 11 - index * 1.3, 1.5 - index * 0.2, 0.55 + index * 0.12)
	end
	fx:wave(floor, act.light, 0.8, 13, 1.3, 0.9)
	fx:sparks(center, 26, { texture = "fire", colors = { colors[1], colors[3] }, size = 3, speed = { 8, 20 }, seconds = 0.7, drag = 4, clear = 0.2 })
	glitter(show, center, 80, 52, 1.4, 12)
	fx:stream(1.1, Vector3.new(7, 1, 7), {
		texture = "sparkle",
		colors = act.light,
		size = 0.6,
		speed = { 0, 1 },
		seconds = 1.2,
		gravity = 9,
		drag = 0.5,
		rate = 50,
	}, function()
		return center + up * 5
	end)
	finale(show)
end

return {
	["Comum"] = comum,
	["Incomum"] = incomum,
	["Raro"] = raro,
	["Épico"] = epico,
	["Lendário"] = lendario,
	["Mítico"] = mitico,
} :: { [string]: (Show) -> () }
