--!strict
-- Penas que se soltam em leque num golpe e caem. É parte de outros efeitos, como o do grifo e o do pégaso.
local EffectParts = require(script.Parent.Parent:WaitForChild("EffectParts"))

export type Look = {
	at: number, -- segundos: o instante do golpe
	color: Color3,
	from: Vector3, -- na unidade do Blender
}

local FEATHERS = 8
local SECONDS = 0.5
-- Na unidade do Blender.
local SIZE = Vector3.new(0.09, 0.02, 0.26)
local SPEED = 2.2
local FALL = 2.4 -- por segundo ao quadrado

local FeatherBurst = {}

function FeatherBurst.create(look: Look, folder: Folder): { Part }
	local feathers = table.create(FEATHERS)
	for index = 1, FEATHERS do
		local part = EffectParts.new(look.color, Enum.Material.SmoothPlastic, folder)
		part.CastShadow = false
		part.Transparency = 1
		feathers[index] = part
	end
	return feathers
end

function FeatherBurst.update(feathers: { Part }, look: Look, origin: CFrame, unit: number, time: number)
	local elapsed = time - look.at
	for index, part in feathers do
		if elapsed < 0 or elapsed >= SECONDS then
			part.Transparency = 1
			continue
		end
		-- Em leque para os dois lados, umas mais altas que as outras.
		local angle = math.rad(-80 + 160 * (index - 1) / (FEATHERS - 1))
		local rise = 0.5 + 0.5 * (index % 3)
		local direction = Vector3.new(math.sin(angle), rise, -math.cos(angle) * 0.6)
		local at = look.from + direction * SPEED * elapsed - Vector3.yAxis * FALL * elapsed * elapsed
		part.Transparency = math.max(0, elapsed / SECONDS * 2 - 1)
		part.Size = SIZE * unit
		part.CFrame = origin
			* CFrame.new(at * unit)
			* CFrame.Angles(elapsed * 6 + index, angle, elapsed * 4 + index * 2)
	end
end

return FeatherBurst
