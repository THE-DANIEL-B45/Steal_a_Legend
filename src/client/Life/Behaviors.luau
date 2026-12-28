--!strict
-- Jeitos de se mexer, prontos para qualquer bicho de Kit.rig. Cada função já registra o bicho em `kit`.
-- As posições são do mundo: use kit:at(...).Position ou kit:ledge(...).Position. A frente do bicho é Z negativo.
local Kit = require(script.Parent:WaitForChild("Kit"))
local Path = require(script.Parent:WaitForChild("Path"))

-- Balanço de uma junta: asa, cauda, perna. Graus em cada eixo e voltas por segundo.
export type Swing = {
	joint: string,
	turn: Vector3, -- graus para cada lado
	rate: number,
	phase: number?, -- de 0 a 1
	rest: Vector3?, -- graus no meio do balanço
}

local Behaviors = {}

local random = Random.new()

local function between(range: { number }): number
	return random:NextNumber(range[1], range[2])
end

local function angles(degrees: Vector3): CFrame
	return CFrame.Angles(math.rad(degrees.X), math.rad(degrees.Y), math.rad(degrees.Z))
end

-- Pose das juntas neste instante. `amount` de 0 a 1 diminui o balanço.
function Behaviors.swing(swings: { Swing }?, time: number, amount: number?): { [string]: CFrame }
	local joints: { [string]: CFrame } = {}
	for _, item in swings or {} do
		local wave = math.sin((time * item.rate + (item.phase or 0)) * math.pi * 2) * (amount or 1)
		joints[item.joint] = angles((item.rest or Vector3.zero) + item.turn * wave)
	end
	return joints
end

-- Voa ou nada em circuito fechado. `glide`: parte do tempo em que plana, sem bater as asas.
function Behaviors.circuit(kit: Kit.Kit, rig: Kit.Rig, options: {
	points: { Vector3 },
	speed: number, -- studs por segundo
	start: number?, -- de 0 a 1
	swings: { Swing }?,
	glide: number?,
	bank: number?, -- graus de inclinação nas curvas
	bob: number?, -- sobe e desce, em studs
	far: boolean?,
})
	local path = Path.new(options.points, true)
	local travelled = (options.start or random:NextNumber()) * path.length
	local phase = random:NextNumber(0, 10)
	kit:move(rig, function(dt, context)
		travelled = (travelled + options.speed * dt) % path.length
		local here, ahead = path.at(travelled), path.at(travelled + options.speed * 0.5)
		local side = here:VectorToObjectSpace(ahead.LookVector).X
		local time = context.time + phase
		local glide = options.glide or 0
		local amount = if glide > 0 and (time * 0.23) % 1 < glide then 0.12 else 1
		local lift = math.sin(time * 1.7) * (options.bob or 0)
		rig.pose(
			here * CFrame.new(0, lift, 0) * CFrame.Angles(0, 0, -side * math.rad(options.bank or 25)),
			Behaviors.swing(options.swings, time, amount)
		)
	end, options.far)
end

-- Esvoaça sem rumo dentro de uma caixa: borboletas, vagalumes, libélulas.
function Behaviors.flutter(kit: Kit.Kit, rig: Kit.Rig, options: {
	center: Vector3,
	size: Vector3, -- da caixa
	speed: number,
	swings: { Swing }?,
	jitter: number?, -- tremido do voo, em studs
	pause: { number }?, -- segundos parado entre um voo e outro
	flee: number?, -- distância do jogador que faz o bicho mudar de rumo
})
	local position = options.center
	local target = position
	local heading = -Vector3.zAxis
	local phase = random:NextNumber(0, 10)
	local waitUntil = 0
	local function choose()
		target = options.center
			+ Vector3.new(random:NextNumber(-0.5, 0.5), random:NextNumber(-0.5, 0.5), random:NextNumber(-0.5, 0.5)) * options.size
	end
	choose()
	position = target
	choose()
	kit:move(rig, function(dt, context)
		local time = context.time
		local offset = target - position
		if options.flee and (position - context.player).Magnitude < options.flee then
			waitUntil = 0
			local away = (position - context.player) * Vector3.new(1, 0, 1)
			if away.Magnitude > 0.1 and offset:Dot(away) < 0 then
				choose()
				offset = target - position
			end
		end
		if offset.Magnitude < 0.8 then
			choose()
			waitUntil = if options.pause then time + between(options.pause) else 0
		elseif time >= waitUntil then
			heading = heading:Lerp(offset.Unit, math.min(dt * 2.5, 1))
			if heading.Magnitude < 0.05 then
				heading = offset.Unit
			end
			position += heading.Unit * math.min(options.speed * dt, offset.Magnitude)
		end
		local jitter = options.jitter or 0.25
		local shake = Vector3.new(math.sin(time * 3.1 + phase), math.sin(time * 5.3 + phase * 2), math.cos(time * 2.7 + phase)) * jitter
		local flat = heading * Vector3.new(1, 0.4, 1)
		rig.pose(
			CFrame.lookAlong(position + shake, if flat.Magnitude > 0.05 then flat else -Vector3.zAxis),
			Behaviors.swing(options.swings, time + phase)
		)
	end)
