--!strict
-- Cegueira do Eclipse: esconde de longe os textos do mundo, que a neblina de Sky não cobre.
local Workspace = game:GetService("Workspace")

local LABEL_DISTANCE = 40 -- da câmera
local ALWAYS_VISIBLE = { BatEye = true }

local Blindness = {}

local original: { [LayerCollector]: number } = {}
local added: RBXScriptConnection?

local function limit(object: Instance)
	if not (object:IsA("BillboardGui") or object:IsA("SurfaceGui")) or original[object] then
		return
	end
	-- A marca do tutorial continua guiando o novato.
	if ALWAYS_VISIBLE[object.Name] or (object.Parent and object.Parent.Name == "TutorialTarget") then
		return
	end
	original[object] = object.MaxDistance
	-- 0 significa sem limite.
	object.MaxDistance = if object.MaxDistance > 0 then math.min(object.MaxDistance, LABEL_DISTANCE) else LABEL_DISTANCE
end

function Blindness.set(on: boolean)
	if on == (added ~= nil) then
		return
	end
	if on then
		added = Workspace.DescendantAdded:Connect(limit)
		for _, object in Workspace:GetDescendants() do
			limit(object)
		end
		return
	end
	(added :: RBXScriptConnection):Disconnect()
	added = nil
	for object, distance in original do
		(object :: any).MaxDistance = distance
	end
	table.clear(original)
end

return Blindness
