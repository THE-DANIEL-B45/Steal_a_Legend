--!strict
-- Desenha o ninho da região em cada lugar de ovo e a cama do guardião, nas regiões que a têm (guardianNest).
-- O servidor só marca o lugar com uma peça invisível.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local EggLookConfig = require(Shared:WaitForChild("Config"):WaitForChild("EggLookConfig"))
local EggLooks = require(Shared:WaitForChild("Eggs"):WaitForChild("EggLooks"))
local PieceBuilder = require(Shared:WaitForChild("PieceBuilder"))

local TAG = "EggNest" -- server/World/WorldService
local CHECK_SECONDS = 0.5

local EggNests = {}

local nests: { [BasePart]: Model } = {}
local templates: { [any]: Model } = {} -- por função que desenha

local function getTemplate(regionId: number, draw: (PieceBuilder.Builder) -> ()): Model
	local template = templates[draw]
	if not template then
		template = Instance.new("Model")
		template.Name = "EggNest"
		template.WorldPivot = CFrame.identity
		local builder = PieceBuilder.new(template, regionId)
		draw(builder)
		for _, piece in builder.pieces do
			piece.part.CFrame = piece.offset
		end
		templates[draw] = template
	end
	return template
end

local function add(spot: Instance)
	if spot:IsA("BasePart") and not nests[spot] then
		local regionId = spot:GetAttribute("RegionId") :: number
		local looks: any = EggLooks[regionId]
		local draw = if spot:GetAttribute("Guardian") then looks.guardianNest else looks.nest
		if not draw then
			return
		end
		local nest = getTemplate(regionId, draw):Clone()
		if spot:GetAttribute("Guardian") then
			nest:ScaleTo(looks.guardianNestScale or 1)
		end
		nest:PivotTo(spot.CFrame * CFrame.new(0, -spot.Size.Y / 2, 0))
		nests[spot] = nest
	end
end

function EggNests.start()
	local folder = Instance.new("Folder")
	folder.Name = "EggNests"
	folder.Parent = Workspace

	CollectionService:GetInstanceAddedSignal(TAG):Connect(add)
	CollectionService:GetInstanceRemovedSignal(TAG):Connect(function(spot)
		local nest = nests[spot :: BasePart]
		if nest then
			nests[spot :: BasePart] = nil
			nest:Destroy()
		end
	end)
	for _, spot in CollectionService:GetTagged(TAG) do
		add(spot)
	end

	task.spawn(function()
		while true do
			local eye = Workspace.CurrentCamera.CFrame.Position
			for spot, nest in nests do
				local near = (spot.Position - eye).Magnitude < EggLookConfig.nestDistance
				if near ~= (nest.Parent ~= nil) then
					nest.Parent = if near then folder else nil
				end
			end
			task.wait(CHECK_SECONDS)
		end
	end)
end

return EggNests
