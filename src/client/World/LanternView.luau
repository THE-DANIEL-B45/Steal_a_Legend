--!strict
-- A lanterna que flutua atrás de cada jogador durante o Eclipse. O brilho mostra o óleo (atributo `Oil`, do servidor).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local EffectParts = require(script.Parent:WaitForChild("EffectParts"))

local rgb = Color3.fromRGB
local METAL = rgb(120, 84, 50)
local GOLD = rgb(235, 175, 70)
local FLAME = rgb(255, 196, 90)
local EMPTY = rgb(64, 60, 76)
local PLACE = Vector3.new(2, 1.5, 2.2) -- atrás, à direita do jogador
local FOLLOW_RATE = 9
local LOW = 0.35 -- com menos óleo que isto, ela pisca

type Lantern = { folder: Folder, parts: { BasePart }, offsets: { CFrame }, glass: Part, light: PointLight, position: Vector3 }

local LanternView = {}

local lanterns: { [Player]: Lantern } = {}

-- Também usada nos postes, maior. `offsets` a partir do centro do vidro.
function LanternView.build(parent: Instance, scale: number): ({ BasePart }, { CFrame }, Part)
	local parts: { BasePart }, offsets: { CFrame } = {}, {}
	local function add(color: Color3, material: Enum.Material, size: Vector3, offset: CFrame): Part
		local part = EffectParts.new(color, material, parent)
		part.CastShadow = false
		part.Size = size * scale
		table.insert(parts, part)
		table.insert(offsets, offset.Rotation + offset.Position * scale)
		return part
	end
	local smooth = Enum.Material.SmoothPlastic
	local glass = add(FLAME, Enum.Material.Neon, Vector3.new(0.62, 0.8, 0.62), CFrame.identity)
	add(METAL, smooth, Vector3.new(1, 0.2, 1), CFrame.new(0, -0.5, 0))
	add(GOLD, smooth, Vector3.new(0.7, 0.14, 0.7), CFrame.new(0, -0.66, 0))
	add(METAL, smooth, Vector3.new(1, 0.18, 1), CFrame.new(0, 0.5, 0))
	add(GOLD, smooth, Vector3.new(0.64, 0.24, 0.64), CFrame.new(0, 0.7, 0) * CFrame.Angles(0, math.pi / 4, 0))
	for _, x in { -1, 1 } do
		for _, z in { -1, 1 } do
			add(METAL, smooth, Vector3.new(0.12, 0.84, 0.12), CFrame.new(x * 0.4, 0, z * 0.4))
		end
	end
	-- Alça.
	for _, side in { -1, 1 } do
		add(GOLD, smooth, Vector3.new(0.09, 0.42, 0.09), CFrame.new(side * 0.2, 0.98, 0) * CFrame.Angles(0, 0, side * 0.5))
	end
	add(GOLD, smooth, Vector3.new(0.26, 0.09, 0.09), CFrame.new(0, 1.16, 0))
	return parts, offsets, glass
end

local function getRoot(player: Player): BasePart?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

local function create(position: Vector3): Lantern
	local folder = Instance.new("Folder")
	folder.Name = "Lantern"
	local parts, offsets, glass = LanternView.build(folder, 1)
	local light = Instance.new("PointLight")
	light.Color = FLAME
	light.Range = 24
	light.Parent = glass
	folder.Parent = Workspace
	return { folder = folder, parts = parts, offsets = offsets, glass = glass, light = light, position = position }
end

local function draw(player: Player, root: BasePart, oil: number, dt: number)
	local time = os.clock()
	local goal = root.CFrame:PointToWorldSpace(PLACE)
	local lantern = lanterns[player]
	if not lantern then
		lantern = create(goal)
		lanterns[player] = lantern
	end
	if (goal - lantern.position).Magnitude > 40 then
		lantern.position = goal -- voltou para a base
	end
	lantern.position = lantern.position:Lerp(goal, 1 - math.exp(-FOLLOW_RATE * dt))
	local lag = (goal - lantern.position) * 0.12
	local frame = CFrame.new(lantern.position + Vector3.yAxis * math.sin(time * 2.4) * 0.22)
		* CFrame.Angles(math.clamp(lag.Z, -0.5, 0.5), 0, math.clamp(-lag.X, -0.5, 0.5))
	local cframes = {}
	for index, offset in lantern.offsets do
		cframes[index] = frame * offset
	end
	Workspace:BulkMoveTo(lantern.parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)

	local power = if oil <= 0 then 0 else 0.45 + 0.55 * oil
	if oil > 0 and oil < LOW then
		power *= if math.noise(time * 9, 3) > 0.1 then 0.35 else 1
	end
	lantern.glass.Color = EMPTY:Lerp(FLAME, power)
	lantern.glass.Material = if oil > 0 then Enum.Material.Neon else Enum.Material.SmoothPlastic
	lantern.light.Brightness = 1.5 * power
	lantern.light.Range = 12 + 14 * power
end

function LanternView.start()
	RunService.RenderStepped:Connect(function(dt)
		for _, player in Players:GetPlayers() do
			local oil = player:GetAttribute("Oil")
			local root = getRoot(player)
			if type(oil) == "number" and root then
				draw(player, root, oil, dt)
			elseif lanterns[player] then
				lanterns[player].folder:Destroy()
				lanterns[player] = nil
			end
		end
		for player, lantern in lanterns do
			if not player.Parent then
				lantern.folder:Destroy()
				lanterns[player] = nil
			end
		end
	end)
end

return LanternView
