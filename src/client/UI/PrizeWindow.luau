--!strict
-- Janela com uma lista de prêmios para resgatar. Usada pelas Recompensas e pelo Diário.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Formulas = require(Shared.Formulas)
local PrizeText = require(Shared.PrizeText)
local Types = require(Shared.Types)

local Hud = require(script.Parent.Hud)
local Kit = require(script.Parent.Kit)
local request = require(script.Parent.request)

-- "ready": pode resgatar. "claimed": já resgatado. "locked": `text` diz o que falta.
export type Status = { kind: "ready" | "claimed" | "locked", text: string? }

export type Options = {
	title: string, -- o mesmo do botão no HUD
	note: string,
	remote: string,
	prizes: { Types.Prize },
	getName: (index: number) -> string,
	getKey: (index: number) -> any, -- enviado ao servidor
	getStatus: (state: Types.PlayerState, index: number, now: number) -> Status,
}

export type PrizeWindow = {
	title: string,
	open: () -> (),
	update: (state: Types.PlayerState) -> (),
	tick: () -> (),
}

local PrizeWindow = {}

function PrizeWindow.create(options: Options): PrizeWindow
	local window = Kit.window(options.title)
	local rows: { { details: TextLabel, button: TextButton } } = {}
	local state: Types.PlayerState?
	local claiming = false

	Kit.text(window.body, options.note, Kit.textSize.small)
	for index in options.prizes do
		local details, buttons = Kit.row(window.body, options.getName(index), "", {
			{
				text = "",
				color = Kit.colors.disabled,
				onActivated = function()
					if not claiming then
						claiming = true
						request(options.remote, options.getKey(index))
						claiming = false
					end
				end,
			},
		})
		rows[index] = { details = details, button = buttons[1] }
	end

	local function draw()
		local current = state
		if not current then
			return
		end
		local now = Workspace:GetServerTimeNow()
		local inTutorial = current.tutorialStep ~= "done"
		local regionId = Formulas.farthestRegion(current.items)
		local ready = 0
		for index, row in rows do
			local status = options.getStatus(current, index, now)
			local canClaim = status.kind == "ready" and not inTutorial
			if canClaim then
				ready += 1
			end
			if window.isOpen() then
				row.details.Text = PrizeText.describe(
					options.prizes[index],
					current.incomePerSecond,
					current.velocidadePerSecond,
					regionId
				)
				row.button.Active = canClaim
				row.button.AutoButtonColor = canClaim
				row.button.BackgroundColor3 = if canClaim then Kit.colors.buy else Kit.colors.disabled
				row.button.Text = if status.kind == "claimed"
					then "Resgatado"
					elseif status.kind == "locked" then status.text or ""
					elseif inTutorial then "Termine o tutorial"
					else "Resgatar"
			end
		end
		Hud.setButtonCount(options.title, ready)
	end

	return {
		title = options.title,
		open = function()
			window.open()
			draw()
		end,
		update = function(newState: Types.PlayerState)
			state = newState
			draw()
		end,
		tick = draw,
	}
end

return PrizeWindow
