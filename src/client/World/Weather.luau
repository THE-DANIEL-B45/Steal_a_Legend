--!strict
-- Neve, areia ao vento e pétalas (WeatherConfig). Só liga a região que está perto da câmera.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")
local WeatherConfig = require(Config:WaitForChild("WeatherConfig"))
local WorldConfig = require(Config:WaitForChild("WorldConfig"))

local FADE_SECONDS = 1 -- de uma pétala no chão
local HIDDEN = CFrame.new(0, -500, 0)

type Emitter = { emitter: ParticleEmitter, part: Part, layer: WeatherConfig.Layer }
type Petal = {
	part: Part,
	spot: Vector3, -- sem o balanço
	fall: number,
	sway: number,
	phase: number,
	turn: Vector3,
	landedAt: number?,
}
type Place = {
	config: WeatherConfig.Weather,
	center: Vector3,
	emitters: { Emitter },
	petals: { Petal },
	on: boolean,
	gustAt: number,
}

local Weather = {}

local random = Random.new()
local places: { Place } = {}
local amount = 1 -- parte das partículas e das pétalas (Quality)
local folder: Folder

local function between(range: { number }): number
	return random:NextNumber(range[1], range[2])
end

local function newPart(name: string): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Parent = folder
	return part
end

local function getFocus(): Vector3
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root.Position else Workspace.CurrentCamera.CFrame.Position
end

-- Ponto do chão da região mais perto de `position`, a `margin` studs das bordas.
local function clampTo(place: Place, position: Vector3, marginX: number, marginZ: number): Vector3
	local halfX = math.max(WorldConfig.corridorWidth / 2 - marginX, 0)
	local halfZ = math.max(WorldConfig.regionLength / 2 - marginZ, 0)
	return Vector3.new(
		math.clamp(position.X, -halfX, halfX),
		0,
		math.clamp(position.Z, place.center.Z - halfZ, place.center.Z + halfZ)
	)
end

local function dropPetal(place: Place, petal: Petal, config: WeatherConfig.Petals, focus: Vector3, height: number)
	local offset = Vector3.new(random:NextNumber(-1, 1), 0, random:NextNumber(-1, 1)) * config.radius
	petal.spot = clampTo(place, focus + offset, 2, 1) + Vector3.yAxis * height
	petal.fall = between(config.fallSpeed)
	petal.sway = between(config.sway)
	petal.phase = random:NextNumber(0, math.pi * 2)
	petal.turn = Vector3.new(random:NextNumber(1, 2.5), random:NextNumber(-1.5, 1.5), random:NextNumber(1, 2.5))
	petal.landedAt = nil
	petal.part.Transparency = 0
end

local function updatePetals(place: Place, config: WeatherConfig.Petals, now: number, dt: number)
	local focus = getFocus()
	local parts: { BasePart } = {}
	local frames: { CFrame } = {}
	for index, petal in place.petals do
		if index > #place.petals * amount then
			break -- escondidas pelo nível de qualidade
		end
		local flat = (petal.spot - focus) * Vector3.new(1, 0, 1)
		if flat.Magnitude > config.radius * 1.6 then
			-- O jogador se afastou: volta para perto dele, em qualquer altura.
			local near = clampTo(place, focus, 0, 0)
			if (near - focus * Vector3.new(1, 0, 1)).Magnitude <= config.radius then
				dropPetal(place, petal, config, focus, random:NextNumber(0.5, config.height[2]))
			end
		end
		if petal.landedAt then
			local rested = now - petal.landedAt - config.restSeconds
			if rested >= FADE_SECONDS then
				dropPetal(place, petal, config, focus, between(config.height))
			elseif rested > 0 then
				petal.part.Transparency = rested / FADE_SECONDS
			end
			if petal.landedAt then
				continue
			end
		end
		petal.spot += config.drift * dt - Vector3.yAxis * petal.fall * dt
		local swing = now * 1.6 + petal.phase
		local position = petal.spot + Vector3.new(math.sin(swing), 0, math.cos(swing * 0.7)) * petal.sway
		local frame
		if position.Y <= config.size.Y then
			petal.landedAt = now
			frame = CFrame.new(position.X, config.size.Y, position.Z) * CFrame.Angles(0, petal.phase, 0)
		else
			local turn = petal.turn * now
			frame = CFrame.new(position) * CFrame.Angles(turn.X + petal.phase, turn.Y, turn.Z)
		end
		table.insert(parts, petal.part)
		table.insert(frames, frame)
	end
	Workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
