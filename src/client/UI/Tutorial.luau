--!strict
-- Mostra o passo atual do tutorial: o texto no topo e uma seta até o destino.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local TutorialConfig = require(ReplicatedStorage.Shared.Config.TutorialConfig)

local Hud = require(script.Parent.Hud)
local Kit = require(script.Parent.Kit)
local Toast = require(script.Parent.Toast)

local HEIGHT = 7 -- da marca acima do destino

local Tutorial = {}

local anchor: Part? -- peça invisível no destino
local beam: Beam?
local start: Attachment?

local function clear()
	for _, object in { anchor, start } :: { any } do
		object:Destroy()
	end
	anchor, beam, start = nil, nil, nil
end

local function point(target: Vector3)
	local part = Instance.new("Part")
	part.Name = "TutorialTarget"
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.Transparency = 1
	part.Size = Vector3.one
	part.Position = target + Vector3.yAxis

	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(60, 60)
	gui.StudsOffsetWorldSpace = Vector3.yAxis * HEIGHT
	gui.Parent = part
	local mark = Instance.new("TextLabel")
	mark.Size = UDim2.fromScale(1, 1)
	mark.BackgroundTransparency = 1
	mark.Text = "▼"
	mark.TextScaled = true
	mark.TextColor3 = Kit.colors.bonus
	mark.TextStrokeTransparency = 0
	mark.Parent = gui

	local finish = Instance.new("Attachment")
	finish.Parent = part
	local line = Instance.new("Beam")
	line.Attachment1 = finish
	line.Color = ColorSequence.new(Kit.colors.bonus)
	line.Transparency = NumberSequence.new(0.2)
	line.Width0 = 0.3
	line.Width1 = 1.2
	line.FaceCamera = true
	line.LightInfluence = 0
	line.Parent = part

	part.Parent = Workspace
	anchor, beam = part, line
end

function Tutorial.show(step: string, target: Vector3?)
	clear()
	Hud.setObjective(TutorialConfig.texts[step])
	if step == "done" then
		Toast.show("Tutorial concluído! Agora é com você.")
	elseif target then
		point(target)
		Tutorial.tick()
	end
end

-- Prende a linha ao personagem atual, que muda a cada nascimento.
function Tutorial.tick()
	local line = beam
	if not line or (start and start:IsDescendantOf(Workspace)) then
		return
	end
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if root then
		local attachment = Instance.new("Attachment")
		attachment.Name = "TutorialStart"
		attachment.Parent = root
		start = attachment
		line.Attachment0 = attachment
	end
end

return Tutorial
