--!strict
-- Desenha os tentáculos do Kraken: círculo de aviso, subida, balanço e volta ao chão.
-- O servidor decide quem é preso.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local GuardianConfig = require(ReplicatedStorage.Shared.Config.GuardianConfig)
local EffectParts = require(script.Parent.EffectParts)

local config = GuardianConfig.tentacles
local SKIN = Color3.fromRGB(150, 60, 120)
local GRAB = Color3.fromRGB(235, 90, 150)
local SEGMENTS = 6
local MOVE_SECONDS = 0.25 -- para subir e para descer

type Tentacle = { segments: { Part }, mark: Part, leavesAt: number }

local TentacleView = {}

-- Pelo horário em que sobem, que identifica cada ataque.
local active: { [number]: { Tentacle } } = {}

local function pose(tentacle: Tentacle, spot: Vector3, now: number, risesAt: number, phase: number)
	local shown = math.clamp(math.min(now - risesAt, tentacle.leavesAt - now) / MOVE_SECONDS, 0, 1)
	local length = config.height / SEGMENTS
	local cframe = CFrame.new(spot - Vector3.yAxis * config.height * (1 - shown))
	for index, segment in tentacle.segments do
		-- Cada pedaço se inclina um pouco mais que o de baixo.
		cframe *= CFrame.Angles(math.sin(now * 4 + phase) * 0.12, 0, math.cos(now * 3 + phase) * 0.12)
		segment.CFrame = cframe * CFrame.new(0, length / 2, 0)
		cframe *= CFrame.new(0, length, 0)
	end
end

function TentacleView.show(risesAt: number, spots: { Vector3 })
	local folder = Instance.new("Folder")
	folder.Name = "Tentacles"
	folder.Parent = Workspace

	local tentacles: { Tentacle } = {}
	for index, spot in spots do
		local segments = {}
		for piece = 1, SEGMENTS do
			local width = config.width * (1 - (piece - 1) / SEGMENTS * 0.75)
			local segment = EffectParts.new(SKIN, Enum.Material.SmoothPlastic, folder)
			segment.Size = Vector3.new(width, config.height / SEGMENTS + 0.3, width)
			segments[piece] = segment
		end
		tentacles[index] = {
			segments = segments,
			mark = EffectParts.warning(spot, config.width, folder),
			leavesAt = risesAt + config.staySeconds,
		}
	end
	active[risesAt] = tentacles

	local remaining = true
	while remaining do
		local now = Workspace:GetServerTimeNow()
		remaining = false
		for index, tentacle in tentacles do
			remaining = remaining or now < tentacle.leavesAt
			tentacle.mark.Transparency = if now < risesAt then 0.4 else 1
			pose(tentacle, spots[index], now, risesAt, index)
		end
		RunService.PreRender:Wait()
	end
	active[risesAt] = nil
	folder:Destroy()
end

-- O tentáculo muda de cor e fica até soltar o jogador.
function TentacleView.grab(risesAt: number, index: number)
	local tentacle = active[risesAt] and active[risesAt][index]
	if tentacle then
		tentacle.leavesAt = Workspace:GetServerTimeNow() + config.holdSeconds
		for _, segment in tentacle.segments do
			segment.Color = GRAB
		end
	end
end

return TentacleView
