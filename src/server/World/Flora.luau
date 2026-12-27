--!strict
-- Plantas e enfeites dos penhascos, montados com blocos. Nenhum colide.
local Flora = {}

type Colors = { leaves: { Color3 }, stone: Color3 }
type Builder = (parent: Instance, base: CFrame, size: number, colors: Colors, random: Random) -> ()

local TRUNK = Color3.fromRGB(112, 70, 42)
local SNOW = Color3.fromRGB(240, 247, 255)
local MARBLE = Color3.fromRGB(238, 230, 212)
local PETALS = {
	Color3.fromRGB(255, 255, 255),
	Color3.fromRGB(255, 214, 64),
	Color3.fromRGB(255, 128, 190),
	Color3.fromRGB(190, 120, 255),
}

-- `cframe` é o centro do bloco.
local function part(parent: Instance, size: Vector3, cframe: CFrame, color: Color3): Part
	local item = Instance.new("Part")
	item.Anchored = true
	item.CanCollide = false
	item.CanTouch = false
	item.CanQuery = false
	item.Size = size
	item.CFrame = cframe
	item.Color = color
	item.Material = Enum.Material.SmoothPlastic
	item.Parent = parent
	return item
end

local function pick(list: { Color3 }, random: Random): Color3
	return list[random:NextInteger(1, #list)]
end

local function tilt(random: Random, degrees: number): CFrame
	local limit = math.rad(degrees)
	return CFrame.Angles(random:NextNumber(-limit, limit), random:NextNumber(0, math.pi), random:NextNumber(-limit, limit))
end

local function pine(parent: Instance, base: CFrame, size: number, colors: Colors, random: Random, snowy: boolean)
	part(parent, Vector3.new(0.16, 0.4, 0.16) * size, base * CFrame.new(0, 0.15 * size, 0), TRUNK)
	local color = pick(colors.leaves, random)
	for layer = 0, 3 do
		local width = 0.78 - layer * 0.19
		local center = base * CFrame.new(0, (0.42 + layer * 0.27) * size, 0) * CFrame.Angles(0, layer * 0.35, 0)
		part(parent, Vector3.new(width, 0.28, width) * size, center, color:Lerp(Color3.new(1, 1, 1), layer * 0.05))
		if snowy then
			local snow = Vector3.new(width * 0.86, 0.08, width * 0.86) * size
			part(parent, snow, center * CFrame.new(0, 0.15 * size, 0), SNOW)
		end
	end
end

local builders: { [string]: Builder } = {
	round = function(parent, base, size, colors, random)
		part(parent, Vector3.new(0.17, 0.75, 0.17) * size, base * CFrame.new(0, 0.3 * size, 0), TRUNK)
		local color = pick(colors.leaves, random)
		part(parent, Vector3.new(0.85, 0.5, 0.85) * size, base * CFrame.new(0, 0.85 * size, 0) * tilt(random, 5), color)
		part(
			parent,
			Vector3.new(0.6, 0.4, 0.6) * size,
			base * CFrame.new(0.08 * size, 1.18 * size, 0) * tilt(random, 8),
			color:Lerp(Color3.new(1, 1, 1), 0.12)
		)
		for _ = 1, 2 do
			local angle = random:NextNumber(0, math.pi * 2)
			local offset = Vector3.new(math.cos(angle) * 0.42, random:NextNumber(0.65, 0.9), math.sin(angle) * 0.42)
			part(
				parent,
				Vector3.new(0.42, 0.34, 0.42) * size,
				base * CFrame.new(offset * size) * tilt(random, 8),
				color:Lerp(Color3.new(), 0.1)
			)
		end
	end,
	pine = function(parent, base, size, colors, random)
		pine(parent, base, size, colors, random, false)
	end,
	snowPine = function(parent, base, size, colors, random)
		pine(parent, base, size, colors, random, true)
	end,
	palm = function(parent, base, size, colors, random)
		local lean = base * CFrame.Angles(0, 0, random:NextNumber(-0.12, 0.12))
		part(parent, Vector3.new(0.13, 1.15, 0.13) * size, lean * CFrame.new(0, 0.52 * size, 0), TRUNK)
		local color = pick(colors.leaves, random)
		for leaf = 1, 6 do
			local cframe = lean
				* CFrame.new(0, 1.1 * size, 0)
				* CFrame.Angles(0, leaf * math.pi / 3, 0)
				* CFrame.Angles(math.rad(-22), 0, 0)
				* CFrame.new(0, 0, -0.32 * size)
			part(parent, Vector3.new(0.2, 0.06, 0.68) * size, cframe, color)
		end
	end,
	cactus = function(parent, base, size, colors, random)
		local color = pick(colors.leaves, random)
		part(parent, Vector3.new(0.22, 0.9, 0.22) * size, base * CFrame.new(0, 0.42 * size, 0), color)
		for _, side in { -1, 1 } do
			local height = random:NextNumber(0.35, 0.55)
			part(parent, Vector3.new(0.3, 0.14, 0.14) * size, base * CFrame.new(side * 0.2 * size, height * size, 0), color)
			part(
				parent,
				Vector3.new(0.14, 0.36, 0.14) * size,
				base * CFrame.new(side * 0.31 * size, (height + 0.14) * size, 0),
				color
			)
		end
	end,
	column = function(parent, base, size, _, random)
		local height = random:NextNumber(0.5, 1)
		part(parent, Vector3.new(0.42, 0.12, 0.42) * size, base * CFrame.new(0, 0.05 * size, 0), MARBLE)
		part(parent, Vector3.new(0.28, height, 0.28) * size, base * CFrame.new(0, height / 2 * size, 0), MARBLE)
		if height > 0.7 then
			part(parent, Vector3.new(0.44, 0.12, 0.44) * size, base * CFrame.new(0, height * size, 0), MARBLE)
		end
	end,
	spike = function(parent, base, size, colors, random)
		for index = 1, 3 do
			local height = 1.1 - index * 0.25
			local cframe = base
				* CFrame.new((index - 2) * 0.22 * size, 0, 0)
				* CFrame.Angles(0, index, (2 - index) * 0.2)
				* CFrame.new(0, height * 0.42 * size, 0)
			part(parent, Vector3.new(0.24, height, 0.24) * size, cframe, colors.stone:Lerp(Color3.new(1, 1, 1), random:NextNumber(0, 0.15)))
		end
	end,
	ember = function(parent, base, size, colors, random)
		for index = 1, 3 do
			local height = random:NextNumber(0.35, 0.7)
			local cframe = base
				* CFrame.new((index - 2) * 0.2 * size, 0, 0)
				* CFrame.Angles(0, index, (2 - index) * 0.35)
				* CFrame.new(0, height * 0.4 * size, 0)
			part(parent, Vector3.new(0.14, height, 0.14) * size, cframe, pick(colors.leaves, random)).Material =
				Enum.Material.Neon
		end
	end,
	coral = function(parent, base, size, colors, random)
		local color = pick(colors.leaves, random)
		for index = 1, 4 do
			local height = random:NextNumber(0.5, 0.95)
			local cframe = base
				* CFrame.Angles(0, index * math.pi / 2, 0)
				* CFrame.Angles(random:NextNumber(0.15, 0.45), 0, 0)
				* CFrame.new(0, height * 0.45 * size, 0)
			part(parent, Vector3.new(0.16, height, 0.16) * size, cframe, color)
			part(parent, Vector3.new(0.26, 0.16, 0.26) * size, cframe * CFrame.new(0, height / 2 * size, 0), color:Lerp(Color3.new(1, 1, 1), 0.25))
		end
	end,
	bush = function(parent, base, size, colors, random)
		local color = pick(colors.leaves, random)
		part(parent, Vector3.new(0.6, 0.42, 0.5) * size, base * CFrame.new(0, 0.16 * size, 0) * tilt(random, 6), color)
		part(
			parent,
			Vector3.new(0.4, 0.34, 0.4) * size,
			base * CFrame.new(0.32 * size, 0.12 * size, 0.04 * size) * tilt(random, 8),
			color:Lerp(Color3.new(1, 1, 1), 0.12)
		)
	end,
	flower = function(parent, base, size, colors, random)
		local petals = pick(PETALS, random)
		for index = 1, 3 do
			local height = random:NextNumber(0.25, 0.45)
			local spot = base * CFrame.new((index - 2) * 0.26 * size, 0, random:NextNumber(-0.1, 0.1) * size)
			part(parent, Vector3.new(0.05, height, 0.05) * size, spot * CFrame.new(0, height / 2 * size, 0), colors.leaves[1])
			part(parent, Vector3.new(0.18, 0.1, 0.18) * size, spot * CFrame.new(0, height * size, 0) * tilt(random, 15), petals)
		end
	end,
	mushroom = function(parent, base, size)
		part(parent, Vector3.new(0.14, 0.36, 0.14) * size, base * CFrame.new(0, 0.16 * size, 0), MARBLE)
		part(parent, Vector3.new(0.5, 0.16, 0.5) * size, base * CFrame.new(0, 0.4 * size, 0), Color3.fromRGB(226, 60, 62))
		part(parent, Vector3.new(0.3, 0.12, 0.3) * size, base * CFrame.new(0, 0.53 * size, 0), Color3.fromRGB(240, 84, 80))
	end,
	rock = function(parent, base, size, colors, random)
		part(parent, Vector3.new(0.55, 0.42, 0.45) * size, base * CFrame.new(0, 0.12 * size, 0) * tilt(random, 14), colors.stone)
		part(
			parent,
			Vector3.new(0.3, 0.26, 0.3) * size,
			base * CFrame.new(0.32 * size, 0.06 * size, 0) * tilt(random, 14),
			colors.stone:Lerp(Color3.new(), 0.12)
		)
	end,
}

-- Apoiado em `base`; `size` é a altura aproximada de uma árvore, em studs.
function Flora.build(kind: string, parent: Instance, base: CFrame, size: number, colors: Colors, random: Random)
	builders[kind](parent, base, size, colors, random)
end

return Flora
