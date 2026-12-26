--!strict
-- Quem morre na luta com o chefe assiste a quem ainda está vivo, até ela acabar.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local Types = require(game:GetService("ReplicatedStorage").Shared.Types)
local Kit = require(script.Parent.Parent.UI.Kit)

local Spectate = {}

local fight: Types.BossFight?
local watching = false
local index = 1
local bar: Frame
local label: TextLabel

local function getHumanoid(player: Player?): Humanoid?
	local character = player and player.Character
	return character and character:FindFirstChildOfClass("Humanoid")
end

local function change(step: number)
	index += step
	Spectate.tick()
end

function Spectate.start()
	bar = Kit.panel(Kit.screen("Spectate", 5), UDim2.new(0.9, 0, 0, 56))
	bar.AnchorPoint = Vector2.new(0.5, 1)
	bar.Position = UDim2.new(0.5, 0, 1, -160)
	bar.Visible = false
	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = Vector2.new(360, math.huge)
	limit.Parent = bar
	local left = Kit.button(bar, "<", UDim2.fromOffset(48, 48), Kit.colors.button, function()
		change(-1)
	end)
	left.Position = UDim2.fromOffset(4, 4)
	local right = Kit.button(bar, ">", UDim2.fromOffset(48, 48), Kit.colors.button, function()
		change(1)
	end)
	right.AnchorPoint = Vector2.new(1, 0)
	right.Position = UDim2.new(1, -4, 0, 4)
	label = Kit.text(bar, "", Kit.textSize.normal)
	label.AutomaticSize = Enum.AutomaticSize.None
	label.Position = UDim2.fromOffset(56, 0)
	label.Size = UDim2.new(1, -112, 1, 0)
end

function Spectate.setFight(new: Types.BossFight?)
	fight = new
	Spectate.tick()
end

-- Repetido: o Roblox devolve a câmera ao personagem quando ele renasce.
function Spectate.tick()
	local camera = Workspace.CurrentCamera
	local current = fight
	local own = Players.LocalPlayer
	if not current or #current.alive == 0 or table.find(current.alive, own.UserId) then
		bar.Visible = false
		if watching then
			watching = false
			camera.CameraSubject = getHumanoid(own)
		end
		return
	end
	watching = true
	local userId = current.alive[(index - 1) % #current.alive + 1]
	local target = Players:GetPlayerByUserId(userId)
	local humanoid = getHumanoid(target)
	bar.Visible = true
	label.Text = `Você caiu. Assistindo: {if target then target.DisplayName else "..."}`
	if humanoid and camera.CameraSubject ~= humanoid then
		camera.CameraSubject = humanoid
	end
end

return Spectate
