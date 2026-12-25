--!strict
-- Diário: um prêmio por dia, em sequência.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local DailyConfig = require(Shared.Config.DailyConfig)
local Format = require(Shared.Format)
local Formulas = require(Shared.Formulas)

local PrizeWindow = require(script.Parent.PrizeWindow)

local Daily = {}

Daily.title = "Diário"

function Daily.create(): PrizeWindow.PrizeWindow
	return PrizeWindow.create({
		title = Daily.title,
		note = "Um prêmio por dia. Se faltar, você continua de onde parou.",
		remote = "ClaimDaily",
		prizes = DailyConfig.prizes,
		getName = function(index)
			return `Dia {index}`
		end,
		getKey = function(index)
			return index
		end,
		getStatus = function(state, index, now): PrizeWindow.Status
			local nextStep = state.daily.nextStep
			if index < nextStep then
				return { kind = "claimed" }
			elseif index > nextStep then
				return { kind = "locked", text = "Bloqueado" }
			elseif Formulas.canClaimDaily(state.daily, Formulas.dayNumber(now)) then
				return { kind = "ready" }
			end
			return { kind = "locked", text = `Volte em {Format.duration(Formulas.secondsToNextDay(now))}` }
		end,
	})
end

return Daily
