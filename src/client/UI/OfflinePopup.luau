--!strict
-- Mostra, ao entrar, o dinheiro gerado com o jogador fora. Se ele fechar sem resgatar, o valor
-- continua guardado e a janela volta na próxima visita.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Format = require(Shared.Format)
local Formulas = require(Shared.Formulas)
local Types = require(Shared.Types)

local Entrance = require(script.Parent.Parent:WaitForChild("World"):WaitForChild("Entrance"))
local Icons = require(script.Parent:WaitForChild("Icons"))
local Kit = require(script.Parent.Kit)
local MenuKit = require(script.Parent:WaitForChild("MenuKit"))
local request = require(script.Parent.request)

local SIZE = Vector2.new(520, 460)

local OfflinePopup = {}

local window: Kit.Window
local amountLabel: TextLabel
local termsLabel: TextLabel
local counted = false -- o servidor já disse se há o que resgatar
local done = false
local waiting: { () -> () } = {}
local claiming = false

local function finish()
	if not done then
		done = true
		for _, callback in waiting do
			task.defer(callback) -- depois que a janela terminar de fechar
		end
	end
end

-- Chama `callback` quando esta janela já foi fechada, ou se ela não vai abrir nesta visita.
function OfflinePopup.whenDone(callback: () -> ())
	if done then
		callback()
	else
		table.insert(waiting, callback)
	end
end

function OfflinePopup.start()
	window = Kit.window("Welcome back!", {
		maxSize = SIZE,
		icon = Icons.money,
		theme = "green",
		drawn = true,
		onClose = finish,
	})
	local card = MenuKit.plate(window.body, {
		size = Vector2.new(SIZE.X - 32, 260),
		at = Vector2.new(16, 12),
		theme = "gold",
		rays = true,
	})
	local center = (SIZE.X - 32) / 2
	MenuKit.sparkles(card, Vector2.new(center, 80), 90)
	MenuKit.image(card, Icons.money, { size = Vector2.new(140, 140), at = Vector2.new(center - 70, 6) })
	amountLabel = MenuKit.text(card, "", {
		size = Vector2.new(SIZE.X - 60, 72),
		at = Vector2.new(14, 142),
		max = 64,
		color = MenuKit.colors.money,
	})
	termsLabel = MenuKit.text(card, "", { size = Vector2.new(SIZE.X - 60, 32), at = Vector2.new(14, 216), max = 24 })
	MenuKit.button(window.body, {
		size = Vector2.new(SIZE.X - 32, 72),
		at = Vector2.new(16, 286),
		theme = "green",
		text = "CLAIM!",
		max = 38,
		onActivated = function()
			if claiming then
				return
			end
			claiming = true
			if request("ClaimOffline") then
				window.close()
			end
			claiming = false
		end,
	})
end

function OfflinePopup.update(state: Types.PlayerState)
	if counted or not Players.LocalPlayer:GetAttribute("OfflineCounted") then
		return
	end
	counted = true
	if state.offlineMoney > 0 and state.tutorialStep == "done" then
		amountLabel.Text = `+${Format.number(state.offlineMoney)}`
		local share, maxSeconds = Formulas.offlineTerms(state.passes.vip)
		termsLabel.Text = `{Format.percent(share)} of your income, for up to {maxSeconds // 3600} h away`
		Entrance.whenDone(window.open)
	else
		finish()
	end
end

return OfflinePopup
