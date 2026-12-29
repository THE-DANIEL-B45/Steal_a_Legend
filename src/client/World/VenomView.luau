--!strict
-- Desenha o veneno de Jörmungandr: círculos de aviso, gotas voando da boca dele e uma poça de ácido que borbulha.
-- Cada poça são discos em camadas: os escuros, embaixo, formam uma borda só em volta da linha inteira.
-- Os acertos são do servidor.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local GuardianConfig = require(ReplicatedStorage.Shared.Config.GuardianConfig)
local EffectParts = require(script.Parent.EffectParts)

local config = GuardianConfig.venom
local rgb = Color3.fromRGB
local EDGE, ACID, GLOW, FOAM = rgb(28, 84, 22), rgb(66, 180, 28), rgb(110, 235, 40), rgb(215, 255, 150)
-- Do chão para cima. `width` em relação à poça; `shift`: quanto o disco sai do centro.
local LAYERS = {
	{ color = EDGE, width = 1, top = 0.16, shift = 0, neon = false },
	{ color = ACID, width = 0.84, top = 0.26, shift = 0, neon = false },
	{ color = GLOW, width = 0.44, top = 0.33, shift = 0.12, neon = true },
	{ color = FOAM, width = 0.13, top = 0.38, shift = 0.27, neon = true },
}
local MOUTH_HEIGHT = 11
local ARC_HEIGHT = 12
local SPLASH_SECONDS = 0.18 -- a poça se abre ao cair
local FADE_SECONDS = 0.35 -- e se fecha no fim
local BUBBLE_SECONDS = { 0.7, 1.3 }
local BUBBLE_SIZE = { 0.5, 1.25 }
local STEAM_EVERY = 2 -- uma a cada tantas poças solta vapor
local FLAT = CFrame.Angles(0, 0, math.pi / 2)

type Bubble = { part: Part, spot: Vector3, offset: Vector3, size: number, bornAt: number, seconds: number }
type Disc = { part: Part, spot: Vector3, layer: number, shift: Vector3 }

local VenomView = {}
local random = Random.new()

local function around(radius: number): Vector3
	local angle, distance = random:NextNumber(0, 2 * math.pi), radius * math.sqrt(random:NextNumber())
	return Vector3.new(math.cos(angle), 0, math.sin(angle)) * distance
end

local function addSteam(spot: Vector3, parent: Instance)
	local source = EffectParts.new(GLOW, Enum.Material.SmoothPlastic, parent)
	source.Transparency = 1
	source.Size = Vector3.new(config.width * 0.7, 0.1, config.width * 0.7)
	source.Position = spot + Vector3.yAxis * 0.4
	local steam = Instance.new("ParticleEmitter")
	steam.Texture = "rbxasset://textures/particles/smoke_main.dds"
	steam.Color = ColorSequence.new(rgb(190, 255, 90), rgb(60, 150, 40))
	steam.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.25, 0.72),
		NumberSequenceKeypoint.new(1, 1),
	})
	steam.Size = NumberSequence.new(1.6, 3.6)
	steam.Lifetime = NumberRange.new(0.8, 1.4)
	steam.Speed = NumberRange.new(1.5, 3)
	steam.Rotation = NumberRange.new(0, 360)
	steam.LightInfluence = 0
	steam.Rate = 4
	steam.Parent = source
	local drops = Instance.new("ParticleEmitter")
	drops.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	drops.Color = ColorSequence.new(FOAM, GLOW)
	drops.Size = NumberSequence.new(0.5, 0)
	drops.Lifetime = NumberRange.new(0.4, 0.8)
	drops.Speed = NumberRange.new(5, 11)
	drops.SpreadAngle = Vector2.new(28, 28)
	drops.Acceleration = Vector3.new(0, -26, 0)
	drops.LightInfluence = 0
	drops.Rate = 3
	drops.Parent = source
	drops:Emit(8)
end

local function newBubble(bubble: Bubble, now: number)
	bubble.offset = around(config.width * 0.34)
	bubble.size = random:NextNumber(BUBBLE_SIZE[1], BUBBLE_SIZE[2])
	bubble.seconds = random:NextNumber(BUBBLE_SECONDS[1], BUBBLE_SECONDS[2])
	bubble.bornAt = now
