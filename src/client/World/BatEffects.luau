--!strict
-- Golpe do bastão, visto por todos: rastro, arco de luz e, quando acerta, uma explosão.
-- O servidor avisa pelos atributos SwungAt e HitAt da Tool.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local EffectParts = require(script.Parent:WaitForChild("EffectParts"))

local WHITE = ColorSequence.new(Color3.new(1, 1, 1))
local TRAIL_SECONDS = 0.45
-- Arco na frente de quem bate
local ARC_PIECES = 13
local ARC_RADIUS = 5
local ARC_HALF = math.rad(75)
local ARC_SECONDS = 0.32
local ARC_SPREAD = 0.4 -- parte do tempo entre a primeira peça e a última
local SWING_SOUND = "rbxasset://sounds/swordslash.wav"
local HIT_SOUND = "rbxasset://sounds/swordlunge.wav"

local BatEffects = {}

local function getTrail(tool: Tool): Trail?
	local trail = tool:FindFirstChild("SwingTrail", true)
	return if trail and trail:IsA("Trail") then trail else nil
end

-- Do começo e do fim do golpe: mudam com o bastão.
local function getColors(tool: Tool): (Color3, Color3)
	local trail = getTrail(tool)
	local keypoints = (if trail then trail.Color else WHITE).Keypoints
	return keypoints[1].Value, keypoints[#keypoints].Value
end

local function drawArc(root: BasePart, first: Color3, last: Color3)
	local center = root.CFrame * CFrame.new(0, 0.3, 0)
	local pieces = {}
	for index = 1, ARC_PIECES do
		local progress = (index - 1) / (ARC_PIECES - 1)
		local thickness = math.sin(progress * math.pi) -- afina nas pontas
		local part = EffectParts.new(first:Lerp(last, progress), Enum.Material.Neon, Workspace)
		part.Name = "BatArc"
		part.CastShadow = false
		part.Transparency = 1
		local width = 2 * ARC_RADIUS * math.sin(ARC_HALF / (ARC_PIECES - 1)) * 1.1
		part.Size = Vector3.new(width, 0.08 + thickness * 0.5, 0.15 + thickness * 1.1)
		-- Da direita para a esquerda, descendo um pouco.
		local angle = ARC_HALF * (progress * 2 - 1)
		part.CFrame = center
			* CFrame.Angles(0, 0, math.rad(14))
			* CFrame.Angles(0, angle, 0)
			* CFrame.new(0, 0, -ARC_RADIUS)
		table.insert(pieces, part)
	end
	local elapsed = 0
	local connection: RBXScriptConnection
	connection = RunService.Heartbeat:Connect(function(dt)
		elapsed += dt
		for index, part in pieces do
			local delay = (index - 1) / ARC_PIECES * ARC_SPREAD
			local progress = (elapsed / ARC_SECONDS - delay) / (1 - ARC_SPREAD)
			part.Transparency = if progress < 0 then 1 else math.clamp(progress, 0.1, 1)
		end
		if elapsed >= ARC_SECONDS then
			connection:Disconnect()
			for _, part in pieces do
				part:Destroy()
			end
		end
	end)
end

local function onSwing(tool: Tool)
	local character = tool.Parent
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return
	end
	EffectParts.sound(root.Position, SWING_SOUND, 0.5, 0.85)
	drawArc(root, getColors(tool))
	local trail = getTrail(tool)
	if trail then
		trail.Enabled = true
		task.delay(TRAIL_SECONDS, function()
			trail.Enabled = false
		end)
	end
end

local function onHit(tool: Tool)
	local position = tool:GetAttribute("HitAt")
	if typeof(position) == "Vector3" then
		EffectParts.burst(position, (getColors(tool)), 26, 9)
		EffectParts.sound(position, HIT_SOUND, 0.7, 0.7)
	end
end

local function watchTool(tool: Instance)
	if not (tool:IsA("Tool") and tool:GetAttribute("IsBat")) or tool:GetAttribute("Watched") then
		return
	end
	tool:SetAttribute("Watched", true) -- só neste cliente
	tool:GetAttributeChangedSignal("SwungAt"):Connect(function()
		onSwing(tool)
	end)
	tool:GetAttributeChangedSignal("HitAt"):Connect(function()
		onHit(tool)
	end)
end

local function watchCharacter(character: Model)
	character.ChildAdded:Connect(watchTool)
	for _, child in character:GetChildren() do
		watchTool(child)
	end
end

local function watchPlayer(player: Player)
	player.CharacterAdded:Connect(watchCharacter)
	if player.Character then
		watchCharacter(player.Character)
	end
end

function BatEffects.start()
	Players.PlayerAdded:Connect(watchPlayer)
	for _, player in Players:GetPlayers() do
		watchPlayer(player)
	end
end

return BatEffects