end

-- Anda ou pula por um pedaço de chão, para, e foge do jogador.
function Behaviors.roam(kit: Kit.Kit, rig: Kit.Rig, options: {
	center: Vector3, -- y é a altura do chão
	size: Vector2, -- x e z da área
	speed: number,
	hop: { height: number, length: number }?, -- sem isto, anda
	pause: { number },
	flee: { distance: number, speed: number }?,
	walk: { Swing }?, -- só andando
	idle: { Swing }?, -- só parado
	turnSpeed: number?,
})
	local half = Vector3.new(options.size.X, 0, options.size.Y) / 2
	local position = options.center
	local target = position
	local yaw = random:NextNumber(0, math.pi * 2)
	local waitUntil = 0
	local travelled = 0
	local phase = random:NextNumber(0, 10)
	local scared = false
	local function clampInside(spot: Vector3): Vector3
		local low, high = options.center - half, options.center + half
		return Vector3.new(math.clamp(spot.X, low.X, high.X), options.center.Y, math.clamp(spot.Z, low.Z, high.Z))
	end
	local function choose(): Vector3
		return options.center + Vector3.new(random:NextNumber(-1, 1) * half.X, 0, random:NextNumber(-1, 1) * half.Z)
	end
	position = choose()
	target = position
	kit:move(rig, function(dt, context)
		local flee = options.flee
		if flee then
			local away = (position - context.player) * Vector3.new(1, 0, 1)
			if away.Magnitude < flee.distance and math.abs(position.Y - context.player.Y) < 12 then
				if not scared or (target - position).Magnitude < 1 then
					scared = true
					local direction = if away.Magnitude > 0.1 then away.Unit else Vector3.xAxis
					local spot = clampInside(position + direction * flee.distance * 1.5)
					-- Encurralado na borda: passa para o lado mais longe do jogador.
					if (spot - position).Magnitude < 3 then
						for _ = 1, 6 do
							local other = choose()
							if (other - context.player).Magnitude > (spot - context.player).Magnitude then
								spot = other
							end
						end
					end
					target = spot
				end
				waitUntil = 0
			elseif away.Magnitude > flee.distance * 1.6 then
				scared = false
			end
		end
		local offset = target - position
		local moving = context.time >= waitUntil and offset.Magnitude > 0.3
		if moving then
			local speed = if scared and flee then flee.speed else options.speed
			local wanted = math.atan2(-offset.X, -offset.Z)
			local difference = (wanted - yaw + math.pi) % (math.pi * 2) - math.pi
			yaw += difference * math.min(dt * (options.turnSpeed or 8), 1)
			local step = math.min(speed * dt, offset.Magnitude)
			position += offset.Unit * step
			travelled += step
		elseif offset.Magnitude <= 0.3 then
			target = choose()
			waitUntil = context.time + between(options.pause)
			travelled = 0
		end
		local lift, tilt = 0, 0
		local hop = options.hop
		if hop and moving then
			local progress = travelled / hop.length % 1
			lift = 4 * hop.height * progress * (1 - progress)
			tilt = math.rad(18) * (1 - 2 * progress)
		end
		rig.pose(
			CFrame.new(position + Vector3.yAxis * lift) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(tilt, 0, 0),
			Behaviors.swing(if moving then options.walk else options.idle, context.time + phase)
		)
	end)