end

-- `open` de 0 a 1: a poça inteira. As bolhas incham e estouram.
local function draw(discs: { Disc }, bubbles: { Bubble }, open: number, now: number, moveDiscs: boolean)
	if moveDiscs then
		for _, disc in discs do
			local layer = LAYERS[disc.layer]
			local width = math.max(config.width * layer.width * open, 0.05)
			disc.part.Size = Vector3.new(layer.top, width, width)
			disc.part.CFrame = CFrame.new(disc.spot + disc.shift * open + Vector3.yAxis * layer.top / 2) * FLAT
		end
	end
	for _, bubble in bubbles do
		if now >= bubble.bornAt + bubble.seconds then
			newBubble(bubble, now)
		end
		local grown = math.clamp((now - bubble.bornAt) / bubble.seconds, 0, 1)
		local size = math.max(bubble.size * grown ^ 0.6 * open, 0.05)
		bubble.part.Size = Vector3.one * size
		bubble.part.Position = bubble.spot + bubble.offset + Vector3.yAxis * (0.2 + size * 0.25)
	end
end

function VenomView.show(targetId: number, from: Vector3, landsAt: number, spots: { Vector3 })
	local folder = EffectParts.chaseFolder("Venom", targetId)
	local mouth = from * Vector3.new(1, 0, 1) + Vector3.yAxis * MOUTH_HEIGHT
	local marks: { Part }, drops: { Part } = {}, {}
	for index, spot in spots do
		marks[index] = EffectParts.warning(spot, config.width, folder)
		local drop = EffectParts.new(GLOW, Enum.Material.Neon, folder)
		drop.Shape = Enum.PartType.Ball
		drop.CastShadow = false
		drops[index] = drop
	end

	while folder.Parent and Workspace:GetServerTimeNow() < landsAt do
		local progress = math.clamp(1 - (landsAt - Workspace:GetServerTimeNow()) / config.warningSeconds, 0, 1)
		for index, drop in drops do
			local arc = Vector3.yAxis * ARC_HEIGHT * 4 * progress * (1 - progress)
			drop.Size = Vector3.one * (1.4 + 1.2 * progress)
			drop.Position = mouth:Lerp(spots[index], progress) + arc
		end
		RunService.PreRender:Wait()
	end
	if not folder.Parent then
		return
	end
	local discs: { Disc }, bubbles: { Bubble } = {}, {}
	for index, spot in spots do
		drops[index]:Destroy()
		marks[index]:Destroy()
		for layer, look in LAYERS do
			local part = EffectParts.new(look.color, if look.neon then Enum.Material.Neon else Enum.Material.SmoothPlastic, folder)
			part.Shape = Enum.PartType.Cylinder
			part.CastShadow = false
			local shift = if look.shift > 0 then around(1).Unit * config.width * look.shift else Vector3.zero
			table.insert(discs, { part = part, spot = spot, layer = layer, shift = shift })
		end
		local part = EffectParts.new(if index % 2 == 0 then GLOW else ACID, Enum.Material.SmoothPlastic, folder)
		part.Shape = Enum.PartType.Ball
		part.CastShadow = false
		part.Transparency = 0.15
		table.insert(bubbles, { part = part, spot = spot, offset = Vector3.zero, size = 1, bornAt = 0, seconds = random:NextNumber(0, 1) })
		if index % STEAM_EVERY == 0 then
			addSteam(spot, folder)
		end
	end

	local endsAt = landsAt + config.staySeconds
	local settled = false
	while folder.Parent and Workspace:GetServerTimeNow() < endsAt do
		local now = Workspace:GetServerTimeNow()
		local open = math.clamp(math.min((now - landsAt) / SPLASH_SECONDS, (endsAt - now) / FADE_SECONDS), 0, 1)
		draw(discs, bubbles, open, now, open < 1 or not settled)
		settled = open >= 1
		RunService.PreRender:Wait()
	end
	folder:Destroy()
end

return VenomView
