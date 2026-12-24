--!strict
-- Lista de criaturas: renda de cada uma, ocupação dos slots e escolha do seguidor.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Format = require(Shared.Format)
local ItemText = require(Shared.ItemText)
local RegionConfig = require(Shared.Config.RegionConfig)
local Types = require(Shared.Types)

local Kit = require(script.Parent.Kit)
local listCreatures = require(script.Parent.listCreatures)
local request = require(script.Parent.request)

local Creatures = {}

local window: Kit.Window
local state: Types.PlayerState?
local drawn = "" -- o que está na tela; a renda chega a cada segundo e não deve refazer a lista

local function describe(current: Types.PlayerState, creatures: { Types.Creature }, usedSlots: number): string
	local parts = { tostring(current.followerId), tostring(current.slotCount), tostring(usedSlots) }
	for _, creature in creatures do
		table.insert(parts, `{creature.id}:{creature.slot}`)
	end
	return table.concat(parts, "|")
end

local function draw(force: boolean)
	local current = state
	if not current or not window.isOpen() then
		return
	end
	local creatures = listCreatures(current)
	local usedSlots = 0
	for _, item in current.items do
		if item.slot then
			usedSlots += 1
		end
	end
	local description = describe(current, creatures, usedSlots)
	if description == drawn and not force then
		return
	end
	drawn = description

	Kit.clear(window.body)
	Kit.text(
		window.body,
		`Slots: {usedSlots} de {current.slotCount} · Renda: ${Format.number(current.incomePerSecond)}/s`,
		Kit.textSize.normal
	)
	if #creatures == 0 then
		Kit.text(window.body, "Você ainda não tem criaturas. Roube um ovo e choque no seu templo!", Kit.textSize.normal)
		return
	end
	Kit.button(window.body, "Equipar melhores", UDim2.new(1, 0, 0, 48), Kit.colors.button, function()
		request("EquipBest")
	end)
	for _, creature in creatures do
		local following = current.followerId == creature.id
		local place = if following
			then "Seguindo você"
			elseif creature.slot then `No slot {creature.slot}`
			else "Na mochila, sem gerar renda"
		local move = string.gsub(tostring(RegionConfig[creature.regionId].moveMultiplier), "%.", ",")
		Kit.row(
			window.body,
			ItemText.title(creature),
			`{ItemText.details(creature)}\n{place} · movimento {move}x`,
			if creature.slot
				then {
					text = if following then "Parar" else "Seguir",
					color = if following then Kit.colors.danger else Kit.colors.button,
					onActivated = function()
						request("SetFollower", if following then nil else creature.id)
					end,
				}
				else nil
		)
	end
end

function Creatures.start()
	window = Kit.window("Criaturas")
end

function Creatures.open()
	window.open()
	draw(true)
end

function Creatures.update(newState: Types.PlayerState)
	state = newState
	draw(false)
end

return Creatures
