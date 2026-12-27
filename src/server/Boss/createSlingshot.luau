--!strict
-- Tool do estilingue, só durante a luta. O cliente o reconhece pelo atributo IsSlingshot.
-- De ouro e mármore, com um elástico de energia; a esfera "Orb" é de onde o tiro sai no desenho.
local ToolParts = require(script.Parent.Parent.World.ToolParts)

local colors = ToolParts.colors

-- Peça comprida de `from` até `to`.
local function between(from: Vector3, to: Vector3): (CFrame, number)
	return CFrame.lookAt(from:Lerp(to, 0.5), to), (to - from).Magnitude
end

local function createSlingshot(): Tool
	local tool = Instance.new("Tool")
	tool.Name = "Estilingue"
	tool.ToolTip = "Segure para atirar sem parar"
	tool.CanBeDropped = false
	tool.ManualActivationOnly = true
	tool:SetAttribute("IsSlingshot", true)

	local add = ToolParts.builder(tool)
	add("Handle", Vector3.new(0.4, 1.5, 0.4), CFrame.identity, colors.leather)
	for _, y in { -0.55, 0, 0.55 } do
		ToolParts.disc(add, "Ring", 0.1, 0.6, y, colors.gold)
	end
	add("Pommel", Vector3.one * 0.5, CFrame.new(0, -0.95, 0) * CFrame.Angles(math.pi / 4, 0, math.pi / 4), colors.gold)
	add("Heart", Vector3.new(0.75, 0.75, 0.5), CFrame.new(0, 1, 0) * CFrame.Angles(0, 0, math.pi / 4), colors.gold)
	add("HeartGem", Vector3.new(0.4, 0.4, 0.6), CFrame.new(0, 1, 0) * CFrame.Angles(0, 0, math.pi / 4), colors.energy, { neon = true })
	ToolParts.wings(add, 0.95, 0.9)

	local pouch = Vector3.new(0, 2.35, 0.75)
	for _, side in { -1, 1 } do
		local elbow = Vector3.new(side * 0.85, 1.75, 0)
		local top = Vector3.new(side * 0.8, 2.6, 0)
		local at, length = between(Vector3.new(side * 0.2, 1.15, 0), elbow)
		add("Arm", Vector3.new(0.34, 0.34, length + 0.15), at, colors.marble)
		at, length = between(elbow, top)
		add("Arm", Vector3.new(0.32, 0.32, length + 0.2), at, colors.marble)
		add("Elbow", Vector3.one * 0.46, CFrame.new(elbow) * CFrame.Angles(math.pi / 4, 0, math.pi / 4), colors.gold)
		add("Tip", Vector3.new(0.46, 0.2, 0.46), CFrame.new(top), colors.gold)
		add("TipGem", Vector3.one * 0.34, CFrame.new(top + Vector3.yAxis * 0.32) * CFrame.Angles(math.pi / 4, 0, math.pi / 4), colors.energy, { neon = true })
		at, length = between(top, pouch)
		add("Band", Vector3.new(0.1, 0.1, length), at, colors.halo, { neon = true })
	end
	local orb = add("Orb", Vector3.one * 0.5, CFrame.new(pouch), colors.energy, { shape = Enum.PartType.Ball, neon = true })
	ToolParts.glow(ToolParts.attachment(orb, "Glow", Vector3.zero), colors.energy, 10)
	return tool
end

return createSlingshot
