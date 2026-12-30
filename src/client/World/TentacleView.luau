--!strict
-- Desenha os tentáculos do Kraken: círculo de aviso, subida, balanço, a volta que prende o jogador e a descida.
-- O modelo e as animações ("idle" e "grab") são da artista. O servidor decide quem é preso.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CreatureRig = require(Shared:WaitForChild("CreatureRig"))
local GuardianConfig = require(Shared:WaitForChild("Config"):WaitForChild("GuardianConfig"))
local EffectParts = require(script.Parent.EffectParts)

local config = GuardianConfig.tentacles
local MODEL = "tentaculo"
local MOVE_SECONDS = 0.25 -- para subir e para descer
local TURN_SECONDS = 0.18 -- ao pegar: vira a volta para o jogador, saindo da pose em que estava
-- Segundos da animação "grab": começa a envolver, fecha, começa a soltar.
local REACH, CLOSED, RELEASE = 0.65, 1.45, 2.75
local CLOSE_SECONDS = 0.32 -- mais rápido que no arquivo da artista: o jogador já está preso quando começa
local RELEASE_RATE = 2.2 -- vezes a velocidade da artista
local ESCAPE_DISTANCE = 7 -- studs: um golpe tirou o jogador dali, e ele solta antes da hora

type Grab = { at: number, releasesAt: number, player: Player, center: Vector3, facing: CFrame, from: CreatureRig.Pose? }
type Tentacle = {
	model: Model?, -- nil se o modelo não carregou: só o círculo aparece
	facing: CFrame,
	phase: number,
	pose: CreatureRig.Pose?,
	mark: Part,
	leavesAt: number,
	grab: Grab?,
}

local TentacleView = {}

-- Pelo horário em que sobem, que identifica cada ataque.
local active: { [number]: { Tentacle } } = {}

local function getGrabTime(grab: Grab, now: number, seconds: number): number
	if now >= grab.releasesAt then
		return math.min(RELEASE + (now - grab.releasesAt) * RELEASE_RATE, seconds)
	end
	local since = now - grab.at
	if since < CLOSE_SECONDS then
		return REACH + (CLOSED - REACH) * since / CLOSE_SECONDS
	end
	local progress = (since - CLOSE_SECONDS) / math.max(0.01, grab.releasesAt - grab.at - CLOSE_SECONDS)
	return CLOSED + (RELEASE - CLOSED) * progress
end

local function releaseEarly(tentacle: Tentacle, grab: Grab, now: number)
	local character = grab.player.Character
	local root = character and character.PrimaryPart
	local gone = not root or (root.Position - grab.center).Magnitude > ESCAPE_DISTANCE
	if gone and now > grab.at + 2 * CLOSE_SECONDS and now < grab.releasesAt then
		grab.releasesAt = now
		tentacle.leavesAt = math.min(tentacle.leavesAt, now + (4 - RELEASE) / RELEASE_RATE)
	end
end

local function update(tentacle: Tentacle, rig: CreatureRig.Rig, spot: Vector3, now: number, risesAt: number)
	local model = tentacle.model
	if not model then
		return
	end
	local shown = math.clamp(math.min(now - risesAt, tentacle.leavesAt - now) / MOVE_SECONDS, 0, 1)
	local facing = tentacle.facing
	local pose
	local grab = tentacle.grab
	if grab then
		releaseEarly(tentacle, grab, now)
		pose = CreatureRig.pose(rig, "grab", getGrabTime(grab, now, rig.animations.grab.seconds))
		local turned = math.clamp((now - grab.at) / TURN_SECONDS, 0, 1)
		if grab.from and turned < 1 then
			pose = CreatureRig.blend(grab.from, pose, turned)
		end
		facing = facing:Lerp(grab.facing, turned)
	else
		pose = CreatureRig.pose(rig, "idle", now - risesAt + tentacle.phase)
	end
	tentacle.pose = pose
	model:PivotTo(CFrame.new(spot - Vector3.yAxis * config.height * (1 - shown)) * facing)
	CreatureRig.apply(rig, model, pose)
end

function TentacleView.show(risesAt: number, spots: { Vector3 })
	local rig = CreatureRig.get(MODEL) :: CreatureRig.Rig
	local models = ReplicatedStorage:FindFirstChild("GuardianModels")
	local template = models and models:FindFirstChild(MODEL)
	local folder = Instance.new("Folder")
	folder.Name = "Tentacles"
	folder.Parent = Workspace

	local tentacles: { Tentacle } = {}
	for index, spot in spots do
		local model = if template then template:Clone() :: Model else nil
		if model then
			model:PivotTo(CFrame.new(spot - Vector3.yAxis * 2 * config.height))
			model.Parent = folder
		end
		tentacles[index] = {
			model = model,
			facing = CFrame.Angles(0, spot.X + spot.Z, 0), -- cada um vira para um lado, igual em todas as telas
			phase = index * 1.3,
			pose = nil,
			-- O círculo tem o tamanho em que ele prende.
			mark = EffectParts.warning(spot, config.width + 2 * config.grabMargin, folder),
			leavesAt = risesAt + config.staySeconds,
			grab = nil,
		}
	end
	active[risesAt] = tentacles

	local remaining = true
	while remaining do
		local now = Workspace:GetServerTimeNow()
		remaining = false
		for index, tentacle in tentacles do
			remaining = remaining or now < tentacle.leavesAt
			tentacle.mark.Transparency = if now < risesAt then 0.4 else 1
			update(tentacle, rig, spots[index], now, risesAt)
		end
		RunService.PreRender:Wait()
	end
	active[risesAt] = nil
	folder:Destroy()
end

-- O tentáculo se fecha em volta do jogador, segura e solta. `direction` aponta do tentáculo para ele.
function TentacleView.grab(risesAt: number, index: number, player: Player, direction: Vector3)
	local tentacle = active[risesAt] and active[risesAt][index]
	if not tentacle then
		return
	end
	local now = Workspace:GetServerTimeNow()
	local releasesAt = now + config.holdSeconds
	local spot = if tentacle.model then tentacle.model:GetPivot().Position else Vector3.zero
	tentacle.grab = {
		at = now,
		releasesAt = releasesAt,
		player = player,
		center = spot + direction * config.holdOffset + Vector3.yAxis * config.holdHeight,
		-- No modelo, a volta fica à esquerda: -X.
		facing = CFrame.fromMatrix(Vector3.zero, -direction, Vector3.yAxis),
		from = tentacle.pose,
	}
	tentacle.leavesAt = releasesAt + (4 - RELEASE) / RELEASE_RATE
end

return TentacleView
