--!strict
-- Onde fica cada slot aberto no chão do templo, nos eixos dele. Sem APIs do Roblox, para os testes.
-- `slots` são os lugares da artista, em pares. Os slots do passe não têm lugar próprio: as fileiras se
-- apertam entre a primeira e a última e, se faltar espaço, crescem para os dois lados.
local STAGE_ONE_SHIFT = 2 -- no templo inicial, escapa das colunas caídas na entrada

local function slotLayout(slots: { { number } }, count: number, minSpacing: number): { { number } }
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
		local side = slots[(index - 1) % 2 + 1]
		result[index] = { side[1], side[2], middle + (row - (rows - 1) / 2) * spacing }
	end
	return result
end

return slotLayout
