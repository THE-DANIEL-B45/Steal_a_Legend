--!strict
-- Carrega os modelos 3D da artista no começo do servidor e guarda um de cada para copiar.
local AssetService = game:GetService("AssetService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local CreatureMeshConfig = require(Shared.Config.CreatureMeshConfig)
local CreatureRig = require(Shared.CreatureRig)

local LOAD_ATTEMPTS = 2 -- o servidor espera por elas antes de abrir

local CreatureMeshes = {}

local templates: { [string]: Model } = {}

local function build(creatureId: string, config: CreatureMeshConfig.CreatureMesh): Model
	local asset = AssetService:LoadAssetAsync(config.assetId)
	-- A cor da peça não aparece sobre a textura; a da SurfaceAppearance, sim (ModifierTint). Um script
	-- não pode criá-la com imagem, por isso ela vem pronta de CreatureTextures.model.json.
	local texture = script.Parent.CreatureTextures[creatureId]
	local rig = CreatureRig.get(creatureId) :: CreatureRig.Rig
	local model = Instance.new("Model")
	model.Name = creatureId

	-- Parada no centro da base: as animações mexem nas outras peças, e o modelo não sai do lugar.
	local root = Instance.new("Part")
	root.Name = "Root"
	root.Size = Vector3.one * 0.2
	root.Transparency = 1
	root.Parent = model
	model.PrimaryPart = root

	for name in rig.pieces do
		local part = asset:FindFirstChild(name, true)
		while part and not part:IsA("MeshPart") do
			part = part:FindFirstChildWhichIsA("MeshPart", true)
		end
		assert(part, `o modelo de {creatureId} não tem a peça {name}`)
		local mesh = part :: MeshPart
		mesh.Size *= config.scale
		mesh.Material = Enum.Material.SmoothPlastic
		mesh.Transparency = config.transparency and config.transparency[name] or 0
		texture:Clone().Parent = mesh
		mesh.Parent = model
	end
	asset:Destroy()

	for _, part in model:GetChildren() do
		if part:IsA("BasePart") then
			part.Anchored = true
			part.CanCollide = false
			part.CanTouch = false
			part.CanQuery = false
			part.Massless = true
		end
	end
	root.CFrame = CFrame.identity
	CreatureRig.apply(rig, model, CreatureRig.pose(rig, "idle", 0))
	model:SetAttribute("Rig", creatureId) -- client/World/CreatureAnimator
	return model
end

function CreatureMeshes.load()
	for creatureId, config in CreatureMeshConfig do
		for attempt = 1, LOAD_ATTEMPTS do
			local ok, result = pcall(build, creatureId, config)
			if ok then
				templates[creatureId] = result
				break
			end
			warn(`[CreatureMeshes] {creatureId}, tentativa {attempt}: {result}`)
			task.wait(attempt)
		end
	end
end

-- nil se a criatura não tem modelo 3D ou se ele não carregou: ModelService usa os blocos.
function CreatureMeshes.clone(creatureId: string): Model?
	local template = templates[creatureId]
	return template and template:Clone()
end

return CreatureMeshes
