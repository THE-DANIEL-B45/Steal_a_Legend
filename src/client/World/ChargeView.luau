--!strict
-- Caminho da investida do Minotauro: uma faixa escura com setas vermelhas que correm para onde ele vai.
-- O servidor cria a faixa, invisível e do tamanho exato do golpe (server/Chase/Charge), com a etiqueta ChargeWarning.
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local EffectParts = require(script.Parent.EffectParts)

local rgb = Color3.fromRGB
local FLOOR, EDGE = rgb(70, 8, 14), rgb(255, 40, 40)
local ARROW, HOT = rgb(255, 58, 40), rgb(255, 190, 60) -- HOT: já correndo
local SPACING = 8 -- studs entre duas setas
local MAX_ARROWS = 34
local ARM = Vector3.new(1.25, 0.16, 4)
local EDGE_WIDTH = 0.35
local REVEAL_SECONDS = 0.35 -- a faixa se estende do guardião até o fim
local SPEED = { warning = 20, running = 65 } -- studs/s das setas
local FADE = 7 -- studs em que uma seta aparece e some, nas pontas

local ChargeView = {}

local function show(strip: BasePart)
	local runsAt = strip:GetAttribute("RunsAt")
	if type(runsAt) ~= "number" then
		return
	end
	local width, length = strip.Size.X, strip.Size.Z
	local start = strip.CFrame * CFrame.new(0, 0, length / 2) -- aos pés do guardião, olhando para o alvo
	local folder = Instance.new("Folder")
	folder.Name = "ChargeArrows"
	folder.Parent = Workspace

	local function add(color: Color3, material: Enum.Material, transparency: number): Part
		local part = EffectParts.new(color, material, folder)
		part.CastShadow = false
		part.Transparency = transparency
		return part
	end
	local floor = add(FLOOR, Enum.Material.SmoothPlastic, 0.35)
	local edges = { add(EDGE, Enum.Material.Neon, 0), add(EDGE, Enum.Material.Neon, 0) }
	local count = math.clamp(math.round(length / SPACING), 2, MAX_ARROWS)
	local spacing = length / count
	local arms: { BasePart } = {}
	for _ = 1, count * 2 do
		local arm = add(ARROW, Enum.Material.Neon, 1)
		arm.Size = ARM
		table.insert(arms, arm)
	end

	local bornAt = os.clock()
	local travelled = 0
	local poses = table.create(#arms, CFrame.identity)
	while strip.Parent do
		local dt = RunService.PreRender:Wait()
		local shown = math.clamp((os.clock() - bornAt) / REVEAL_SECONDS, 0.02, 1)
		local reach = length * (1 - (1 - shown) ^ 2)
		local running = Workspace:GetServerTimeNow() >= runsAt
		travelled += dt * (if running then SPEED.running else SPEED.warning)
		floor.Size = Vector3.new(width, 0.1, reach)
		floor.CFrame = start * CFrame.new(0, -0.12, -reach / 2)
		for index, edge in edges do
			local side = if index == 1 then -1 else 1
			edge.Size = Vector3.new(EDGE_WIDTH, 0.18, reach)
			edge.CFrame = start * CFrame.new(side * (width - EDGE_WIDTH) / 2, 0, -reach / 2)
			edge.Color = if running then HOT else EDGE
		end
		for index = 1, count do
			local along = ((index - 1) * spacing + travelled) % length
			local visible = math.clamp(math.min(along, reach - along) / FADE, 0, 1)
			for slot, side in { -1, 1 } do
				local id = (index - 1) * 2 + slot
				-- Do bico, no meio da faixa, para trás e para o lado.
				poses[id] = start * CFrame.new(side * 1.12, 0, -along + 1.12) * CFrame.Angles(0, side * math.pi / 4, 0)
				arms[id].Transparency = 1 - visible
				arms[id].Color = if running then HOT else ARROW
			end
		end
		Workspace:BulkMoveTo(arms, poses, Enum.BulkMoveMode.FireCFrameChanged)
	end
	folder:Destroy()
end

function ChargeView.start()
	CollectionService:GetInstanceAddedSignal("ChargeWarning"):Connect(function(strip)
		if strip:IsA("BasePart") then
			show(strip)
		end
	end)
end

return ChargeView
