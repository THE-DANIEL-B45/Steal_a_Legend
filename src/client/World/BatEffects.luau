--!strict
-- Golpe do bastão, visto por todos: o corpo (BatPose), rastro, arco de luz e, quando acerta, uma explosão.
-- O servidor avisa pelos atributos SwungAt e HitAt da Tool; Swing diz qual das sequências de AnimationConfig.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local AnimationConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("AnimationConfig"))

local BatPose = require(script.Parent:WaitForChild("BatPose"))
local EffectParts = require(script.Parent:WaitForChild("EffectParts"))

local WHITE = ColorSequence.new(Color3.new(1, 1, 1))
local TRAIL_SECONDS = 0.45
local ARC_SPREAD = 0.55 -- parte do tempo entre a primeira peça do arco e a última
local SWING_SOUND = "rbxasset://sounds/swordslash.wav"
local SLAM_DELAY = 0.1 -- do começo do arco até o bastão chegar ao chão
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

local function getSwing(tool: Tool): AnimationConfig.Swing
	local swings = AnimationConfig.swings
	return swings[tool:GetAttribute("Swing") or 1] or swings[1]
end

local function drawArc(root: BasePart, arc: AnimationConfig.Arc, first: Color3, last: Color3)
	local center = root.CFrame * CFrame.new(0, 0.3, 0)
	local pieces = {}
	for index = 1, arc.pieces do
		local progress = (index - 1) / (arc.pieces - 1)
		local thickness = math.sin(progress * math.pi) -- afina nas pontas
		local part = EffectParts.new(first:Lerp(last, progress), Enum.Material.Neon, Workspace)
		part.Name = "BatArc"
		part.CastShadow = false
		part.Transparency = 1
		local width = 2 * arc.radius * math.sin(math.rad(math.abs(arc.to - arc.from)) / (arc.pieces - 1) / 2) * 1.1
		part.Size = Vector3.new(width, 0.08 + thickness * 0.5, 0.15 + thickness * 1.1)
		local angle = math.rad(arc.from + (arc.to - arc.from) * progress)
		part.CFrame = center
			* CFrame.Angles(0, 0, math.rad(arc.tilt))
			* CFrame.Angles(0, angle, 0)
			* CFrame.new(0, 0, -arc.radius)
		table.insert(pieces, part)
	end
	local elapsed = 0
	local connection: RBXScriptConnection
	connection = RunService.Heartbeat:Connect(function(dt)
		elapsed += dt
		for index, part in pieces do
			local delay = (index - 1) / arc.pieces * ARC_SPREAD
			local progress = (elapsed / arc.seconds - delay) / (1 - ARC_SPREAD)
			part.Transparency = if progress < 0 then 1 else math.clamp(progress, 0.1, 1)
		end
		if elapsed >= arc.seconds then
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
	local swing = getSwing(tool)
	BatPose.swing(character :: Model, swing)
	-- O arco e o rastro saem com o golpe, depois do preparo.
	task.wait(swing.arc.at)
	if tool.Parent ~= character then
		return
	end
	EffectParts.sound(root.Position, SWING_SOUND, 0.5, 0.85)
	drawArc(root, swing.arc, getColors(tool))
	if swing.slam then
		task.delay(SLAM_DELAY, function()
			local ahead = root.CFrame * CFrame.new(0, -2.4, -4.5)
			EffectParts.burst(ahead.Position, (getColors(tool)), 16, 7)
		end)
	end
	local trail = getTrail(tool)
	if trail then
		trail.Enabled = true
		task.delay(TRAIL_SECONDS, function()
			trail.Enabled = false
		end)
	end
end

local function onHit(tool: Tool, swungAt: number)
	local position = tool:GetAttribute("HitAt")
	if typeof(position) == "Vector3" then
		if tool.Parent and tool.Parent:IsA("Model") then
			BatPose.hit(tool.Parent)
		end
		-- Junto com o bastão; o acerto pode chegar já no meio do golpe.
		task.wait(math.max(0, getSwing(tool).arc.at - (os.clock() - swungAt)))
		EffectParts.burst(position, (getColors(tool)), 26, 9)
		EffectParts.sound(position, HIT_SOUND, 0.7, 0.7)
	end
end

local function watchTool(tool: Instance)
	if not (tool:IsA("Tool") and tool:GetAttribute("IsBat")) or tool:GetAttribute("Watched") then
		return
	end
	tool:SetAttribute("Watched", true) -- só neste cliente
	local swungAt = 0 -- os.clock() deste cliente
	tool:GetAttributeChangedSignal("SwungAt"):Connect(function()
		swungAt = os.clock()
		onSwing(tool)
	end)
	tool:GetAttributeChangedSignal("HitAt"):Connect(function()
		onHit(tool, swungAt)
	end)
end

local function watchCharacter(character: Model)
	local function added(child: Instance)
		watchTool(child)
		if child:IsA("Tool") and child:GetAttribute("IsBat") then
			BatPose.hold(character)
		end
	end
	character.ChildAdded:Connect(added)
	for _, child in character:GetChildren() do
		added(child)
	end
end

local function watchPlayer(player: Player)
	player.CharacterAdded:Connect(watchCharacter)
	if player.Character then
		watchCharacter(player.Character)
	end
end

function BatEffects.start()
	BatPose.start()
	Players.PlayerAdded:Connect(watchPlayer)
	for _, player in Players:GetPlayers() do
		watchPlayer(player)
	end
end

return BatEffects
