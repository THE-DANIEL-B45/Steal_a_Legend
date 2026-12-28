--!strict
-- Avatares dos primeiros colocados em cima dos pilares. A pose e o objeto na mão são do cliente (PodiumView).
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PodiumConfig = require(ReplicatedStorage.Shared.Config.PodiumConfig)

local MAX_NAME_HEIGHT = 8 -- do degrau até o nome: acessórios enormes não o levam para cima do quadro

type Place = { step: BasePart, player: Player?, model: Model? }

local Podium = {}

-- Preso ao degrau, que não se mexe, e não ao avatar animado.
local function addName(model: Model, step: BasePart, place: number, name: string)
	local bounds, size = model:GetBoundingBox()
	local top = bounds.Position.Y + size.Y / 2 - (step.Position.Y + step.Size.Y / 2)
	local gui = Instance.new("BillboardGui")
	gui.Name = "PodiumName"
	gui.Adornee = step
	gui.Size = UDim2.fromScale(6, 1)
	gui.StudsOffsetWorldSpace = Vector3.new(0, step.Size.Y / 2 + math.min(top, MAX_NAME_HEIGHT) + 0.8, 2)
	gui.MaxDistance = 120
	gui.LightInfluence = 0
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold
	label.TextColor3 = PodiumConfig.places[place].name
	label.TextStrokeTransparency = 0
	label.Text = `{place}º {name}`
	label.Parent = gui
	gui.Parent = model
end

-- Usa a aparência que o jogador tem agora. Espera o Roblox montar o avatar.
local function createAvatar(player: Player): Model?
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return nil
	end
	local ok, model = pcall(function()
		return Players:CreateHumanoidModelFromDescriptionAsync(
			humanoid:GetAppliedDescription(),
			Enum.HumanoidRigType.R15
		)
	end)
	return if ok then model else nil
end

local function stand(model: Model, step: BasePart)
	local humanoid = model:FindFirstChildOfClass("Humanoid") :: Humanoid
	local root = model.PrimaryPart :: BasePart
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.EvaluateStateMachine = false
	root.Anchored = true
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
		end
	end
	local height = step.Size.Y / 2 + humanoid.HipHeight + root.Size.Y / 2
	-- De costas para o quadro.
	model:PivotTo(step.CFrame * CFrame.new(0, height, 0) * CFrame.Angles(0, math.pi, 0))
end

local function show(entry: Place, place: number, player: Player)
	local model = createAvatar(player)
	-- O lugar pode ter mudado de dono enquanto o avatar era montado.
	if entry.player ~= player then
		if model then
			model:Destroy()
		end
		return
	elseif not model then
		entry.player = nil -- tenta de novo na próxima atualização
		return
	end
	model.Name = `Podium{place}`
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	model:SetAttribute("Place", place)
	CollectionService:AddTag(model, PodiumConfig.tag)
	stand(model, entry.step)
	addName(model, entry.step, place, player.DisplayName)
	model.Parent = entry.step
	entry.model = model
end

-- Devolve a função que mostra os jogadores, já em ordem.
function Podium.create(steps: { BasePart }): (ranked: { Player }) -> ()
	local places: { Place } = {}
	for index, step in steps do
		places[index] = { step = step }
	end
	return function(ranked: { Player })
		for index, entry in places do
			local player: Player? = ranked[index]
			if entry.player ~= player then
				entry.player = player
				if entry.model then
					entry.model:Destroy()
					entry.model = nil
				end
				if player then
					task.spawn(show, entry, index, player)
				end
			end
		end
	end
end

return Podium
