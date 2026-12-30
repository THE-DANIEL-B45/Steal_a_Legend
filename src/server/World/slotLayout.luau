--!strict
-- Onde fica cada slot aberto no chão do templo, nos eixos dele. Sem APIs do Roblox, para os testes.
-- `slots` são os lugares da artista, em pares, e `scale` é o tamanho do templo em relação ao modelo dela.
-- `side` afasta todos do meio, para o tapete ficar largo: dos lugares dela, só vale de que lado cada um está.
-- Os slots do passe não têm lugar próprio: ficam no fundo, e as fileiras se apertam entre a primeira e a
-- última. Se faltar espaço, crescem para os dois lados.
local STAGE_ONE_SHIFT = 2 -- no templo inicial, escapa das colunas caídas na entrada

local function slotLayout(
	artistSlots: { { number } },
	count: number,
	minSpacing: number,
	scale: number,
	side: number
): { { number } }
	local slots = {}
	for index, place in artistSlots do
		slots[index] = { math.sign(place[1]) * side, place[2] * scale, place[3] * scale }
	end
	if count <= #slots then
		return table.move(slots, 1, count, 1, {})
	end
	local rows = math.ceil(count / 2)
	local first, last = slots[1][3], slots[#slots][3]
	local spacing = math.max((last - first) / (rows - 1), minSpacing)
	local middle = (first + last) / 2 + (if #slots == 2 then STAGE_ONE_SHIFT else 0)
	local result = {}
	for index = 1, count do
		local row = math.ceil(index / 2) - 1
		local pair = slots[(index - 1) % 2 + 1]
		result[index] = { pair[1], pair[2], middle + (row - (rows - 1) / 2) * spacing }
	end
	return result
end

return slotLayout
