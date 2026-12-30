--!strict
-- Carrega o cenário da artista no começo do servidor e guarda um modelo de cada para copiar.
-- Os módulos desta pasta dizem onde fica cada peça e são gerados por tools/exportar_cenario.py.
local AssetService = game:GetService("AssetService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SceneryConfig = require(ReplicatedStorage.Shared.Config.SceneryConfig)
local TreadmillMotionConfig = require(ReplicatedStorage.Shared.Config.TreadmillMotionConfig)

local MESH_TURN = CFrame.Angles(0, math.pi, 0) -- o Roblox vira as malhas do GLB ao importar
local LOAD_ATTEMPTS = 2 -- o servidor espera por eles antes de abrir

export type Box = { center: { number }, size: { number } }
export type Data = {
	pieces: { { name: string, center: { number }, size: { number }, pivot: { number }?, travel: { number }? } },
	beltTile: { number }?,
	backZ: number?,
	slots: { { number } }?,
	boxes: { Box }?,
}

local Scenery = {}

local templates: { [string]: Model } = {}
local folder = Instance.new("Folder") -- no ReplicatedStorage, para o cliente baixar o próximo nível antes da compra
folder.Name = "SceneryModels"

function Scenery.vector(list: { number }): Vector3
	return Vector3.new(list[1], list[2], list[3])
end

function Scenery.getData(name: string): Data
	return (require :: any)(script[name])
end

-- A lona vira uma imagem repetida em um bloco, porque o cliente precisa fazê-la andar.
local function createBelt(mesh: MeshPart, size: Vector3, tile: { number }): Part
	local belt = Instance.new("Part")
	belt.Size = size
	belt.Transparency = 1
	local texture = Instance.new("Texture")
	texture.Name = "Belt"
	texture.Face = Enum.NormalId.Top
	texture.Texture = mesh.TextureID
	texture.StudsPerTileU, texture.StudsPerTileV = tile[1], tile[2]
	texture.Parent = belt
	return belt
end

local function build(name: string, assetId: number): Model
	local asset = AssetService:LoadAssetAsync(assetId)
	local data = Scenery.getData(name)
	-- Um script não pode criar SurfaceAppearance com imagem: ela vem pronta de SceneryTextures.model.json.
	local glow = script.Parent.SceneryTextures:FindFirstChild(name)
	local model = Instance.new("Model")
	model.Name = name
	for _, piece in data.pieces do
		local mesh = asset:FindFirstChild(piece.name, true)
		while mesh and not mesh:IsA("MeshPart") do
			mesh = mesh:FindFirstChildWhichIsA("MeshPart", true)
		end
		assert(mesh, `o modelo {name} não tem a peça {piece.name}`)
		local part: BasePart = mesh :: MeshPart
		local motion = TreadmillMotionConfig.find(name, piece.name)
		if data.beltTile and piece.name == "Belt" then
			part = createBelt(mesh :: MeshPart, Scenery.vector(piece.size), data.beltTile)
		elseif glow and (string.find(piece.name, "^Glow") or string.find(piece.name, "Number") or (motion and motion.glow)) then
			local surface = glow:Clone() :: any
			surface.EmissiveStrength = SceneryConfig.glow
			surface.Parent = part
		end
		local opacity = string.match(piece.name, "^Clear(%d+)$")
		if opacity then
			part.Transparency = 1 - (tonumber(opacity) :: number) / 100
			part.CastShadow = false
		end
		part.Name = piece.name
		part.Material = Enum.Material.SmoothPlastic
		part.Anchored = true
		-- A colisão são caixas invisíveis, que a câmera atravessa.
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.CFrame = CFrame.new(Scenery.vector(piece.center)) * (if part:IsA("MeshPart") then MESH_TURN else CFrame.identity)
		if motion then
			-- O cliente move a peça a partir daqui (client/World/TreadmillMotion).
			part:SetAttribute("Rest", part.CFrame)
			part:SetAttribute("Pivot", if piece.pivot then Scenery.vector(piece.pivot) else nil)
			part:SetAttribute("Travel", if piece.travel then Scenery.vector(piece.travel) else nil)
			part.CastShadow = not string.find(piece.name, "^Glow")
		end
		part.Parent = model
	end
	asset:Destroy()
	model.WorldPivot = CFrame.identity
	return model
end

local function load(name: string, assetId: number)
	for attempt = 1, LOAD_ATTEMPTS do
		local ok, result = pcall(build, name, assetId)
		if ok then
			templates[name] = result
			result.Parent = folder
			return
		end
		warn(`[Scenery] {name}, tentativa {attempt}: {result}`)
		task.wait(1)
	end
end

-- Todos ao mesmo tempo; só volta quando o último terminar.
function Scenery.load()
	local pending = 0
	for name, assetId in SceneryConfig.assets do
		pending += 1
		task.spawn(function()
			load(name, assetId)
			pending -= 1
		end)
	end
	while pending > 0 do
		task.wait()
	end
	folder.Parent = ReplicatedStorage
end

-- Com a origem do modelo em `cframe`, a partir da qual ele cresce com `scale`, que pode ser diferente em cada eixo. nil se ele não carregou: WorldService mostra as caixas de colisão.
function Scenery.place(name: string, cframe: CFrame, parent: Instance, scale: Vector3?): Model?
	local template = templates[name]
	if not template then
		return nil
	end
	local model = template:Clone()
	if scale then
		-- As peças só giram meia volta: o tamanho de cada uma está nos mesmos eixos do modelo.
		for _, part in model:GetChildren() do
			if part:IsA("BasePart") then
				part.Size *= scale
				part.CFrame = part.CFrame.Rotation + part.Position * scale
			end
		end
	end
	model:PivotTo(cframe)
	model.Parent = parent
	return model
end

function Scenery.placePiece(name: string, piece: string, cframe: CFrame, parent: Instance, scale: number?): boolean
	local template = templates[name]
	local source = template and template:FindFirstChild(piece)
	if source and source:IsA("BasePart") then
		local part = source:Clone()
		local factor = scale or 1
		part.Size *= factor
		part.CFrame = cframe * (source.CFrame - source.Position + source.Position * factor)
		part.Parent = parent
		return true
	end
	return false
end

return Scenery
