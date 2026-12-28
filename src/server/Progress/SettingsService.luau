--!strict
-- Único dono de volumes: as configurações de som que o jogador escolheu.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Contracts = require(script.Parent.Parent.Contracts)
local Types = require(Shared.Types)
local bindRemote = require(script.Parent.Parent.Base.bindRemote)
local readVolumes = require(script.Parent.Parent.Data.readVolumes)

local SettingsService = {}

local services: Contracts.Services

local function save(player: Player, volumes: any): Types.Result
	local data = services.DataService.get(player)
	if not data then
		return { ok = false, message = "Seu progresso ainda está carregando." }
	end
	data.volumes = readVolumes(volumes)
	return { ok = true }
end

function SettingsService.init(given: Contracts.Services)
	services = given
end

function SettingsService.start()
	bindRemote("SaveVolumes", save)
end

return SettingsService