end

-- Salta em arco de um ponto da água a outro e some até o próximo salto. `splash` recebe onde bateu na água.
function Behaviors.leap(kit: Kit.Kit, rig: Kit.Rig, options: {
	from: Vector3, -- na superfície da água
	to: Vector3,
	height: number,
	seconds: number,
	every: { number }, -- segundos entre um salto e o próximo
	delay: number?, -- do primeiro salto
	depth: number?, -- de onde ele sai e até onde afunda; o chão esconde
	spin: number?, -- voltas em torno do próprio corpo
	swings: { Swing }?,
	splash: ((position: Vector3) -> ())?,
})
	local startsAt: number? = nil
	local from, to = options.from, options.to
	local out, back = false, false
	kit:onSleep(function() -- ninguém fica parado no ar
		rig.hide()
		startsAt = nil
		out, back = false, false
	end)
	kit:move(nil, function(_, context)
		if not startsAt then
			startsAt = context.time + (options.delay or random:NextNumber(0, options.every[2]))
		end
		local progress = (context.time - startsAt :: number) / options.seconds
		if progress < 0 then
			rig.hide()
			return
		elseif progress >= 1 then
			rig.hide()
			startsAt = context.time + between(options.every)
			from, to = to, from
			out, back = false, false
			return
		end
		local depth = options.depth or 3
		local function spot(share: number): Vector3
			return from:Lerp(to, share) + Vector3.yAxis * ((options.height + depth) * 4 * share * (1 - share) - depth)
		end
		local here = spot(progress)
		if options.splash then
			if not out and here.Y > from.Y then
				out = true
				options.splash(from)
			elseif out and not back and progress > 0.5 and here.Y < from.Y + 1 then
				back = true
				options.splash(to)
			end
		end
		rig.pose(
			CFrame.lookAt(here, spot(progress + 0.02)) * CFrame.Angles(0, 0, progress * (options.spin or 0) * math.pi * 2),
			Behaviors.swing(options.swings, context.time)
		)
	end)
end

-- Flutua no lugar, balançando e girando devagar: águas-vivas, lanternas, cristais, espíritos.
function Behaviors.float(kit: Kit.Kit, rig: Kit.Rig, options: {
	at: CFrame,
	bob: number, -- studs
	sway: number?, -- studs para os lados
	rate: number?, -- balanços por segundo
	spin: number?, -- graus por segundo
	swings: { Swing }?,
	far: boolean?,
})
	local phase = random:NextNumber(0, 10)
	local rate = (options.rate or 0.2) * math.pi * 2
	kit:move(rig, function(_, context)
		local time = context.time + phase
		local sway = options.sway or 0
		local offset = Vector3.new(math.sin(time * rate * 0.7) * sway, math.sin(time * rate) * options.bob, math.cos(time * rate * 0.5) * sway)
		rig.pose(
			(options.at + offset) * CFrame.Angles(0, math.rad(options.spin or 0) * time, 0),
			Behaviors.swing(options.swings, time)
		)
	end, options.far)
end

-- Corpo comprido em pedaços (a cabeça é o primeiro), que ondula ao longo de um circuito: dragão, serpente.
function Behaviors.serpent(kit: Kit.Kit, segments: { Kit.Rig }, options: {
	points: { Vector3 },
	speed: number,
	spacing: number, -- studs entre os pedaços
	wave: number?, -- altura da onda do corpo, em studs
	waveLength: number?, -- em studs
	start: number?,
	swings: { Swing }?, -- da cabeça
	far: boolean?,
})
	local path = Path.new(options.points, true)
	local travelled = (options.start or random:NextNumber()) * path.length
	kit:move(segments[1], function(dt, context)
		travelled = (travelled + options.speed * dt) % path.length
		local wave, length = options.wave or 0, options.waveLength or 20
		local function spot(distance: number): Vector3
			return path.at(distance).Position + Vector3.yAxis * math.sin(distance / length * math.pi * 2) * wave
		end
		for index, segment in segments do
			local distance = travelled - (index - 1) * options.spacing
			segment.pose(
				CFrame.lookAt(spot(distance), spot(distance + 1)),
				if index == 1 then Behaviors.swing(options.swings, context.time) else nil
			)
		end
	end, options.far)
