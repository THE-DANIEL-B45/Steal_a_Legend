--!strict
-- Cada região é decorada em dois trechos: os enfeites dela são desenhados uma vez a partir da entrada e se repetem mais
-- adiante, como um azulejo. As posições dos enfeites (Config/Places) vão de z = 0 a z = -WorldConfig.decorLength; as que
-- caem nos dois trechos aparecem duas vezes. Vale para o penhasco (servidor) e para client/Life.
--
-- Em cada lugar, `cliff.seam` é o z da região em que um trecho acaba e o outro começa: escolha um ponto em que nenhum
-- enfeite grande fique cortado. `stretches` diz onde está o z de cada lista de enfeites: o nome do campo, a posição na
-- lista, "self" (o próprio número) ou uma função. O que não está em `stretches` não se repete. Um nome com ponto entra
-- em outra tabela: ["butterflies.groups"].
local WorldConfig = require("./Config/WorldConfig")

export type Place = string | number | ((item: any) -> number)

local Stretches = {}

Stretches.count = 2
local SHIFT = WorldConfig.regionLength - WorldConfig.decorLength

-- Quanto somar ao z dos enfeites do trecho.
function Stretches.getShift(stretch: number): number
	return if stretch == 1 then 0 else -SHIFT
end

function Stretches.has(stretch: number, seam: number, z: number): boolean
	return if stretch == 1 then z > seam else z - SHIFT <= seam
end

local function getZ(item: any, place: Place): number?
	if type(place) == "function" then
		return place(item)
	elseif type(item) == "number" then
		return item
	end
	local z = item[place]
	if type(z) == "table" then
		return nil -- é uma lista de enfeites
	end
	return if z == nil or type(z) == "number" then z else z.Z
end

-- Cópia de `config` só com os enfeites do trecho. Um enfeite único que não cabe nele vira nil.
function Stretches.pick(config: any, stretch: number): any
	local seam = config.cliff.seam
	local copy = table.clone(config)
	for path, place in config.stretches :: { [string]: Place } do
		local from, to = config, copy
		local names = string.split(path, ".")
		for index = 1, #names - 1 do
			local name = names[index]
			if to[name] == from[name] then
				to[name] = table.clone(from[name])
			end
			from, to = from[name], to[name]
		end
		local name = names[#names]
		local value = from[name]
		assert(value ~= nil, `enfeite sem definição: {path}`)
		local z = if type(place) == "function" then nil else getZ(value, place)
		if z then
			to[name] = if Stretches.has(stretch, seam, z) then value else nil
		else
			local kept = {}
			for _, item in value do
				if Stretches.has(stretch, seam, getZ(item, place) :: number) then
					table.insert(kept, item)
				end
			end
			to[name] = kept
		end
	end
	return copy
end

return Stretches
