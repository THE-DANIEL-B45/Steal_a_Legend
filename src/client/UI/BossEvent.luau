--!strict
-- Telas do evento do chefe: contagem, inscrição, vida da Medusa e resultado.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local BossConfig = require(Shared.Config.BossConfig)
local Format = require(Shared.Format)
local Types = require(Shared.Types)

local Hud = require(script.Parent.Hud)
local Kit = require(script.Parent.Kit)
local Toast = require(script.Parent.Toast)
local request = require(script.Parent.request)

local EMOJI = "🐍"
local WARNINGS = {
	tail = "A cauda vem aí: pule quando ela passar!",
	gaze = "Olhar de pedra: esconda-se atrás de uma rocha!",
	snakes = "Serpentes! Use o estilingue: 2 tiros em cada.",
}

local BossEvent = { title = "Chefe" }

local window: Kit.Window
local statusLabel: TextLabel
local joinButton: TextButton
local resultWindow: Kit.Window
local resultLabel: TextLabel
local prizeLabel: TextLabel
local status: Types.BossStatus?
local fight: Types.BossFight?
local tutorialDone = false
local offered = false -- a janela já abriu sozinha nestas inscrições
local busy = false

local function offer()
	if status and status.phase == "signup" and tutorialDone and not offered then
		offered = true
		window.open()
	end
end

function BossEvent.start()
	window = Kit.window(BossConfig.name)
	statusLabel = Kit.text(window.body, "", Kit.textSize.normal)
	Kit.text(
		window.body,
		"Entre na arena com sua melhor criatura e um estilingue. Quanto mais vida o grupo tirar, maior o prêmio: "
			.. `dinheiro e Velocidade, e um Ovo {BossConfig.prizeEgg} se ela for derrotada.`,
		Kit.textSize.small
	)
	Kit.text(window.body, "Um ovo roubado na mão volta ao ninho quando a luta começa.", Kit.textSize.small)
	joinButton = Kit.button(window.body, "", UDim2.new(1, 0, 0, 52), Kit.colors.buy, function()
		if busy or not status or status.phase ~= "signup" then
			return
		end
		busy = true
		local wants = not status.joined
		if request("JoinBoss", wants) and wants then
			window.close()
			Toast.show("Inscrição feita! Você será levado à arena.")
		end
		busy = false
	end)

	resultWindow = Kit.window("Fim da luta")
	resultLabel = Kit.text(resultWindow.body, "", Kit.textSize.large)
	prizeLabel = Kit.text(resultWindow.body, "", Kit.textSize.normal)
	prizeLabel.TextColor3 = Kit.colors.money
	Kit.button(resultWindow.body, "Continuar", UDim2.new(1, 0, 0, 52), Kit.colors.buy, resultWindow.close)
end

BossEvent.open = function()
	window.open()
end

function BossEvent.update(state: Types.PlayerState)
	tutorialDone = state.tutorialStep == "done"
	offer()
end

function BossEvent.setStatus(new: Types.BossStatus)
	status = new
	if new.phase ~= "signup" then
		offered = false
	end
	if new.phase == "fight" then
		window.close()
	end
	offer()
	BossEvent.tick()
end

function BossEvent.setFight(new: Types.BossFight?)
	fight = new
	BossEvent.tick()
end

function BossEvent.showAttack(attack: Types.BossAttack)
	Toast.show(WARNINGS[attack.kind])
end

function BossEvent.showResult(result: Types.BossResult)
	resultLabel.Text = if result.won
		then `Vocês derrotaram a {BossConfig.name}!`
		else `O grupo tirou {Format.percent(math.floor(result.share * 100) / 100)} da vida dela.`
	prizeLabel.Text = if result.prize
		then `Você recebeu: {result.prize}`
		else `Sem prêmio: tirem pelo menos {Format.percent(1 / BossConfig.prizeSteps)} da vida.`
	resultWindow.open()
end

function BossEvent.tick()
	local now = Workspace:GetServerTimeNow()
	if fight then
		local left = Format.duration(math.max(0, fight.endsAt - now))
		local fraction = fight.health / fight.maxHealth
		-- Para cima: nunca mostra 0% com ela viva.
		local percent = Format.percent(math.ceil(fraction * 100) / 100)
		Hud.hideEvent()
		Hud.setBossHealth(fraction, `{BossConfig.name}: {percent} — {left}`)
		return
	end
	Hud.setBossHealth(nil, "")
	if not status then
		return
	end
	if status.phase == "idle" then
		-- O contador é de EventBanner.
		statusLabel.Text = "O próximo evento é outro. Veja qual no topo da tela."
		joinButton.Visible = false
		return
	end
	local left = Format.duration(math.max(0, status.startsAt - now))
	local signup = status.phase == "signup"
	local people = if status.count == 1 then "1 inscrito" else `{status.count} inscritos`
	if status.phase == "fight" then
		statusLabel.Text = "A luta já começou. Espere a próxima."
		Hud.setEvent(EMOJI, `{BossConfig.name}: luta em andamento`, false)
	elseif signup then
		statusLabel.Text = `A luta começa em {left}. {people}.`
		Hud.setEvent(EMOJI, `{BossConfig.name} em {left}: {if status.joined then "inscrito" else "inscreva-se!"}`, true)
	else
		statusLabel.Text = `Próxima luta em {left}. As inscrições abrem {BossConfig.signupSeconds // 60} minutos antes.`
		Hud.setEvent(EMOJI, `{BossConfig.name} começa em {left}`, false)
	end
	joinButton.Visible = signup
	joinButton.Text = if status.joined then "Cancelar inscrição" else "Participar"
	joinButton.BackgroundColor3 = if status.joined then Kit.colors.danger else Kit.colors.buy
end

return BossEvent
