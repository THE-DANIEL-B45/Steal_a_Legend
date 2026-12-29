--!strict
-- Desenha o exército do Oni: o círculo de yokais que fecha e os que brotam do chão.
-- Os acertos são do servidor; as contas do círculo vêm de ParadeMath.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local GuardianConfig = require(Shared.Config.GuardianConfig)
local ParadeMath = require(Shared:WaitForChild("ParadeMath"))
local EffectParts = require(script.Parent.EffectParts)
local Yokai = require(script.Parent:WaitForChild("Yokai"))

local ringConfig = GuardianConfig.parade.ring
local ambushConfig = GuardianConfig.parade.ambush

local FIRE = Color3.fromRGB(150, 60, 255)
local LOCKED_FIRE = Color3.fromRGB(255, 45, 70)
local EXIT = Color3.fromRGB(70, 255, 170) -- faixa no chão da abertura
local EXIT_DEPTH = 5
local HEIGHT = 4.5 -- do chão ao meio do corpo
local BOB = 0.6
local FLY_SECONDS = 0.55 -- do Oni até o lugar de cada um no círculo
local LEAVE_SECONDS = 0.4
local FORMING_OPACITY = 0.6 -- enquanto ainda não acertam
local FIRE_HEIGHT = 1.6
local TURN_RATE = 9 -- a abertura desliza até o outro lado, em vez de saltar
local CENTER_RATE = 12 -- suaviza a troca para o centro que o servidor mandou
local LIGHT_EVERY = 5 -- um a cada tantos yokais ilumina o chão
local RISE_SECONDS = 0.12
local DEPTH = 6 -- de onde brotam, abaixo do chão
local FLAT = Vector3.new(1, 0, 1)

type RingView = { ring: ParadeMath.Ring, center: Vector3?, overAt: number? }

local ParadeView = {}

-- O círculo de cada perseguido, pelo UserId.
local rings: { [number]: RingView } = {}

local function getPosition(userId: number): Vector3?
	local owner = Players:GetPlayerByUserId(userId)
	local character = owner and owner.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root.Position * FLAT else nil
end

local function direction(angle: number): Vector3
	return Vector3.new(math.sin(angle), 0, math.cos(angle))
end

