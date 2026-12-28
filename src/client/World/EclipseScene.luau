--!strict
-- Abertura do Eclipse (EventScene): uma lua gigante brilha sobre o corredor, a sombra passa na frente dela até sobrar um
-- anel fino, e o paredão cai. A lua é de EclipseMoon e fica até o fim do evento.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EventSceneConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("EventSceneConfig"))

local Cinema = require(script.Parent:WaitForChild("Cinema"))
local EclipseMoon = require(script.Parent:WaitForChild("EclipseMoon"))
local GameSounds = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("GameSounds"))
local Sky = require(script.Parent:WaitForChild("Sky"))

local CONFIG = EventSceneConfig.eclipse
local EclipseScene = {}

function EclipseScene.create(_folder: Instance): Cinema.Act
	EclipseMoon.draw(0, 0, 0)
	local cue = Cinema.newCues()
	local eye = EventSceneConfig.eye
	local toWall = CFrame.new(eye) * CFrame.Angles(math.rad(CONFIG.wallPitch), 0, 0)
	local toMoon = CFrame.lookAt(eye, CONFIG.center)
	local covered = CONFIG.covers[2]

	return {
		endColor = Color3.new(),
		update = function(now, length)
			Sky.setScene(EventSceneConfig.lights.eclipse, math.clamp(now / CONFIG.darkSeconds, 0, 1))
			cue(now, 0, "rumble", function()
				GameSounds.play("entranceRumble")
			end)
			local light = Cinema.progress(now, CONFIG.appears)
			local cover = math.clamp((now - CONFIG.covers[1]) / (covered - CONFIG.covers[1]), 0, 1)
			cover = 1 - (1 - cover) ^ 1.25 -- chega devagar ao centro
			local ring = Cinema.progress(now, { covered - 1, covered + 0.4 })
			if now > covered then
				ring *= 0.88 + 0.12 * math.sin((now - covered) * 7)
			end
			cue(now, covered, "covered", function()
				GameSounds.play("entranceRumble")
			end)

			local up = Cinema.progress(now, CONFIG.looksUp)
			local closer = Cinema.progress(now, { CONFIG.looksUp[1], covered + 0.6 })
			local view = toWall:Lerp(toMoon, up)
			local fieldOfView = CONFIG.fieldOfView + (CONFIG.closeFieldOfView - CONFIG.fieldOfView) * closer
			local shake = Cinema.progress(now, { covered - 3, length }) * 0.3
			if now >= length then
				-- "Bum": a câmera recua e mostra o paredão caindo sob o anel.
				local back = 1 - (1 - math.clamp((now - length) / 0.3, 0, 1)) ^ 3
				view = toMoon:Lerp(toWall, back)
				fieldOfView = CONFIG.closeFieldOfView + (CONFIG.fieldOfView - CONFIG.closeFieldOfView) * back
				ring, shake = 1, 0.3
			end
			cue(now, length, "boom", function()
				GameSounds.play("entranceStrike")
			end)
			EclipseMoon.draw(light, cover, ring)
			return view, fieldOfView, shake
		end,
	}
end

return EclipseScene
