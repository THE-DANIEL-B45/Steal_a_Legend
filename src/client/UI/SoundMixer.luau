--!strict
-- Os três volumes que o jogador escolhe nas configurações. Todo som do jogo entra em um dos grupos.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")

local SoundConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("SoundConfig"))

export type Kind = "music" | "effects" | "ambience"

local SoundMixer = {}

local function newGroup(name: string): SoundGroup
	local group = Instance.new("SoundGroup")
	group.Name = name
	group.Parent = SoundService
	return group
end

SoundMixer.groups = table.freeze({
	music = newGroup("Music"),
	effects = newGroup("Effects"),
	ambience = newGroup("Ambience"),
})

-- `volume`, de 0 a 1. A curva faz a metade da barra soar como a metade do volume.
function SoundMixer.set(kind: Kind, volume: number)
	SoundMixer.groups[kind].Volume = volume ^ SoundConfig.volumeCurve * SoundConfig.groupVolume[kind]
end

-- Sons que o jogo não cria, como os passos do personagem, contam como efeitos.
local function adopt(object: Instance)
	if object:IsA("Sound") and not object.SoundGroup then
		object.SoundGroup = SoundMixer.groups.effects
	end
end

function SoundMixer.start()
	Workspace.DescendantAdded:Connect(adopt)
	for _, object in Workspace:GetDescendants() do
		adopt(object)
	end
end

return SoundMixer
