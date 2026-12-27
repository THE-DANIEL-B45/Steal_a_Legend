--!strict
-- Desenha os morcegos do Eclipse. O servidor manda os trechos do voo e decide os acertos.
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local BatMath = require(ReplicatedStorage.Shared:WaitForChild("BatMath"))
local EffectParts = require(script.Parent.EffectParts)

local BODY_COLOR = Color3.fromRGB(80, 60, 105)
local WING_COLOR = Color3.fromRGB(125, 85, 150)
local EYE_COLOR = Color3.fromRGB(255, 20, 20)
local HEIGHT = 3.5 -- do chão ao corpo
local BOB = 0.5
local FLAP_SPEED = 14
local FLAP_ANGLE = math.rad(40)
local FOLLOW_RATE = 12 -- suaviza a troca de trecho
local EYE_DISTANCE = 75 -- os olhos aparecem antes do corpo, na escuridão
local PUFF_SECONDS = 0.35

type Bat = {
	folder: Folder,
	leg: BatMath.Leg,
	position: Vector3,
	facing: Vector3,
	still: { { part: Part, offset: CFrame } },
	wings: { { part: Part, side: number } },
}

local BatView = {}

local bats: { [number]: Bat } = {}
local connection: RBXScriptConnection?

local function addEye(part: Part)
	local gui = Instance.new("BillboardGui")
	gui.Name = "BatEye" -- Blindness não o esconde
	gui.Size = UDim2.fromScale(0.75, 0.75)
	gui.StudsOffset = Vector3.new(0, 0, 0.6) -- para a câmera: o corpo não os corta
	gui.LightInfluence = 0
	gui.Brightness = 3
	gui.MaxDistance = EYE_DISTANCE
	gui.Adornee = part
	local glow = Instance.new("Frame")
	glow.Size = UDim2.fromScale(1, 1)
	glow.BackgroundColor3 = EYE_COLOR
	glow.Parent = gui
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(1, 0)
	round.Parent = glow
	gui.Parent = part
end

local function create(leg: BatMath.Leg): Bat
	local folder = Instance.new("Folder")
	folder.Name = "Bat"
	local bat: Bat = {
		folder = folder,
		leg = leg,
		position = BatMath.position(leg, Workspace:GetServerTimeNow()),
		facing = Vector3.zAxis,
		still = {},
		wings = {},
	}
	local function add(color: Color3, material: Enum.Material, size: Vector3, offset: CFrame): Part
		local part = EffectParts.new(color, material, folder)
		part.Size = size
		table.insert(bat.still, { part = part, offset = offset })
		return part
	end
	add(BODY_COLOR, Enum.Material.SmoothPlastic, Vector3.new(1.3, 1.3, 1.5), CFrame.new())
	for _, side in { -1, 1 } do
		add(BODY_COLOR, Enum.Material.SmoothPlastic, Vector3.new(0.35, 0.8, 0.3), CFrame.new(side * 0.4, 0.9, -0.3))
		local eye = add(EYE_COLOR, Enum.Material.Neon, Vector3.new(0.35, 0.35, 0.2), CFrame.new(side * 0.32, 0.2, -0.8))
		addEye(eye)
		local wing = EffectParts.new(WING_COLOR, Enum.Material.SmoothPlastic, folder)
		wing.Size = Vector3.new(2.2, 0.15, 1.3)
		table.insert(bat.wings, { part = wing, side = side })
	end
	folder.Parent = Workspace
	return bat
end

local function remove(id: number)
	local bat = bats[id]
	bats[id] = nil
	bat.folder:Destroy()
	local puff = EffectParts.new(WING_COLOR, Enum.Material.SmoothPlastic, Workspace)
	puff.Shape = Enum.PartType.Ball
	puff.Size = Vector3.one
	puff.Transparency = 0.3
	puff.Position = bat.position + Vector3.yAxis * HEIGHT
	TweenService:Create(puff, TweenInfo.new(PUFF_SECONDS), { Size = Vector3.one * 5, Transparency = 1 }):Play()
	Debris:AddItem(puff, PUFF_SECONDS)
end

local function draw(dt: number)
	local now = Workspace:GetServerTimeNow()
	local time = os.clock()
	for id, bat in bats do
		local goal = BatMath.position(bat.leg, now)
		bat.position = bat.position:Lerp(goal, 1 - math.exp(-FOLLOW_RATE * dt))
		local direction = bat.leg.to - bat.leg.from
		if direction.Magnitude > 0.1 then
			bat.facing = bat.facing:Lerp(direction.Unit, 1 - math.exp(-FOLLOW_RATE * dt))
		end
		local center = bat.position + Vector3.yAxis * (HEIGHT + BOB * math.sin(time * 3 + id))
		local facing = if bat.facing.Magnitude > 0.01 then bat.facing else Vector3.zAxis
		local body = CFrame.lookAt(center, center + facing)
		for _, piece in bat.still do
			piece.part.CFrame = body * piece.offset
		end
		local flap = math.sin(time * FLAP_SPEED + id) * FLAP_ANGLE
		for _, wing in bat.wings do
			wing.part.CFrame = body
				* CFrame.new(wing.side * 0.55, 0.2, 0)
				* CFrame.Angles(0, 0, wing.side * flap)
				* CFrame.new(wing.side * 1.1, 0, 0)
		end
	end
end

-- A lista completa: quem não está nela sumiu.
function BatView.update(list: { BatMath.Bat })
	local present: { [number]: boolean } = {}
	for _, entry in list do
		present[entry.id] = true
		local bat = bats[entry.id]
		if bat then
			bat.leg = entry.leg
		else
			bats[entry.id] = create(entry.leg)
		end
	end
	for id in table.clone(bats) do
		if not present[id] then
			remove(id)
		end
	end
	if next(bats) and not connection then
		connection = RunService.RenderStepped:Connect(draw)
	elseif not next(bats) and connection then
		connection:Disconnect()
		connection = nil
	end
end

return BatView
