--!strict
-- Evento do chefe na tela: contagem, convite no topo, vida da Medusa e resultado.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local BossConfig = require(Shared.Config.BossConfig)
local Format = require(Shared.Format)
local Label = require(Shared.Label)
local Types = require(Shared.Types)

local Hud = require(script.Parent.Hud)
local HudKit = require(script.Parent:WaitForChild("HudKit"))
local Icons = require(script.Parent:WaitForChild("Icons"))
local Kit = require(script.Parent.Kit)
local StudUI = require(script.Parent:WaitForChild("StudUI"))
local Toast = require(script.Parent.Toast)
local Translate = require(script.Parent:WaitForChild("Translate"))
local request = require(script.Parent.request)

local EMOJI = "🐍"
local INVITE_SIZE = Vector2.new(620, 182)
local LATE_MIN_SCALE = 0.62
local WARNINGS = {
	tail = "Tail incoming: jump when it sweeps by!",
	gaze = "Stone gaze: hide behind a rock!",
	snakes = "Snakes! Use the slingshot: 2 shots each.",
}

local BossEvent = {}

local invite: HudKit.Card
local timeLabel: TextLabel
local lateHolder: Frame
local lateButton: ImageButton
local resultWindow: Kit.Window
local resultLabel: TextLabel
local prizeLabel: TextLabel
local status: Types.BossStatus?
local fight: Types.BossFight?
local tutorialDone = false
local answered = false -- o convite destas inscrições já saiu da tela
local invitedAt = 0
local busy = false

local function join(wants: boolean)
	if busy then
		return
	end
	busy = true
	if request("JoinBoss", wants) then
		answered = true
		Toast.show(if wants then "You're in! You'll be taken to the arena." else "Sign-up canceled.")
		BossEvent.tick()
	end
	busy = false
end

-- Mostra o convite ou, depois da resposta, o botão pequeno.
local function showSignup(left: string)
	local open = tutorialDone and status ~= nil and status.phase == "signup"
	local joined = status ~= nil and status.joined
	if open and invite.frame.Visible and os.clock() - invitedAt >= BossConfig.inviteSeconds then
		answered = true
	end
	local inviting = open and not answered and not joined
	if inviting and not invite.frame.Visible then
		invitedAt = os.clock()
	end
	invite.setVisible(inviting)
	timeLabel.Text = `The fight starts in {left}. Want to join?`

	lateHolder.Visible = open and not inviting
	local theme = if joined then "gray" else "green"
	if lateButton:GetAttribute("Theme") ~= theme then
		StudUI.Recolor(lateButton, theme)
	end
	StudUI.SetButtonText(lateButton, if joined then "Cancel sign-up" else `Fight Medusa: {left}`)
end

local function addButton(parent: Instance, text: string, theme: string, size: Vector2, x: number, y: number, action: () -> ())
	local button = StudUI.Button(parent, {
		Name = text,
		Text = text,
		Theme = theme,
		Size = size,
		TextSize = 30,
		Font = "Heavy",
		Position = UDim2.fromOffset(x, y),
	})
	button.Activated:Connect(action)
	HudKit.bounce(button, button)
	return button
end

local function createInvite()
	invite = HudKit.card("BossInvite", INVITE_SIZE, "violet")
	local panel = invite.panel
	panel.Active = true -- toques no convite não chegam ao jogo
	StudUI.Image(panel, Icons.boss, {
		Size = UDim2.fromOffset(136, 136),
		Position = UDim2.fromOffset(56, 70),
		Rotation = -10,
	})
	local function addLine(text: string, size: number, y: number, color: Color3?): TextLabel
		return StudUI.Text(panel, text, {
			TextSize = size,
			Size = UDim2.fromOffset(470, size + 4),
			Position = UDim2.fromOffset(134, y),
			AnchorPoint = Vector2.new(0, 0.5),
			AlignX = Enum.TextXAlignment.Left,
			Stroke = Color3.fromRGB(40, 0, 60),
			Color = color,
		})
	end
	addLine(BossConfig.name, 34, 30)
	timeLabel = addLine("", 21, 60)
	addLine(`Prize: money, Speed and {Label.egg(BossConfig.prizeEgg)}`, 19, 86, StudUI.Colors.Highlight)
	addButton(panel, "Join", "green", Vector2.new(250, 66), 259, 138, function()
		join(true)
	end)
	addButton(panel, "Decline", "red", Vector2.new(200, 66), 498, 138, function()
		answered = true
		BossEvent.tick()
	end)
	Hud.addToTop(invite.frame)

	-- Quem ajusta à tela é o suporte: a escala do botão é da animação de apertar.
	lateHolder = Instance.new("Frame")
	lateHolder.Name = "BossLate"
	lateHolder.BackgroundTransparency = 1
	lateHolder.Size = UDim2.fromOffset(330, 58)
	HudKit.scale(lateHolder, LATE_MIN_SCALE)
	lateButton = addButton(lateHolder, "Late", "green", Vector2.new(330, 58), 165, 29, function()
		if status then
			join(not status.joined)
		end
	end)
	lateHolder.Visible = false
	Hud.addToTop(lateHolder)
end

-- Depois de Hud.start, que tem o lugar do convite.
function BossEvent.start()
	createInvite()
	resultWindow = Kit.window("Fight over", { icon = Icons.boss, theme = "purple" })
	resultLabel = Kit.text(resultWindow.body, "", Kit.textSize.large)
	prizeLabel = Kit.text(resultWindow.body, "", Kit.textSize.normal)
	prizeLabel.TextColor3 = Kit.colors.money
	Kit.button(resultWindow.body, "Continue", UDim2.new(1, 0, 0, 52), Kit.colors.buy, resultWindow.close)
end

function BossEvent.update(state: Types.PlayerState)
	tutorialDone = state.tutorialStep == "done"
end

function BossEvent.setStatus(new: Types.BossStatus)
	status = new
	if new.phase ~= "signup" then
		answered = false
	end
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
		then `You defeated the {BossConfig.name}!`
		else `Your group took {Format.percent(math.floor(result.share * 100) / 100)} of its health.`
	Translate.set(
		prizeLabel,
		if result.prize
			then `You received: {result.prize}`
			else `No prize: take at least {Format.percent(1 / BossConfig.prizeSteps)} of its health.`
	)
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
	local left = Format.duration(math.max(0, status.startsAt - now))
	showSignup(left)
	if status.phase == "idle" then
		return -- o contador é de EventBanner
	elseif status.phase == "fight" then
		Hud.setEvent(EMOJI, `{BossConfig.name}: fight in progress`, false)
	elseif status.joined then
		Hud.setEvent(EMOJI, `{BossConfig.name} in {left}: you're signed up`, true)
	else
		Hud.setEvent(EMOJI, `{BossConfig.name} starts in {left}`, status.phase == "signup")
	end
end

return BossEvent