function ParadeView.showRing(targetId: number, firstRing: ParadeMath.Ring, guardianPosition: Vector3)
	local view: RingView = { ring = firstRing, center = nil, overAt = nil }
	rings[targetId] = view
	local folder = EffectParts.chaseFolder("SpiritRing", targetId)
	local yokais: { Yokai.Yokai } = {}
	local fires: { Part } = {}
	for index = 1, ringConfig.count do
		yokais[index] = Yokai.create(index, 1.25, folder)
		local fire = EffectParts.new(FIRE, Enum.Material.Neon, folder)
		fire.CastShadow = false
		fires[index] = fire
		if index % LIGHT_EVERY == 0 then
			local light = Instance.new("PointLight")
			light.Color = FIRE
			light.Range = 14
			light.Brightness = 1.5
			light.Parent = yokais[index].parts[1]
		end
	end

	local exit = EffectParts.new(EXIT, Enum.Material.Neon, folder)
	exit.CastShadow = false

	local startsAt = firstRing.locksAt - ringConfig.warningSeconds
	local turning = 0 -- quanto a abertura ainda está longe do lugar dela, depois de trocar de lado
	local lastRing = firstRing
	local from = guardianPosition * FLAT
	local lockCenter = getPosition(targetId) or from
	local span = 2 * (math.pi - ParadeMath.halfGap) -- a parte fechada
	while folder.Parent do
		local dt = RunService.PreRender:Wait()
		local now = Workspace:GetServerTimeNow()
		local ring = view.ring
		if ring ~= lastRing then
			turning += ParadeMath.gapAt(lastRing, now) - ParadeMath.gapAt(ring, now)
			lastRing = ring
		end
		turning *= math.exp(-TURN_RATE * dt)
		local overAt = view.overAt or ParadeMath.closesAt(ring) + LEAVE_SECONDS
		local leaving = math.clamp((now - overAt) / LEAVE_SECONDS, 0, 1)
		if leaving >= 1 then
			break
		end
		local locked = now >= ring.locksAt
		if view.center then
			lockCenter = lockCenter:Lerp(view.center, math.min(1, CENTER_RATE * dt))
		elseif not locked then
			lockCenter = getPosition(targetId) or lockCenter
		end
		local center = lockCenter + Vector3.zAxis * ParadeMath.driftAt(ring, now)

		local radius = ParadeMath.radiusAt(ring, now)
		local gap = ParadeMath.gapAt(ring, now) + turning
		local arrived = math.clamp((now - startsAt) / FLY_SECONDS, 0, 1)
		arrived = 1 - (1 - arrived) ^ 3
		local step = span / ringConfig.count
		local poses = table.create(#yokais)
		for index, yokai in yokais do
			local angle = gap + ParadeMath.halfGap + (index - 0.5) * step
			local outward = direction(angle)
			local ground = center + outward * radius
			local place = from:Lerp(ground, arrived)
			local height = HEIGHT + math.sin(now * 5 + index * 1.7) * BOB + (1 - arrived) * 10 + leaving * 12
			local position = place + Vector3.yAxis * height
			poses[index] = CFrame.lookAt(position, position - outward)
				* CFrame.Angles(0, 0, math.sin(now * 4 + index) * 0.15)
			Yokai.setOpacity(yokai, (if locked then 1 else FORMING_OPACITY) * (1 - leaving))

			local fire = fires[index]
			fire.Color = if locked then LOCKED_FIRE else FIRE
			fire.Transparency = if leaving > 0 or arrived < 0.9 then 1 elseif locked then 0.25 else 0.6
			fire.Size = Vector3.new(2 * radius * math.tan(step / 2), FIRE_HEIGHT, 0.8)
			fire.CFrame = CFrame.lookAt(ground, center) + Vector3.yAxis * FIRE_HEIGHT / 2
		end
		Yokai.move(yokais, poses)

		local exitGround = center + direction(gap) * radius
		exit.Transparency = if leaving > 0 or arrived < 0.9 then 1 else 0.35
		exit.Size = Vector3.new(2 * radius * math.sin(ParadeMath.halfGap) * 0.8, 0.2, EXIT_DEPTH)
		exit.CFrame = CFrame.lookAt(exitGround, center) + Vector3.yAxis * 0.3
	end
	folder:Destroy()
	if rings[targetId] == view then
		rings[targetId] = nil
	end
end

function ParadeView.turnRing(targetId: number, ring: ParadeMath.Ring)
	local view = rings[targetId]
	if view then
		view.ring = ring
	end
end

-- O centro que vale para os acertos.
function ParadeView.lockRing(targetId: number, center: Vector3)
	local view = rings[targetId]
	if view then
		view.center = center
	end
end

function ParadeView.endRing(targetId: number)
	local view = rings[targetId]
	if view then
		view.overAt = Workspace:GetServerTimeNow()
	end
end

function ParadeView.showRising(targetId: number, risesAt: number, spots: { Vector3 })
	local folder = EffectParts.chaseFolder("SpiritsRising", targetId)
	local yokais: { Yokai.Yokai } = {}
	local marks: { Part } = {}
	local kind = math.random(1, 3)
	for index, spot in spots do
		yokais[index] = Yokai.create(kind + index, ambushConfig.width / 5, folder)
		marks[index] = EffectParts.warning(spot, ambushConfig.width, folder)
	end
	local leavesAt = risesAt + ambushConfig.grabSeconds
	while folder.Parent do
		RunService.PreRender:Wait()
		local now = Workspace:GetServerTimeNow()
		if now >= leavesAt + LEAVE_SECONDS then
			break
		end
		local shown = math.clamp((now - risesAt) / RISE_SECONDS, 0, 1)
		local leaving = math.clamp((now - leavesAt) / LEAVE_SECONDS, 0, 1)
		local target = getPosition(targetId)
		local poses = table.create(#yokais)
		for index, spot in spots do
			-- Brota de braços abertos para o jogador, gira e volta para o chão.
			local position = spot + Vector3.yAxis * (HEIGHT - (HEIGHT + DEPTH) * (1 - shown + leaving))
			local facing = if target and (target - spot).Magnitude > 1 then (target - spot).Unit else Vector3.zAxis
			poses[index] = CFrame.lookAt(position, position + facing) * CFrame.Angles(-0.35 * shown, leaving * math.pi, 0)
			Yokai.setOpacity(yokais[index], if now < risesAt then 0 else 1)
			marks[index].Transparency = if now < risesAt then 0.4 else 1
		end
		Yokai.move(yokais, poses)
	end
	folder:Destroy()
end

return ParadeView
