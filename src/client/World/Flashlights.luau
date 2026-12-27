--!strict
-- Lanternas do Eclipse: uma no ombro de cada jogador, para a mão ficar livre. Cada cliente cria as que vê.
local Players = game:GetService("Players")

local EffectParts = require(script.Parent.EffectParts)

local NAME = "EclipseFlashlight"
local CHECK_SECONDS = 0.5
local BODY_COLOR = Color3.fromRGB(60, 65, 80)
local LIGHT_COLOR = Color3.fromRGB(255, 240, 205)
local SHOULDER = CFrame.new(0.9, 1, -0.2)

local Flashlights = {}

local on = false

local function add(character: Model)
	local torso = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	if not torso or not torso:IsA("BasePart") or character:FindFirstChild(NAME) then
		return
	end
	local body = EffectParts.new(BODY_COLOR, Enum.Material.SmoothPlastic, character)
	body.Name = NAME
	body.Size = Vector3.new(0.5, 0.5, 1.2)
	body.CFrame = torso.CFrame * SHOULDER
	body.Massless = true
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = torso
	weld.Part1 = body
	weld.Parent = body
	body.Anchored = false
	local light = Instance.new("SpotLight")
	light.Face = Enum.NormalId.Front
	light.Color = LIGHT_COLOR
	light.Angle = 80
	light.Range = 60
	light.Brightness = 5
	light.Parent = body
end

function Flashlights.set(value: boolean)
	if on == value then
		return
	end
	on = value
	if not on then
		return -- o laço abaixo as tira
	end
	task.spawn(function()
		-- Repete para pegar quem entrou ou renasceu.
		while on do
			for _, player in Players:GetPlayers() do
				if player.Character then
					add(player.Character)
				end
			end
			task.wait(CHECK_SECONDS)
		end
		for _, player in Players:GetPlayers() do
			local light = player.Character and player.Character:FindFirstChild(NAME)
			if light then
				light:Destroy()
			end
		end
	end)
end

return Flashlights
