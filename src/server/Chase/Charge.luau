--!strict
-- Investida em linha reta: aviso no chão, corrida sem curvas e uma pausa no fim.
-- A direção é travada no começo do aviso, para dar tempo de desviar para o lado.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local GuardianConfig = require(ReplicatedStorage.Shared.Config.GuardianConfig)

local config = GuardianConfig.charge
local HIT_DISTANCE = GuardianConfig.hitDistances[config.regionId]

export type Charge = {
	phase: "warning" | "running" | "resting",
	endsAt: number, -- os.clock()
	direction: Vector3,
	strip: Part, -- faixa invisível: só quem está nela é atingido. Quem desenha as setas é client/World/ChargeView
}

local Charge = {}

function Charge.reach(walkSpeed: number): number
	return walkSpeed * config.speedScale * config.durationSeconds
end

function Charge.start(position: Vector3, direction: Vector3, walkSpeed: number, parent: Instance): Charge
	local length = Charge.reach(walkSpeed) + HIT_DISTANCE
	local strip = Instance.new("Part")
	strip.Name = "ChargeWarning"
	strip.Anchored = true
	strip.CanCollide = false
	strip.CanTouch = false
	strip.CanQuery = false
	strip.Transparency = 1
	strip.CastShadow = false
	strip.Size = Vector3.new(config.hitWidth, 0.2, length)
	strip.CFrame = CFrame.lookAt(position, position + direction) * CFrame.new(0, 0.3, -length / 2)
	strip:SetAttribute("RunsAt", Workspace:GetServerTimeNow() + config.warningSeconds)
	CollectionService:AddTag(strip, "ChargeWarning")
	strip.Parent = parent
	return { phase = "warning", endsAt = os.clock() + config.warningSeconds, direction = direction, strip = strip }
end

-- Passa para a fase seguinte quando a atual acaba. Devolve true quando a investida terminou.
function Charge.advance(charge: Charge): boolean
	local now = os.clock()
	if now < charge.endsAt then
		return false
	end
	if charge.phase == "warning" then
		charge.phase = "running"
		charge.endsAt = now + config.durationSeconds
	elseif charge.phase == "running" then
		charge.phase = "resting"
		charge.endsAt = now + config.restSeconds
		charge.strip:Destroy()
	else
		return true
	end
	return false
end

-- `offset` vai do guardião ao jogador, na horizontal.
function Charge.hits(charge: Charge, offset: Vector3, step: number): boolean
	local along = offset:Dot(charge.direction)
	local aside = (offset - charge.direction * along).Magnitude
	return along >= 0 and along <= step + HIT_DISTANCE and aside <= config.hitWidth / 2
end

function Charge.stop(charge: Charge)
	charge.strip:Destroy()
end

return Charge
