--!strict
-- Tool do bastão. Cada rebirth dá um novo, do de madeira ao divino: o mesmo formato, cada vez mais enfeitado.
-- O cliente reconhece pelo atributo IsBat e pede o golpe ao servidor. client/World/BatEffects desenha o golpe
-- e o acerto quando os atributos SwungAt e HitAt mudam, nas cores do rastro.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CombatConfig = require(ReplicatedStorage.Shared.Config.CombatConfig)
local ToolParts = require(script.Parent.Parent.World.ToolParts)

local colors = ToolParts.colors
local rgb = Color3.fromRGB
local HALO_PIECES = 10

type Look = {
	grip: Color3,
	club: Color3,
	metal: Color3, -- anéis, guarda e ponta
	gem: Color3?, -- pedra do punho e runas
	shine: boolean?, -- pedras acesas
	crown: boolean?,
	divine: boolean?, -- asas e auréola
	sparkles: number?, -- por segundo
	trail: { Color3 }, -- do começo ao fim do golpe
}

-- Na ordem de CombatConfig.bats.
local LOOKS: { Look } = {
	{
		grip = rgb(85, 55, 38),
		club = rgb(190, 130, 75),
		metal = rgb(120, 78, 45),
		trail = { rgb(255, 245, 225), rgb(215, 175, 125) },
	},
	{
		grip = rgb(50, 58, 78),
		club = rgb(165, 178, 202),
		metal = rgb(100, 112, 140),
		gem = rgb(75, 130, 235),
		trail = { rgb(255, 255, 255), rgb(150, 190, 255) },
	},
	{
		grip = rgb(110, 25, 35),
		club = rgb(255, 195, 50),
		metal = rgb(205, 120, 20),
		gem = rgb(255, 45, 60),
		shine = true,
		crown = true,
		sparkles = 3,
		trail = { rgb(255, 215, 90), rgb(255, 110, 50) },
	},
	{
		grip = colors.leather,
		club = colors.marble,
		metal = colors.gold,
		gem = colors.energy,
		shine = true,
		crown = true,
		divine = true,
		sparkles = 7,
		trail = { colors.halo, colors.energy },
	},
}

-- `level`: posição em CombatConfig.bats.
local function createBat(level: number): Tool
	local look = LOOKS[level]
	local tool = Instance.new("Tool")
	tool.Name = CombatConfig.bats[level].name
	tool.ToolTip = "Clique: bate. Botão direito: defende. Só no corredor"
	tool.CanBeDropped = false
	tool:SetAttribute("IsBat", true)
	tool:SetAttribute("Cooldown", CombatConfig.bats[level].cooldownSeconds) -- client/UI/BatBar

	local add = ToolParts.builder(tool)
	local handle = add("Handle", Vector3.new(0.34, 1.7, 0.34), CFrame.new(0, -1.3, 0), look.grip)
	local diamond = CFrame.Angles(math.pi / 4, 0, math.pi / 4)
	local gemOptions = { neon = look.shine }
	-- Punho
	for _, y in { -1.85, -1.4, -0.95 } do
		ToolParts.disc(add, "Ring", 0.1, 0.52, y, look.metal)
	end
	add("Pommel", Vector3.one * 0.5, CFrame.new(0, -2.3, 0) * diamond, look.metal)
	ToolParts.disc(add, "Guard", 0.24, 0.8, -0.42, look.metal)
	-- Clava, que engrossa até a ponta
	ToolParts.disc(add, "Club", 0.8, 0.62, 0.1, look.club)
	ToolParts.disc(add, "Band", 0.14, 0.82, 0.52, look.metal)
	ToolParts.disc(add, "Club", 0.8, 0.8, 0.95, look.club)
	ToolParts.disc(add, "Band", 0.14, 1, 1.38, look.metal)
	ToolParts.disc(add, "Club", 0.7, 0.98, 1.78, look.club)
	ToolParts.disc(add, "Cap", 0.22, 1.12, 2.2, look.metal)
	if look.gem then
		add("PommelGem", Vector3.one * 0.26, CFrame.new(0, -2.62, 0) * diamond, look.gem, gemOptions)
		ToolParts.disc(add, "Core", 0.12, 0.8, 2.36, look.gem, look.shine)
	end
	for turn = 0, 3 do
		local side = CFrame.Angles(0, turn * math.pi / 2, 0)
		local tilt = CFrame.Angles(0, 0, math.pi / 4)
		if look.gem then
			add("Rune", Vector3.new(0.3, 0.3, 0.12), side * CFrame.new(0, 0.95, -0.4) * tilt, look.gem, gemOptions)
			add("Rune", Vector3.new(0.36, 0.36, 0.12), side * CFrame.new(0, 1.78, -0.48) * tilt, look.gem, gemOptions)
		end
		if look.crown then
			local at = side * CFrame.new(0, 2.5, -0.46) * CFrame.Angles(math.rad(18), 0, 0)
			add("Spike", Vector3.new(0.2, 0.55, 0.2), at, look.metal)
		end
	end
	if look.divine then
		ToolParts.wings(add, -0.12, 1)
		for index = 1, HALO_PIECES do
			local turn = CFrame.Angles(0, index / HALO_PIECES * 2 * math.pi, 0)
			local at = CFrame.new(0, 3, 0) * turn * CFrame.new(0, 0, -0.62)
			add("Halo", Vector3.new(0.42, 0.11, 0.11), at, colors.halo, { neon = true })
		end
	end

	local tip = ToolParts.attachment(handle, "Tip", Vector3.new(0, 4.1, 0))
	local base = ToolParts.attachment(handle, "Base", Vector3.new(0, 1.2, 0))
	if look.sparkles then
		ToolParts.glow(tip, look.trail[1], look.sparkles)
	end
	local trail = Instance.new("Trail")
	trail.Name = "SwingTrail"
	trail.Attachment0 = base
	trail.Attachment1 = tip
	trail.Color = ColorSequence.new(look.trail[1], look.trail[2])
	trail.LightEmission = if look.shine then 1 else 0.4
	trail.Transparency = NumberSequence.new(0.6, 1)
	trail.Lifetime = 0.16
	trail.MinLength = 0 -- os golpes são rápidos: sem isto, o rastro sai em quinas
	trail.FaceCamera = false
	trail.Enabled = false
	trail.Parent = handle
	-- Segura pelo punho.
	tool.Grip = CFrame.new(0, -0.15, 0)
	return tool
end

return createBat
