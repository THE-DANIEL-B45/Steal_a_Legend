--!strict
-- Recompensas por tempo jogado no dia.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Format = require(Shared.Format)
local Formulas = require(Shared.Formulas)
local PlaytimeConfig = require(Shared.Config.PlaytimeConfig)
local Types = require(Shared.Types)

local PrizeWindow = require(script.Parent.PrizeWindow)

local Playtime = {}

Playtime.title = "Recompensas"

function Playtime.create(): PrizeWindow.PrizeWindow
	return PrizeWindow.create({
		title = Playtime.title,
		note = "Jogue para liberar. Resgate no mesmo dia: recomeçam à meia-noite (horário de Brasília).",
		remote = "ClaimPlaytime",
		prizes = PlaytimeConfig.prizes :: { Types.Prize },
		getName = function(index)
			return `{PlaytimeConfig.prizes[index].minutes} min de jogo`
		end,
		getKey = function(index)
			return PlaytimeConfig.prizes[index].minutes
		end,
		getStatus = function(state, index, now): PrizeWindow.Status
			local minutes = PlaytimeConfig.prizes[index].minutes
			local played = if state.playtimeStartedAt then now - state.playtimeStartedAt else 0
			if state.playtime.claimed[tostring(minutes)] then
				return { kind = "claimed" }
			elseif Formulas.canClaimPlaytime(state.playtime, minutes, played) then
				return { kind = "ready" }
			end
			return { kind = "locked", text = Format.duration(minutes * 60 - played) }
		end,
	})
end

return Playtime