end

-- Parado num poleiro: de vez em quando vira a junta `head` para um lado; perto do jogador, olha para ele.
function Behaviors.perch(kit: Kit.Kit, rig: Kit.Rig, options: {
	at: CFrame,
	head: string,
	turn: number, -- graus que a cabeça vira
	every: { number },
	notice: number?, -- distância em que olha para o jogador
	swings: { Swing }?,
})
	local wanted, current, changesAt = 0, 0, 0
	local phase = random:NextNumber(0, 10)
	kit:move(rig, function(dt, context)
		if context.time > changesAt then
			changesAt = context.time + between(options.every)
			wanted = random:NextNumber(-1, 1) * options.turn
		end
		local goal = wanted
		if options.notice and (context.player - options.at.Position).Magnitude < options.notice then
			local spot = options.at:PointToObjectSpace(context.player)
			goal = math.clamp(math.deg(math.atan2(-spot.X, -spot.Z)), -options.turn, options.turn)
		end
		current += (goal - current) * math.min(dt * 6, 1)
		local joints = Behaviors.swing(options.swings, context.time + phase)
		joints[options.head] = CFrame.Angles(0, math.rad(current), 0) * (joints[options.head] or CFrame.identity)
		rig.pose(options.at, joints)
	end)
end

-- Travessia do céu, em grupo, de `from` a `to`; depois some e volta após `every` segundos.
-- `formation` é a posição de cada um em relação ao primeiro, já virado para a frente.
function Behaviors.cross(kit: Kit.Kit, rigs: { Kit.Rig }, options: {
	from: Vector3,
	to: Vector3,
	speed: number,
	every: { number },
	delay: number?,
	formation: { Vector3 }?,
	arc: number?, -- studs que sobem no meio do caminho
	bob: number?,
	swings: { Swing }?,
	glide: number?,
	when: ("night" | "day")?,
	changes: ((from: Vector3, to: Vector3) -> (Vector3, Vector3))?, -- sorteia outra rota a cada volta
})
	local from, to = options.from, options.to
	local startsAt: number? = nil
	local function hide()
		for _, rig in rigs do
			rig.hide()
		end
	end
	kit:move(nil, function(_, context)
		if not startsAt then
			startsAt = context.time + (options.delay or random:NextNumber(0, options.every[2]))
		end
		local travelled = (context.time - startsAt :: number) * options.speed
		local length = (to - from).Magnitude
		if travelled < 0 then
			-- Fora do seu horário, espera sem aparecer.
			if options.when and (options.when == "night") ~= (context.night > 0.5) then
				startsAt = math.max(startsAt :: number, context.time + 1)
			end
			hide()
			return
		elseif travelled > length then
			hide()
			startsAt = context.time + between(options.every)
			if options.changes then
				from, to = options.changes(options.from, options.to)
			end
			return
		end
		local progress = travelled / length
		local lift = (options.arc or 0) * 4 * progress * (1 - progress)
		local base = CFrame.lookAt(from:Lerp(to, progress), to) + Vector3.yAxis * lift
		local pitch = math.atan((options.arc or 0) * 4 * (1 - 2 * progress) / length)
		for index, rig in rigs do
			local place = if options.formation then options.formation[index] else Vector3.zero
			local time = context.time + index * 0.37
			local glide = options.glide or 0
			local amount = if glide > 0 and (time * 0.21) % 1 < glide then 0.12 else 1
			local bob = math.sin(time * 1.3) * (options.bob or 0)
			rig.pose(
				base * CFrame.new(place + Vector3.yAxis * bob) * CFrame.Angles(pitch, 0, 0),
				Behaviors.swing(options.swings, time, amount)
			)
		end
	end)
end

return Behaviors
