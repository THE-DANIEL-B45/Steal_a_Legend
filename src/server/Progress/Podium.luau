--!strict
-- Avatares dos primeiros colocados em cima do pódio.
local Players = game:GetService("Players")

local PLACE_COLORS = {
	Color3.fromRGB(255, 205, 70),
	Color3.fromRGB(215, 220, 230),
	Color3.fromRGB(225, 150, 90),
}
local IDLE_ANIMATION = "rbxassetid://507766666"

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
	label.TextColor3 = PLACE_COLORS[place]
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

local function animate(model: Model)
	local animator = model:FindFirstChildWhichIsA("Animator", true)
	if animator then
		local animation = Instance.new("Animation")
		animation.AnimationId = IDLE_ANIMATION
		local track = animator:LoadAnimation(animation)
		track.Looped = true
		track:Play()
	end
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
	stand(model, entry.step)
	addName(model, entry.step, place, player.DisplayName)
	model.Parent = entry.step
	animate(model)
	entry.model = model
end

-- Devolve a função que mostra os jogadores, já em ordem.
function Podium.create(steps: { BasePart }): (ranked: { Player }) -> ()
	local places: { Place } = {}
	for index, step in steps do
		step.Color = PLACE_COLORS[index]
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
