--!strict
-- O ovo do tutorial existe só para o dono dele, e quem está no tutorial só pode pegar esse ovo.
-- O servidor confere de novo; aqui se esconde o que o jogador não pode usar.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local EggPrompts = {}

local folder: Instance
local inTutorial = true -- até o primeiro estado chegar, nenhum ovo comum pode ser pego

local function ownerOf(model: Instance): number?
	return model:GetAttribute("OnlyFor") :: number?
end

local function refresh(model: Instance)
	local prompt = model:FindFirstChildWhichIsA("ProximityPrompt", true)
	if prompt then
		prompt.Enabled = not inTutorial or ownerOf(model) == Players.LocalPlayer.UserId
	end
end

local function added(model: Instance)
	local owner = ownerOf(model)
	if owner and owner ~= Players.LocalPlayer.UserId then
		-- Some só neste aparelho. O servidor continua com o ovo.
		task.defer(model.Destroy, model)
		return
	end
	refresh(model)
	-- Com o streaming, o prompt pode chegar depois do modelo.
	model.DescendantAdded:Connect(function(object: Instance)
		if object:IsA("ProximityPrompt") then
			refresh(model)
		end
	end)
end

function EggPrompts.start()
	task.spawn(function()
		folder = Workspace:WaitForChild("Eggs")
		folder.ChildAdded:Connect(added)
		for _, model in folder:GetChildren() do
			added(model)
		end
	end)
end

function EggPrompts.update(state: { tutorialStep: string })
	local active = state.tutorialStep ~= "done"
	if active == inTutorial then
		return
	end
	inTutorial = active
	for _, model in if folder then folder:GetChildren() else {} do
		refresh(model)
	end
end

return EggPrompts
