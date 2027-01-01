--!strict
-- Cena de abertura da Fúria dos Deuses e do Eclipse. O servidor leva para a base quem não está na esteira e fecha o paredão; aqui a câmera
-- mostra o céu sobre o corredor, o paredão cai e a câmera volta para trás do jogador. Tudo segue o relógio do servidor,
-- então todos veem a mesma cena ao mesmo tempo. O que acontece em cada uma: EclipseScene e FuryScene.
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local EntranceConfig = require(Config:WaitForChild("EntranceConfig"))
local EventSceneConfig = require(Config:WaitForChild("EventSceneConfig"))
local Types = require(Shared:WaitForChild("Types"))

local Life = require(script.Parent.Parent:WaitForChild("Life"):WaitForChild("Life"))
local Ambience = require(script.Parent:WaitForChild("Ambience"))
local Cinema = require(script.Parent:WaitForChild("Cinema"))
local EclipseMoon = require(script.Parent:WaitForChild("EclipseMoon"))
local EclipseScene = require(script.Parent:WaitForChild("EclipseScene"))
local Entrance = require(script.Parent:WaitForChild("Entrance"))
local FuryScene = require(script.Parent:WaitForChild("FuryScene"))
local HatchShow = require(script.Parent:WaitForChild("HatchShow"))
local Sky = require(script.Parent:WaitForChild("Sky"))
local TreadmillRun = require(script.Parent:WaitForChild("TreadmillRun"))

local AFTER_CONTROLS = Enum.RenderPriority.Character.Value + 1
local AFTER_CAMERA = Enum.RenderPriority.Camera.Value + 1
local NORMAL_FIELD_OF_VIEW = 70
local TO_CORRIDOR = -Vector3.zAxis
local CAMERA = EntranceConfig.camera -- a mesma chegada atrás do jogador da cena de entrada

local ACTS: { [string]: (folder: Instance) -> Cinema.Act } = {
	eclipse = EclipseScene.create,
	fury = FuryScene.create,
}

local EventScene = {}

local player = Players.LocalPlayer
local playing = false
local waiting: { () -> () } = {}

local function getBody(): (Humanoid?, BasePart?)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if humanoid and humanoid.Health > 0 and root and root:IsA("BasePart") then
		return humanoid, root
	end
	return nil, nil
end

-- Atrás do jogador, olhando para o corredor. `extra`: mais longe que o normal, em studs.
local function behindPlayer(extra: number): CFrame?
	local _, root = getBody()
	if not root then
		return nil
	end
	local pitch = math.rad(CAMERA.playPitch)
	local focus = root.Position + Vector3.yAxis * CAMERA.playFocus
	local distance = CAMERA.playDistance + extra
	local eye = focus - TO_CORRIDOR * math.cos(pitch) * distance + Vector3.yAxis * math.sin(pitch) * distance
	return CFrame.lookAt(eye, focus)
end

