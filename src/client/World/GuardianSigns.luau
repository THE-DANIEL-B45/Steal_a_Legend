--!strict
-- Placa de cada região com a Velocidade que o guardião exige: verde para quem já tem, vermelha e com cadeado
-- para quem não tem. A moldura de cada região está em GuardianSignLooks.
-- Conta com a criatura seguidora, como na perseguição (SpeedService.getChaseVelocidade).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Format = require(Shared:WaitForChild("Format"))
local Formulas = require(Shared.Formulas)
local PieceBuilder = require(Shared:WaitForChild("PieceBuilder"))
local RegionConfig = require(Shared.Config.RegionConfig)
local SignMath = require(Shared:WaitForChild("SignMath"))
local Types = require(Shared.Types)

local UI = script.Parent.Parent:WaitForChild("UI")
local HudKit = require(UI:WaitForChild("HudKit"))
local Icons = require(UI:WaitForChild("Icons"))
local StudUI = require(UI:WaitForChild("StudUI"))
local GuardianSignLooks = require(script.Parent:WaitForChild("GuardianSignLooks"))

local rgb = Color3.fromRGB
local TURN = math.rad(15) -- para quem vem pelo meio
local PIXELS_PER_STUD = 36 -- o texto do Roblox vai só até 100 pixels
local MAX_DISTANCE = 260
local SHOE = 108

type Look = { background: ColorSequence, outline: Color3 }
type Sign = { background: UIGradient, outline: UIStroke, lock: ImageLabel, reached: boolean? }

local REACHED: Look = { background = StudUI.seq(rgb(120, 235, 90), rgb(28, 165, 70)), outline = rgb(8, 62, 28) }
local MISSING: Look = { background = StudUI.seq(rgb(255, 100, 90), rgb(205, 28, 50)), outline = rgb(84, 4, 20) }

local GuardianSigns = {}

local signs: { [number]: Sign } = {}
local current: Types.PlayerState?

local function draw()
	local state = current
	if not state then
		return
	end
	local follower = if state.followerId then state.items[state.followerId] else nil
	local velocidade = state.velocidade * Formulas.followerMultiplier(follower)
	for regionId, sign in signs do
		local reached = velocidade >= RegionConfig[regionId].requirement
		if reached ~= sign.reached then
			sign.reached = reached
			local look = if reached then REACHED else MISSING
			sign.background.Color = look.background
			sign.outline.Color = look.outline
			sign.lock.Visible = not reached
		end
	end
end

-- O quadro: o tênis, o número e, para quem ainda não pode, o cadeado.
local function createBoard(regionId: number, board: Part)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Board"
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = PIXELS_PER_STUD
	gui.LightInfluence = 0
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.MaxDistance = MAX_DISTANCE

	local panel = StudUI.StudPanel(gui, { Size = UDim2.fromScale(1, 1), Gradient = MISSING.background, Corner = 0, Stroke = 0 })
	local row = HudKit.group(panel, "Row", Enum.FillDirection.Horizontal, 8)
	row.AnchorPoint = Vector2.new(0.5, 0.5)
	row.Position = UDim2.fromScale(0.5, 0.5)
	row.ZIndex = 5
	local shoe = HudKit.icon(row, Icons.velocidade, SHOE)
	shoe.Rotation = -8
	local lock = StudUI.Image(shoe, Icons.lock, {
		Size = UDim2.fromOffset(60, 60),
		Position = UDim2.fromScale(0.84, 0.8),
		Rotation = 14,
		ZIndex = 7,
	})
	local label = StudUI.Text(row, Format.number(RegionConfig[regionId].requirement), {
		TextSize = 100,
		AutoX = true,
		Size = UDim2.fromOffset(0, 120),
		Stroke = MISSING.outline,
		Thickness = 7,
	})
	label.LayoutOrder = 1
	signs[regionId] = {
		background = panel:FindFirstChild("Degrade") :: UIGradient, -- nome do kit
		outline = label:FindFirstChildOfClass("UIStroke") :: UIStroke,
		lock = lock,
		reached = nil,
	}
	gui.Adornee = board
	gui.Parent = board
end

local function create(regionId: number, guardian: CFrame)
	local model = Instance.new("Model")
	model.Name = "GuardianSign"
	local builder = PieceBuilder.new(model, regionId)
	local size = GuardianSignLooks.board
	local board = PieceBuilder.block(
		builder,
		Vector3.new(size.X, size.Y, 0.5),
		CFrame.new(0, GuardianSignLooks.middle, 0),
		rgb(40, 30, 40)
	)
	board.part.Name = "Board"
	GuardianSignLooks.frames[regionId](builder)

	local position = SignMath.getPosition(guardian.Position)
	local origin = CFrame.lookAt(position, position + Vector3.zAxis) * CFrame.Angles(0, -math.sign(position.X) * TURN, 0)
	for _, piece in builder.pieces do
		piece.part.CFrame = origin * piece.offset
	end
	createBoard(regionId, board.part :: Part)
	model.Parent = Workspace
end

function GuardianSigns.start()
	task.spawn(function()
		local map = Workspace:WaitForChild("Map")
		for regionId in RegionConfig do
			create(regionId, map:WaitForChild(`Region{regionId}`):GetAttribute("GuardianCFrame") :: CFrame)
		end
		draw()
	end)
end

function GuardianSigns.update(state: Types.PlayerState)
	current = state
	draw()
end

return GuardianSigns
