--!strict
-- Mostra, ao entrar, o dinheiro gerado com o jogador fora. Se ele fechar sem resgatar, o valor
-- continua guardado e a janela volta na próxima visita.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Format = require(Shared.Format)
local Formulas = require(Shared.Formulas)
local Types = require(Shared.Types)

local Kit = require(script.Parent.Kit)
local request = require(script.Parent.request)

local OfflinePopup = {}

local window: Kit.Window
local amountLabel: TextLabel
local termsLabel: TextLabel
local shown = false
local claiming = false

function OfflinePopup.start()
	window = Kit.window("Que bom ver você de novo!")
	Kit.text(window.body, "Enquanto você esteve fora, suas criaturas geraram:", Kit.textSize.normal)
	amountLabel = Kit.text(window.body, "", Kit.textSize.large)
	amountLabel.TextColor3 = Kit.colors.money
	termsLabel = Kit.text(window.body, "", Kit.textSize.small)
	Kit.button(window.body, "Resgatar", UDim2.new(1, 0, 0, 52), Kit.colors.buy, function()
		if claiming then
			return
		end
		claiming = true
		if request("ClaimOffline") then
			window.close()
		end
		claiming = false
	end)
end

function OfflinePopup.update(state: Types.PlayerState)
	if not shown and state.offlineMoney > 0 and state.tutorialStep == "done" then
		shown = true
		amountLabel.Text = `${Format.number(state.offlineMoney)}`
		local share, maxSeconds = Formulas.offlineTerms(state.passes.vip)
		termsLabel.Text = `{Format.percent(share)} da sua renda, por até {maxSeconds // 3600} horas.`
		window.open()
	end
end

return OfflinePopup
