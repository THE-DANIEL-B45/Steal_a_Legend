--!strict
-- Deixa transparente o lado do templo (colunas, paredes ou telhado) que fica entre a câmera e o jogador.
-- Nada no templo segura a câmera: a colisão dele são caixas invisíveis, que ela atravessa.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local SceneryConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("SceneryConfig"))

local LIST_SECONDS = 0.5 -- entre buscas das peças, que mudam com a compra de slots e o streaming
local AFTER_CAMERA = Enum.RenderPriority.Camera.Value + 1

-- As peças de um lado mudam juntas.
type Side = { parts: { BasePart }, fade: number }

local TempleFade = {}

local player = Players.LocalPlayer
local sides: { [string]: Side } = {}
local listedAt = -math.huge

local function list()
	local found: { [string]: Side } = {}
	local map = Workspace:FindFirstChild("Map")
	for _, base in if map then map:GetChildren() else {} do
		local temple = base:FindFirstChild("Temple")
		for _, part in if temple then temple:QueryDescendants("MeshPart") else {} do
			local name = string.match(part.Name, "^Roof") or string.match(part.Name, "^Wall%a+")
			if name then
				local key = `{base.Name}{name}`
				local side = found[key]
				if not side then
					local old = sides[key]
					side = { parts = {}, fade = if old then old.fade else 0 }
					found[key] = side
				end
				table.insert(side.parts, part :: BasePart)
			end
		end
	end
	sides = found
end

-- Se o segmento passa pela caixa da peça.
local function isBetween(part: BasePart, from: Vector3, to: Vector3): boolean
	local start = part.CFrame:PointToObjectSpace(from)
	local offset = part.CFrame:PointToObjectSpace(to) - start
	local half = part.Size / 2
	local enter, leave = 0, 1
	for _, axis in { "X", "Y", "Z" } do
		local origin, direction, limit = (start :: any)[axis], (offset :: any)[axis], (half :: any)[axis]
		if math.abs(direction) < 1e-6 then
			if math.abs(origin) > limit then
				return false
			end
		else
			local a, b = (-limit - origin) / direction, (limit - origin) / direction
			enter = math.max(enter, math.min(a, b))
			leave = math.min(leave, math.max(a, b))
		end
	end
	return enter <= leave
end

local function update(deltaTime: number)
	if os.clock() - listedAt > LIST_SECONDS then
		listedAt = os.clock()
		list()
	end
	local camera = Workspace.CurrentCamera
	local character = player.Character
	local head = character and character:FindFirstChild("Head")
	if not camera or not head or not head:IsA("BasePart") then
		return
	end
	local step = deltaTime / SceneryConfig.fadeSeconds
	for _, side in sides do
		local hidden = false
		for _, part in side.parts do
			hidden = hidden or isBetween(part, camera.CFrame.Position, head.Position)
		end
		side.fade = math.clamp(side.fade + (if hidden then step else -step), 0, 1)
		for _, part in side.parts do
			part.LocalTransparencyModifier = side.fade * SceneryConfig.fadeTransparency
		end
	end
end

function TempleFade.start()
	RunService:BindToRenderStep("TempleFade", AFTER_CAMERA, update)
end

return TempleFade
