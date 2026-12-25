--!strict
-- Informações sempre visíveis e botões que abrem as janelas.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local NightConfig = require(Shared.Config.NightConfig)
local RegionConfig = require(Shared.Config.RegionConfig)
local Types = require(Shared.Types)

local Format = require(ReplicatedStorage.Shared.Format)
local Kit = require(script.Parent.Kit)

local BUTTON_SIZE = UDim2.fromOffset(120, 52)

local Hud = {}

local moneyLabel: TextLabel
local pendingLabel: TextLabel
local incomeLabel: TextLabel
local velocidadeLabel: TextLabel
local chaseLabel: TextLabel
local nightLabel: TextLabel
local objectiveLabel: TextLabel
local menuButtons: { [string]: TextButton } = {}
local nightChangesAt: number?
local isNight = false

function Hud.start(menu: { { text: string, open: () -> () } })
	local screen = Kit.screen("Hud", 0)

	local stats = Kit.panel(screen, UDim2.fromOffset(190, 0))
	stats.Name = "Stats"
	stats.AutomaticSize = Enum.AutomaticSize.Y
	stats.Position = UDim2.fromOffset(Kit.gap, Kit.gap)
	Kit.pad(stats, Kit.gap)
	Kit.stack(stats, 2)
	moneyLabel = Kit.text(stats, "$0", Kit.textSize.large)
	moneyLabel.TextColor3 = Kit.colors.money
	pendingLabel = Kit.text(stats, "", Kit.textSize.small)
	incomeLabel = Kit.text(stats, "", Kit.textSize.small)
	velocidadeLabel = Kit.text(stats, "", Kit.textSize.small)
	for _, label in { moneyLabel, pendingLabel, incomeLabel, velocidadeLabel } do
		label.TextXAlignment = Enum.TextXAlignment.Left
	end

	-- À direita do painel, para não ficar em cima dele em telas estreitas.
	local alerts = Instance.new("Frame")
	alerts.Name = "Alerts"
	alerts.BackgroundTransparency = 1
	alerts.AnchorPoint = Vector2.new(0.5, 0)
	alerts.Position = UDim2.new(0.5, 95 + Kit.gap / 2, 0, Kit.gap)
	alerts.Size = UDim2.new(1, -(190 + Kit.gap * 3), 0, 0)
	alerts.AutomaticSize = Enum.AutomaticSize.Y
	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = Vector2.new(320, math.huge)
	limit.Parent = alerts
	Kit.stack(alerts, 4)
	alerts.Parent = screen
	nightLabel = Kit.banner(alerts, "", Kit.colors.panel)
	nightLabel.Visible = false
	chaseLabel = Kit.banner(alerts, "", Kit.colors.danger)
	chaseLabel.Visible = false
	objectiveLabel = Kit.banner(alerts, "", Kit.colors.button)
	objectiveLabel.Visible = false

	-- Um pouco acima do meio, para sobrar espaço para o botão de pular.
	local buttons = Instance.new("Frame")
	buttons.Name = "Buttons"
	buttons.BackgroundTransparency = 1
	buttons.AnchorPoint = Vector2.new(1, 0.5)
	buttons.Position = UDim2.new(1, -Kit.gap, 0.5, -10)
	buttons.Size = UDim2.fromOffset(120, 0)
	buttons.AutomaticSize = Enum.AutomaticSize.Y
	Kit.stack(buttons, Kit.gap)
	buttons.Parent = screen
	for _, entry in menu do
		menuButtons[entry.text] = Kit.button(buttons, entry.text, BUTTON_SIZE, Kit.colors.button, entry.open)
	end
end

function Hud.update(state: Types.PlayerState)
	moneyLabel.Text = `${Format.number(state.money)}`
	pendingLabel.Text = `A coletar: ${Format.number(math.floor(state.pendingMoney))}`
	incomeLabel.Text = `Renda: ${Format.number(state.incomePerSecond)}/s`
	velocidadeLabel.Text = `Velocidade: {Format.number(state.velocidade)}`
end

function Hud.setChase(regionId: number?)
	chaseLabel.Visible = regionId ~= nil
	if regionId then
		chaseLabel.Text = `{RegionConfig[regionId].guardian} está atrás de você!`
	end
end

-- Destaca um botão do menu com quantos prêmios esperam nele.
function Hud.setButtonCount(text: string, count: number)
	local button = menuButtons[text]
	button.Text = if count > 0 then `{text} ({count})` else text
	button.BackgroundColor3 = if count > 0 then Kit.colors.bonus else Kit.colors.button
end

-- Passo do tutorial; nil esconde.
function Hud.setObjective(text: string?)
	objectiveLabel.Visible = text ~= nil
	objectiveLabel.Text = text or ""
end

function Hud.setNight(night: boolean, changesAt: number)
	isNight = night
	nightChangesAt = changesAt
	nightLabel.Visible = true
	Hud.tick()
end

function Hud.tick()
	if nightChangesAt then
		local seconds = nightChangesAt - Workspace:GetServerTimeNow()
		local left = Format.duration(seconds)
		local warning = not isNight and seconds <= NightConfig.warningSeconds
		nightLabel.BackgroundColor3 = if warning then Kit.colors.bonus else Kit.colors.panel
		nightLabel.Text = if isNight
			then `Noite: o corredor reabre em {left}`
			elseif warning then `A noite cai em {left}! Volte com seu ovo.`
			else `Noite em {left}`
	end
end

return Hud
