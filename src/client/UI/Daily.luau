--!strict
-- Diário: um prêmio por dia, em sequência.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local DailyConfig = require(Shared.Config.DailyConfig)
local Format = require(Shared.Format)
local Formulas = require(Shared.Formulas)

local Icons = require(script.Parent:WaitForChild("Icons"))
local PrizeWindow = require(script.Parent.PrizeWindow)

local Daily = {}

Daily.title = "Daily"

function Daily.create(): PrizeWindow.PrizeWindow
	return PrizeWindow.create({
		title = Daily.title,
		icon = Icons.daily,
		theme = "blue",
		note = function()
			return "Missed a day? Keep going from here!"
		end,
		remote = "ClaimDaily",
		prizes = DailyConfig.prizes,
		getName = function(index)
			return `Day {index}`
		end,
		getKey = function(index)
			return index
		end,
		getStatus = function(state, index, now): PrizeWindow.Status
			local nextStep = state.daily.nextStep
			if index < nextStep then
				return { kind = "claimed" }
			elseif index > nextStep then
				return { kind = "locked", text = nil }
			elseif Formulas.canClaimDaily(state.daily, Formulas.dayNumber(now)) then
				return { kind = "ready" }
			end
			return { kind = "locked", text = `{Format.duration(Formulas.secondsToNextDay(now))}` }
		end,
	})
end

return Daily
