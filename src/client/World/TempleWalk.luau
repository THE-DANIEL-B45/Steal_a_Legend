--!strict
-- Segura o movimento do jogador dentro de qualquer templo, da escada até o fundo.
-- O servidor manda o movimento no atributo WalkSpeed do Humanoid; o limite é aplicado aqui, sem esperar por ele,
-- porque quem corre a 5x atravessaria o templo antes de a resposta chegar.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")
local PlayerConfig = require(Config:WaitForChild("PlayerConfig"))
local SpeedConfig = require(Config:WaitForChild("SpeedConfig"))

local LIST_SECONDS = 0.5 -- entre buscas do piso, que muda com a compra de slots e o streaming
local MAX_HEIGHT = 25 -- acima do piso, contando o pulo
local LIMIT = PlayerConfig.baseWalkSpeed * SpeedConfig.templeWalkMultiplier

local TempleWalk = {}

local floors: { BasePart } = {}
local listedAt = -math.huge

local function list()
	table.clear(floors)
	local map = Workspace:FindFirstChild("Map")
	for _, base in if map then map:GetChildren() else {} do
		local temple = base:FindFirstChild("Temple")
		for _, part in if temple then temple:GetChildren() else {} do
			if (part.Name == "TempleFloor" or part.Name == "TempleStairs") and part:IsA("BasePart") then
				table.insert(floors, part)
			end
		end
	end
end

local function isInTemple(position: Vector3): boolean
	for _, floor in floors do
		local offset = floor.CFrame:PointToObjectSpace(position)
		if
			math.abs(offset.X) <= floor.Size.X / 2
			and math.abs(offset.Z) <= floor.Size.Z / 2
			and offset.Y > -floor.Size.Y / 2
			and offset.Y < floor.Size.Y / 2 + MAX_HEIGHT
		then
			return true
		end
	end
	return false
end

local function update()
	if os.clock() - listedAt > LIST_SECONDS then
		listedAt = os.clock()
		list()
	end
	local character = Players.LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local speed = humanoid and humanoid:GetAttribute("WalkSpeed")
	if not humanoid or not root or not root:IsA("BasePart") or type(speed) ~= "number" then
		return
	end
	local wanted = if isInTemple(root.Position) then math.min(speed, LIMIT) else speed
	if humanoid.WalkSpeed ~= wanted then
		humanoid.WalkSpeed = wanted
	end
end

function TempleWalk.start()
	RunService.PreSimulation:Connect(update)
end

return TempleWalk