end

-- Quantas vezes mais partículas saem agora: sobe e desce ao longo da rajada.
local function getGust(place: Place, now: number): number
	local gust = place.config.gust
	if not gust then
		return 1
	end
	local progress = (now - place.gustAt) / gust.seconds
	if progress >= 1 then
		place.gustAt = now + between(gust.everySeconds)
		return 1
	end
	return if progress > 0 then 1 + (gust.strength - 1) * math.sin(progress * math.pi) else 1
end

local function setOn(place: Place, on: boolean)
	place.on = on
	for _, item in place.emitters do
		item.emitter.Enabled = on
	end
	local config = place.config.petals
	if not config then
		return
	end
	for index, petal in place.petals do
		if on and index <= #place.petals * amount then
			dropPetal(place, petal, config, getFocus(), random:NextNumber(0.5, config.height[2]))
		else
			petal.part.CFrame = HIDDEN
		end
	end
end

local function update(dt: number)
	local now = os.clock()
	local eye = Workspace.CurrentCamera.CFrame.Position
	for _, place in places do
		local near = math.abs(eye.Z - place.center.Z) < WorldConfig.regionLength / 2 + WeatherConfig.visibleFrom
		if near ~= place.on then
			setOn(place, near)
		end
		if not near then
			continue
		end
		local gust = getGust(place, now)
		for _, item in place.emitters do
			local layer = item.layer
			item.emitter.Rate = layer.properties.Rate * gust * amount
			if layer.follows then
				item.part.Position = clampTo(place, getFocus(), layer.size.X / 2, layer.size.Z / 2) + layer.center
			end
		end
		if place.config.petals then
			updatePetals(place, place.config.petals, now, dt)
		end
	end
end

local function build(regionId: number, config: WeatherConfig.Weather): Place
	local place: Place = {
		config = config,
		center = Vector3.new(0, 0, -(regionId - 0.5) * WorldConfig.regionLength),
		emitters = {},
		petals = {},
		on = false,
		gustAt = 0,
	}
	for _, layer in config.layers do
		local part = newPart("WeatherLayer")
		part.Transparency = 1
		part.Size = layer.size
		part.Position = place.center + layer.center
		local emitter: any = Instance.new("ParticleEmitter")
		emitter.Enabled = false
		for name, value in layer.properties do
			emitter[name] = value
		end
		emitter.Parent = part
		table.insert(place.emitters, { emitter = emitter, part = part, layer = layer })
	end
	local petals = config.petals
	for index = 1, if petals then petals.count else 0 do
		local look = petals :: WeatherConfig.Petals
		local part = newPart("Petal")
		part.Size = look.size
		part.Color = look.colors[(index - 1) % #look.colors + 1]
		part.Material = Enum.Material.SmoothPlastic
		part.CFrame = HIDDEN
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = part
		table.insert(place.petals, {
			part = part,
			spot = Vector3.zero,
			fall = 0,
			sway = 0,
			phase = 0,
			turn = Vector3.zero,
		})
	end
	return place
end

-- De 0 a 1.
function Weather.setAmount(share: number)
	amount = share
	for _, place in places do
		if place.on then
			setOn(place, true)
		end
	end
end

function Weather.start()
	folder = Instance.new("Folder")
	folder.Name = "Weather"
	folder.Parent = Workspace
	for regionId, config in WeatherConfig.regions do
		table.insert(places, build(regionId, config))
	end
	RunService.Heartbeat:Connect(update)
end

return Weather
