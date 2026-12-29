--!strict
-- Dá vida ao mapa: monta cada lugar de Life/Places e mexe tudo a cada quadro. Só visual e só neste cliente.
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")
local LifeConfig = require(Config:WaitForChild("LifeConfig"))
local PlaceConfigs = Config:WaitForChild("Places")
local WorldConfig = require(Config:WaitForChild("WorldConfig"))

local Kit = require(script.Parent:WaitForChild("Kit"))

local LENGTH = WorldConfig.regionLength
local REGIONS = { "Forest", "Crete", "Forge", "Atlantis", "Nordic", "Egypt", "Yokai" } -- pelo número da região

local Life = {}

local kits: { Kit.Kit } = {}
local folder: Folder
local heavens: Instance?

-- De 0 (dia) a 1 (noite), pelo relógio que o Sky move.
function Life.getNight(): number
	local clock = Lighting.ClockTime
	return if clock > 12 then math.clamp((clock - 17) / 2.5, 0, 1) else 1 - math.clamp((clock - 4.5) / 2, 0, 1)
end

function Life.getPlace(name: string): (CFrame, number, number, boolean)
	local region = table.find(REGIONS, name)
	if region then
		local start = -(region - 1) * LENGTH
		return CFrame.new(0, 0, start), start, start - LENGTH, false
	end
	return CFrame.identity, WorldConfig.plazaDepth, 0, name == "Heavens"
end

local function build(name: string)
	local module = script.Parent.Places:WaitForChild(name)
	local origin, nearZ, farZ, always = Life.getPlace(name)
	local kit = Kit.new(name, folder, origin, nearZ, farZ, always)
	-- Um lugar com defeito não pode derrubar os outros nem o resto do jogo.
	local ok, problem = xpcall(function()
		(require :: any)(module).build(kit, (require :: any)(PlaceConfigs:WaitForChild(name)))
	end, debug.traceback)
	if not ok then
		warn(`[Life] {name}: {problem}`)
	end
	table.insert(kits, kit)
	kit:refresh() -- a qualidade pode ter mudado durante a montagem
end

local function getPlayerPosition(eye: Vector3): Vector3
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root.Position else eye
end

local frameSeconds = 1 / 60 -- média recente
local slowUntil = 0

local function watchSpeed(dt: number, now: number)
	frameSeconds += (math.min(dt, 0.25) - frameSeconds) * math.min(dt, 1) -- média de cerca de 1 segundo
	for _, step in LifeConfig.slow do
		if frameSeconds > 1 / step.fps then
			Kit.setSlowest(step.seconds)
			slowUntil = now + LifeConfig.slowHold
			return
		end
	end
	if now > slowUntil then
		Kit.setSlowest(0)
	end
end

-- `whenSkyIsFree` chama de volta quando a cena de entrada acaba: antes disso, o céu é dela.
function Life.start(whenSkyIsFree: (callback: () -> ()) -> ())
	folder = Instance.new("Folder")
	folder.Name = "Life"
	folder.Parent = Workspace
	task.spawn(function()
		build("Safe")
		for _, name in REGIONS do
			build(name)
		end
	end)
	whenSkyIsFree(function()
		task.spawn(build, "Heavens")
	end)
	RunService.PreRender:Connect(function(dt)
		watchSpeed(dt, os.clock())
		local camera = Workspace.CurrentCamera.CFrame
		local context: Kit.Context = {
			time = os.clock(),
			night = Life.getNight(),
			player = getPlayerPosition(camera.Position),
			eye = camera.Position,
		}
		for _, kit in kits do
			kit:update(dt, context, camera.LookVector)
		end
		Kit.flush()
	end)
end

-- Partes de 0 a 1 (client/World/Quality).
function Life.setQuality(animals: number, particles: number, details: boolean)
	Kit.setQuality(animals, particles, details)
	for _, kit in kits do
		kit:refresh()
	end
end

-- Na cena de abertura de um evento (EventScene), o céu é dela.
function Life.setSkyVisible(visible: boolean)
	heavens = heavens or folder:FindFirstChild("Heavens")
	if heavens then
		heavens.Parent = if visible then folder else nil
	end
end

return Life
