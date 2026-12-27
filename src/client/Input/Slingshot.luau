--!strict
-- Estilingue: segurar o botão atira sem parar. No mouse, mira no cursor; no toque e no controle,
-- mira sozinho na serpente mais próxima ou na Medusa.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local BossConfig = require(Shared.Config.BossConfig)
local Types = require(Shared.Types)

local EffectParts = require(script.Parent.Parent:WaitForChild("World"):WaitForChild("EffectParts"))
local Kit = require(script.Parent.Parent.UI.Kit)
local request = require(script.Parent.Parent.UI.request)

local SHOT_SPEED = 260
local ENERGY = Color3.fromRGB(70, 215, 255)
local GOLD = Color3.fromRGB(255, 200, 70)
local SHOT_SOUND = "rbxasset://sounds/electronicpingshort.wav"
local SNAKE_AIM_DISTANCE = 45

local Slingshot = {}

local action: InputAction
local context: InputContext
local button: TextButton
local fighting = false

local function getArena(): Instance?
	return Workspace:FindFirstChild("BossArena")
end

local function getRoot(): BasePart?
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

local function isHolding(): boolean
	local character = Players.LocalPlayer.Character
	local tool = character and character:FindFirstChildOfClass("Tool")
	return tool ~= nil and tool:GetAttribute("IsSlingshot") == true
end

local function aimWithMouse(arena: Instance): Vector3
	local camera = Workspace.CurrentCamera
	local mouse = UserInputService:GetMouseLocation()
	local ray = camera:ViewportPointToRay(mouse.X, mouse.Y)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { arena }
	local hit = Workspace:Raycast(ray.Origin, ray.Direction * BossConfig.shotRange, params)
	return if hit then hit.Position else ray.Origin + ray.Direction * BossConfig.shotRange
end

local function aimAlone(arena: Instance, from: Vector3): Vector3?
	local best: Vector3? = nil
	local bestDistance = SNAKE_AIM_DISTANCE
	local snakes = arena:FindFirstChild("Snakes")
	for _, snake in if snakes then snakes:GetChildren() else {} do
		if snake:IsA("BasePart") and (snake.Position - from).Magnitude < bestDistance then
			best, bestDistance = snake.Position, (snake.Position - from).Magnitude
		end
	end
	local floor = arena:FindFirstChild("Floor")
	if not best and floor and floor:IsA("BasePart") then
		best = floor.Position + Vector3.yAxis * BossConfig.bossHeight / 2
	end
	return best
end

-- Só visual: quem decide o acerto é o servidor.
function Slingshot.showShot(from: Vector3, to: Vector3)
	local orb = EffectParts.new(ENERGY, Enum.Material.Neon, Workspace)
	orb.Name = "Shot"
	orb.Shape = Enum.PartType.Ball
	orb.CastShadow = false
	orb.Size = Vector3.one * 0.8
	orb.Position = from
	local top, bottom = Instance.new("Attachment"), Instance.new("Attachment")
	top.Position, bottom.Position = Vector3.yAxis * 0.4, Vector3.yAxis * -0.4
	top.Parent, bottom.Parent = orb, orb
	local trail = Instance.new("Trail")
	trail.Attachment0, trail.Attachment1 = top, bottom
	trail.Color = ColorSequence.new(ENERGY, GOLD)
	trail.LightEmission = 1
	trail.Transparency = NumberSequence.new(0.2, 1)
	trail.WidthScale = NumberSequence.new(1, 0)
	trail.Lifetime = 0.18
	trail.FaceCamera = true
	trail.Parent = orb
	EffectParts.sound(from, SHOT_SOUND, 0.25, 1.3)
	local duration = math.max((to - from).Magnitude / SHOT_SPEED, 0.05)
	local elapsed = 0
	local connection: RBXScriptConnection
	connection = RunService.Heartbeat:Connect(function(dt: number)
		elapsed += dt
		orb.Position = from:Lerp(to, math.min(elapsed / duration, 1))
		if elapsed >= duration then
			connection:Disconnect()
			orb:Destroy()
			EffectParts.burst(to, GOLD, 10, 4)
		end
	end)
end

-- No desenho, sai da esfera do estilingue.
local function getMuzzle(root: BasePart): Vector3
	local character = root.Parent
	local tool = character and character:FindFirstChildOfClass("Tool")
	local orb = tool and tool:FindFirstChild("Orb")
	return if orb and orb:IsA("BasePart") then orb.Position else root.Position + Vector3.yAxis * 1.5
end

local function shoot()
	local arena, root = getArena(), getRoot()
	if not arena or not root then
		return
	end
	local target = if UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
		then aimWithMouse(arena)
		else aimAlone(arena, root.Position)
	if target then
		Slingshot.showShot(getMuzzle(root), target)
		task.spawn(request, "ShootSlingshot", target)
	end
end

local function refreshButton()
	button.Visible = context.Enabled and UserInputService.PreferredInput == Enum.PreferredInput.Touch
end

function Slingshot.start()
	button = Kit.button(
		Kit.screen("Slingshot", 5),
		"Atirar",
		UDim2.fromOffset(92, 92),
		Kit.colors.danger,
		function() end
	)
	-- À esquerda do botão de pular.
	button.AnchorPoint = Vector2.new(1, 1)
	button.Position = UDim2.new(1, -120, 1, -24)

	context = Instance.new("InputContext")
	context.Name = "SlingshotContext"
	context.Enabled = false
	action = Instance.new("InputAction")
	action.Name = "Shoot"
	action.Type = Enum.InputActionType.Bool
	for _, key in { Enum.KeyCode.MouseLeftButton, Enum.KeyCode.ButtonR2 } do
		local binding = Instance.new("InputBinding")
		binding.KeyCode = key
		binding.Parent = action
	end
	local touch = Instance.new("InputBinding")
	touch.UIButton = button
	touch.Parent = action
	action.Parent = context
	context.Parent = ReplicatedStorage

	local nextShotAt = 0
	RunService.Heartbeat:Connect(function()
		local enabled = fighting and isHolding()
		if context.Enabled ~= enabled then
			context.Enabled = enabled
			refreshButton()
		end
		if enabled and action:GetState() and os.clock() >= nextShotAt then
			nextShotAt = os.clock() + BossConfig.shotSeconds
			shoot()
		end
	end)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(refreshButton)
	refreshButton()
end

function Slingshot.setFight(fight: Types.BossFight?)
	fighting = fight ~= nil and table.find(fight.alive, Players.LocalPlayer.UserId) ~= nil
end

return Slingshot
