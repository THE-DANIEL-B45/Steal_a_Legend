--!strict
-- Desenha a pancada do Oni: faixas vermelhas onde vai pegar e a terra subindo do golpe até o fim.
-- Os acertos são do servidor.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local GuardianConfig = require(ReplicatedStorage.Shared.Config.GuardianConfig)
local EffectParts = require(script.Parent.EffectParts)

local config = GuardianConfig.quake
local RED = Color3.fromRGB(255, 50, 40)
local EARTH = Color3.fromRGB(110, 75, 50)
local STEP = 3 -- entre um pedaço de terra e o próximo
local HEIGHT = 5
local RISE_SECONDS = 0.45 -- sobe e desce
local CRACK_HEIGHT = 0.4 -- o que sobra no chão depois
local REST_SECONDS = 0.6 -- a rachadura fica, depois de tudo
local rng = Random.new()

type Trail = { direction: Vector3, length: number }
type Chunk = { part: Part, base: CFrame, at: number } -- `at`: distância do golpe

local QuakeView = {}

function QuakeView.show(targetId: number, strikesAt: number, origin: Vector3, trails: { Trail }, speed: number)
	local folder = EffectParts.chaseFolder("Quake", targetId)
	local strips: { Part } = {}
	local chunks: { Chunk } = {}
	local longest = 0
	for index, trail in trails do
		longest = math.max(longest, trail.length)
		local strip = EffectParts.new(RED, Enum.Material.Neon, folder)
		strip.Transparency = 0.5
		strip.CastShadow = false
		strips[index] = strip
		local facing = CFrame.lookAt(origin, origin + trail.direction)
		for at = STEP / 2, trail.length, STEP do
			local part = EffectParts.new(EARTH, Enum.Material.Slate, folder)
			part.Size = Vector3.new(config.width * rng:NextNumber(0.75, 1), HEIGHT, STEP * 0.9)
			part.Transparency = 1
			local tilt = CFrame.Angles(math.rad(rng:NextNumber(-20, 5)), math.rad(rng:NextNumber(-15, 15)), 0)
			table.insert(chunks, { part = part, base = facing * CFrame.new(0, 0, -at) * tilt, at = at })
		end
	end

	local endsAt = strikesAt + longest / speed + RISE_SECONDS + REST_SECONDS
	while folder.Parent and Workspace:GetServerTimeNow() < endsAt do
		local elapsed = Workspace:GetServerTimeNow() - strikesAt
		local front = math.max(elapsed, 0) * speed
		-- A faixa mostra só o que o rastro ainda vai percorrer.
		for index, trail in trails do
			local left = trail.length - front
			local strip = strips[index]
			strip.Transparency = if left > 0 then 0.5 else 1
			if left > 0 then
				strip.Size = Vector3.new(config.width, 0.2, left)
				local middle = origin + trail.direction * (front + left / 2) + Vector3.yAxis * 0.3
				strip.CFrame = CFrame.lookAt(middle, middle + trail.direction)
			end
		end
		for _, chunk in chunks do
			local age = elapsed - chunk.at / speed
			if age >= 0 then
				local shown = math.max(math.sin(math.min(age / RISE_SECONDS, 1) * math.pi) * HEIGHT, CRACK_HEIGHT)
				chunk.part.Transparency = 0
				chunk.part.CFrame = chunk.base + Vector3.yAxis * (shown - HEIGHT / 2)
			end
		end
		RunService.PreRender:Wait()
	end
	folder:Destroy()
end

return QuakeView
