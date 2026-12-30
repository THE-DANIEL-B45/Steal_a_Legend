--!strict
-- Aura de raios das criaturas com `aura = "storm"` em CreatureMeshConfig: descargas em zigue-zague em volta do corpo
-- e estilhaços de luz por onde ela passa. É só visual; quem a chama é CreatureAnimator.
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local EffectParts = require(script.Parent:WaitForChild("EffectParts"))

-- Distâncias em studs, para a criatura no tamanho do templo. [TESTAR]
local BOLTS = 5
local JOINTS = 5 -- pedaços de cada raio
local BOLT_SECONDS = 0.16
local WAIT_MIN, WAIT_MAX = 0.08, 0.5
local INNER, OUTER = 1, 3.4 -- distância do meio do corpo em que o raio começa e termina
local JITTER = 0.55
local THICKNESS = 0.13
local HEIGHT = 0.5 -- do meio do corpo, em relação à altura
local MAX_DISTANCE = 90 -- da câmera
local TRAIL_SPACING = 1.4
local TRAIL_LIMIT = 8 -- mais que isso de uma vez é teleporte
local TRAIL_TWEEN = TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
local COLORS = { Color3.fromRGB(95, 200, 255), Color3.fromRGB(35, 120, 255), Color3.fromRGB(205, 240, 255) }

type Bolt = { parts: { Part }, points: { Vector3 }, from: number, untilTime: number }
export type Aura = { model: Model, folder: Folder, bolts: { Bolt }, height: number, trailAt: Vector3? }

local CreatureAura = {}

local random = Random.new()

function CreatureAura.create(model: Model): Aura
	local folder = Instance.new("Folder")
	folder.Name = "CreatureAura"
	folder.Parent = Workspace
	local bolts = table.create(BOLTS)
	for index = 1, BOLTS do
		local parts = table.create(JOINTS)
		for joint = 1, JOINTS do
			local part = EffectParts.new(COLORS[index % #COLORS + 1], Enum.Material.Neon, folder)
			part.CastShadow = false
			part.Transparency = 1
			parts[joint] = part
		end
		bolts[index] = { parts = parts, points = {}, from = os.clock() + random:NextNumber(0, WAIT_MAX), untilTime = 0 }
	end
	return { model = model, folder = folder, bolts = bolts, height = model:GetExtentsSize().Y, trailAt = nil }
end

function CreatureAura.destroy(aura: Aura)
	aura.folder:Destroy()
end

-- Do corpo para fora, com desvios no caminho.
local function newPoints(scale: number): { Vector3 }
	local direction = random:NextUnitVector() * Vector3.new(1, 0.7, 1)
	local turn = random:NextUnitVector() * 1.2
	local points = table.create(JOINTS + 1)
	for joint = 0, JOINTS do
		local progress = joint / JOINTS
		local at = direction * (INNER + (OUTER - INNER) * progress) + turn * progress
		points[joint + 1] = (at + random:NextUnitVector() * JITTER) * scale
	end
	return points
end

local function dropSpark(ground: Vector3, scale: number)
	local spark = EffectParts.new(COLORS[random:NextInteger(1, #COLORS)], Enum.Material.Neon, Workspace)
	spark.Name = "StormSpark"
	spark.CastShadow = false
	spark.Size = Vector3.new(0.16, random:NextNumber(0.9, 1.7), 0.16) * scale
	local offset = Vector3.new(random:NextNumber(-0.8, 0.8), 0.5, random:NextNumber(-0.8, 0.8)) * scale
	spark.CFrame = CFrame.new(ground + offset)
		* CFrame.Angles(random:NextNumber(-0.7, 0.7), random:NextNumber(0, math.pi), random:NextNumber(-0.7, 0.7))
	local tween = TweenService:Create(spark, TRAIL_TWEEN, {
		Size = Vector3.one * 0.04,
		CFrame = spark.CFrame + Vector3.yAxis * 1.2 * scale,
	})
	tween.Completed:Once(function()
		spark:Destroy()
	end)
	tween:Play()
end

local function hide(aura: Aura)
	for _, bolt in aura.bolts do
		if bolt.untilTime > 0 then
			bolt.untilTime = 0
			for _, part in bolt.parts do
				part.Transparency = 1
			end
		end
	end
end

function CreatureAura.update(aura: Aura, cameraPosition: Vector3)
	local feet = aura.model:GetPivot().Position
	if (feet - cameraPosition).Magnitude > MAX_DISTANCE then
		hide(aura)
		aura.trailAt = nil
		return
	end
	local scale = aura.model:GetScale()
	local now = os.clock()
	local center = feet + Vector3.yAxis * aura.height * HEIGHT
	local body = aura.model:FindFirstChild("Body")
	if body and body:IsA("BasePart") then
		center = body.Position -- acompanha o voo
	end
	for _, bolt in aura.bolts do
		if bolt.untilTime == 0 then
			if now < bolt.from then
				continue
			end
			bolt.points = newPoints(scale)
			bolt.untilTime = now + BOLT_SECONDS
		elseif now >= bolt.untilTime then
			bolt.untilTime = 0
			bolt.from = now + random:NextNumber(WAIT_MIN, WAIT_MAX)
			for _, part in bolt.parts do
				part.Transparency = 1
			end
			continue
		end
		local left = (bolt.untilTime - now) / BOLT_SECONDS
		for joint, part in bolt.parts do
			local from, to = center + bolt.points[joint], center + bolt.points[joint + 1]
			-- Afina até a ponta.
			local width = THICKNESS * scale * (1 - (joint - 1) / JOINTS * 0.7)
			part.Size = Vector3.new(width, width, (to - from).Magnitude + width * 0.5)
			part.CFrame = CFrame.lookAt((from + to) / 2, to)
			part.Transparency = 0.7 * (1 - left)
		end
	end

	local last = aura.trailAt
	local moved = if last then ((feet - last) * Vector3.new(1, 0, 1)).Magnitude else math.huge
	if moved >= TRAIL_SPACING * scale then
		aura.trailAt = feet
		if moved < TRAIL_LIMIT then
			dropSpark(feet, scale)
		end
	end
end

return CreatureAura