local function play(status: Types.EventStatus, own: Cinema.Screen, folder: Folder)
	local sceneAt = status.sceneAt :: number
	local length = status.startsAt - sceneAt
	local wallEnd = length + EventSceneConfig.wallSeconds
	local finish = wallEnd + EventSceneConfig.returnSeconds
	local act = ACTS[status.id](folder)
	local view, fieldOfView, shake = CFrame.new(EventSceneConfig.eye), NORMAL_FIELD_OF_VIEW, 0

	RunService:BindToRenderStep("EventSceneHold", AFTER_CONTROLS, function()
		local humanoid = getBody()
		if humanoid then
			humanoid:Move(Vector3.zero)
			humanoid.Jump = false
		end
	end)
	RunService:BindToRenderStep("EventScene", AFTER_CAMERA, function()
		local camera = Workspace.CurrentCamera :: Camera
		camera.CameraType = Enum.CameraType.Scriptable
		local now, jolt = os.clock() * 22, shake * shake
		camera.CFrame = view
			* CFrame.new(math.noise(now, 1) * jolt * 3, math.noise(now, 7) * jolt * 3, 0)
			* CFrame.Angles(math.noise(now, 13) * jolt * 0.06, math.noise(now, 19) * jolt * 0.06, math.noise(now, 29) * jolt * 0.06)
		-- Em telas estreitas, abre o ângulo para caber a mesma largura.
		local aspect = camera.ViewportSize.X / math.max(camera.ViewportSize.Y, 1)
		local wider = math.max(1, CAMERA.minAspect / aspect)
		camera.FieldOfView = math.deg(2 * math.atan(math.tan(math.rad(fieldOfView / 2)) * wider))
	end)

	-- O servidor acaba de levar o jogador para a base: a troca acontece no escuro.
	Cinema.flash(own, 0, 0.7, Color3.new())
	local returning, faced = false, false
	while true do
		RunService.RenderStepped:Wait()
		local now = Workspace:GetServerTimeNow() - sceneAt
		if now >= finish then
			break
		end
		Cinema.hide(own)
		ProximityPromptService.Enabled = false
		if now >= 1 and not faced then
			faced = true
			local _, root = getBody()
			if root and not TreadmillRun.isRunning() then
				root.CFrame = CFrame.lookAlong(root.Position, TO_CORRIDOR)
			end
		end
		if now < wallEnd then
			view, fieldOfView, shake = act.update(now, length)
			continue
		end
		if not returning then
			returning = true
			folder:Destroy()
			Cinema.flash(own, 0, EventSceneConfig.returnSeconds * 0.8, act.endColor)
			Cinema.openBars(own, EventSceneConfig.returnSeconds)
		end
		local progress = (now - wallEnd) / EventSceneConfig.returnSeconds
		view = behindPlayer(9 * (1 - progress) ^ 3) or view
		fieldOfView, shake = NORMAL_FIELD_OF_VIEW, 0
	end
end

local function run(status: Types.EventStatus)
	local own = Cinema.createScreen("EventScene")
	local folder = Instance.new("Folder")
	folder.Name = "EventScene"
	folder.Parent = Workspace
	HatchShow.setPaused(true)
	Life.setSkyVisible(false)
	Cinema.hideChat()
	if status.id == "eclipse" then
		Ambience.setEvent(status.id) -- a da Fúria só entra quando Zeus rosna
	end
	local ok, message = pcall(play, status, own, folder)
	if not ok then
		warn(`[EventScene] {message}`)
	end

	-- Aconteça o que acontecer, o jogo volta ao normal.
	RunService:UnbindFromRenderStep("EventScene")
	RunService:UnbindFromRenderStep("EventSceneHold")
	folder:Destroy()
	Ambience.setQuiet(false)
	local camera = Workspace.CurrentCamera :: Camera
	camera.FieldOfView = NORMAL_FIELD_OF_VIEW
	camera.CameraType = Enum.CameraType.Custom
	ProximityPromptService.Enabled = true
	Cinema.show(own)
	HatchShow.setPaused(false)
	Life.setSkyVisible(not EclipseMoon.isShown()) -- a lua do Eclipse continua no céu
	playing = false
	for _, callback in waiting do
		task.spawn(callback)
	end
	table.clear(waiting)
	Sky.setScene(nil, 0) -- a mesma luz segue no evento (Sky.setEvent)
end

-- `status` com `sceneAt`: a cena começou. Quem acabou de entrar no jogo não a vê, só o paredão fechado.
function EventScene.set(status: Types.EventStatus)
	if
		status.sceneAt
		and not playing
		and ACTS[status.id]
		and not Entrance.isPlaying()
		and Workspace:GetServerTimeNow() - status.sceneAt < EventSceneConfig.maxLateSeconds
	then
		playing = true
		task.spawn(run, status)
	end
end

function EventScene.isPlaying(): boolean
	return playing
end

-- Chama `callback` quando a cena acaba, ou agora se nenhuma está acontecendo.
function EventScene.whenDone(callback: () -> ())
	if playing then
		table.insert(waiting, callback)
	else
		callback()
	end
end

return EventScene
