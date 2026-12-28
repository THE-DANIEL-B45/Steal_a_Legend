--!strict
-- A lua gigante do Eclipse, na cena de abertura e até o evento acabar. É um desenho em uma tela no céu: assim a sombra é
-- recortada certinho pela borda dela. Fica parada durante a cena; depois acompanha a câmera, sempre para o lado do fundo do
-- corredor, como se fosse infinita. O recorte (CanvasGroup) só existe com a lua parada, porque pode piscar em movimento:
-- coberta, ela vira um círculo escuro com um contorno.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local EventSceneConfig = require(Shared:WaitForChild("Config"):WaitForChild("EventSceneConfig"))
local Types = require(Shared:WaitForChild("Types"))

local Life = require(script.Parent.Parent:WaitForChild("Life"):WaitForChild("Life"))
local EffectParts = require(script.Parent:WaitForChild("EffectParts"))

local CONFIG = EventSceneConfig.eclipse
local OFFSET = CONFIG.center - EventSceneConfig.eye -- da câmera até ela
local FADE_SECONDS = 1.5
local CANVAS = 1500 -- pixels da tela; a lua ocupa MOON deles, e o resto é brilho
local MOON = 600
local HALOS = 36
-- Posição (parte da lua) e tamanho das crateras.
local CRATERS = {
	Vector3.new(0.3, 0.32, 0.17),
	Vector3.new(0.62, 0.24, 0.1),
	Vector3.new(0.68, 0.6, 0.22),
	Vector3.new(0.4, 0.7, 0.12),
	Vector3.new(0.2, 0.56, 0.08),
	Vector3.new(0.48, 0.46, 0.07),
	Vector3.new(0.82, 0.4, 0.07),
	Vector3.new(0.52, 0.86, 0.08),
}

type Draw = (light: number, cover: number, ring: number) -> ()

local EclipseMoon = {}

local part: Part?
local drawMoon: Draw?
-- os.clock(): passa a seguir a câmera, no escuro do fim da cena, e depois desce um pouco.
local followsAt: number?
local lowersAt: number?

local function circle(parent: Instance, position: UDim2, pixels: number, color: Color3, className: string?): any
	local frame: any = Instance.new(className or "Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = position
	frame.Size = UDim2.fromOffset(pixels, pixels)
	frame.BackgroundColor3 = color
	frame.BorderSizePixel = 0
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = frame
	frame.Parent = parent
	return frame
end

-- `light`: 0 a 1, acesa. `cover`: 0 a 1, quanto a sombra andou. `ring`: 0 a 1, brilho do anel.
local function create(): (Part, Draw)
	local part = EffectParts.new(Color3.new(), Enum.Material.SmoothPlastic, Workspace)
	part.Name = "EclipseMoon"
	part.Transparency = 1
	part.CastShadow = false
	local width = CONFIG.width * CANVAS / MOON
	part.Size = Vector3.new(width, width, 1)
	part.CFrame = CFrame.lookAt(CONFIG.center, EventSceneConfig.eye)

	local surface = Instance.new("SurfaceGui")
	surface.Face = Enum.NormalId.Front
	surface.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	surface.CanvasSize = Vector2.new(CANVAS, CANVAS)
	surface.LightInfluence = 0
	surface.Brightness = 1.5
	surface.MaxDistance = 5000
	surface.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	local center = UDim2.fromScale(0.5, 0.5)
	local halos: { Frame } = {}
	for index = 1, HALOS do
		table.insert(halos, circle(surface, center, MOON * (1 + 1.4 * (index / HALOS) ^ 1.7), CONFIG.moonGlow))
	end
	local disc: CanvasGroup = circle(surface, center, MOON, CONFIG.moon, "CanvasGroup")
	disc.ZIndex = 2
	for _, crater in CRATERS do
		circle(disc, UDim2.fromScale(crater.X, crater.Y), crater.Z * MOON, CONFIG.crater)
	end
	local shadow = circle(disc, center, MOON * CONFIG.shadow, CONFIG.dark)
	shadow.ZIndex = 5
	local tint = circle(disc, center, MOON * 1.02, CONFIG.ring) -- no fim, a borda fica toda da cor do anel
	tint.ZIndex = 4
	local covered = circle(surface, center, MOON * CONFIG.shadow, CONFIG.dark)
	covered.ZIndex = 3
	covered.Visible = false
	local rim = Instance.new("UIStroke")
	rim.Thickness = MOON * (1 - CONFIG.shadow) / 2
	rim.Parent = covered
	surface.Parent = part

	return part, function(light, cover, ring)
		local total = cover >= 1
		disc.Visible, covered.Visible = not total, total
		covered.BackgroundTransparency, rim.Transparency = 1 - light, 1 - light
		rim.Color = CONFIG.moon:Lerp(CONFIG.ring, ring)
		disc.GroupTransparency = 1 - light
		tint.BackgroundTransparency = 1 - ring
		local away = (1 - cover) * MOON * 1.02
		shadow.Position = UDim2.new(0.5, away * 0.94, 0.5, -away * 0.34)
		-- O brilho em volta diminui com a lua e volta vermelho no eclipse total.
		local glow = light * math.max((1 - cover) ^ 0.6 * 0.75, ring)
		for index, halo in halos do
			halo.BackgroundColor3 = CONFIG.moonGlow:Lerp(CONFIG.ringGlow, ring)
			halo.BackgroundTransparency = 1 - 0.03 * glow * (1 - 0.6 * index / HALOS)
		end
	end
end

-- Cria a lua se ela ainda não existe. Mesmos valores de Draw.
function EclipseMoon.draw(light: number, cover: number, ring: number)
	if not drawMoon then
		part, drawMoon = create()
		RunService:BindToRenderStep("EclipseMoon", Enum.RenderPriority.Camera.Value + 2, function()
			if part and followsAt and os.clock() >= followsAt then
				local eye = Workspace.CurrentCamera.CFrame.Position
				local progress = if lowersAt then math.clamp((os.clock() - lowersAt) / CONFIG.lowerSeconds, 0, 1) else 0
				local offset = OFFSET:Lerp(CONFIG.playOffset, progress * progress * (3 - 2 * progress))
				part.CFrame = CFrame.lookAt(eye + offset, eye)
			end
		end)
	end
	(drawMoon :: Draw)(light, cover, ring)
end

function EclipseMoon.isShown(): boolean
	return part ~= nil
end

local function remove()
	local old, draw = part, drawMoon
	if not old or not draw then
		return
	end
	local startedAt = os.clock()
	while os.clock() - startedAt < FADE_SECONDS do
		draw(1 - (os.clock() - startedAt) / FADE_SECONDS, 1, 1)
		RunService.RenderStepped:Wait()
	end
	RunService:UnbindFromRenderStep("EclipseMoon")
	old:Destroy()
	part, drawMoon, followsAt, lowersAt = nil, nil, nil, nil
	Life.setSkyVisible(true)
end

-- Quem viu a cena já tem a lua coberta no céu; quem entrou depois a vê pronta.
function EclipseMoon.setEvent(status: Types.EventStatus)
	if status.id == "eclipse" and status.active then
		Life.setSkyVisible(false)
		local now = os.clock()
		followsAt = if part then now + EventSceneConfig.wallSeconds else now
		lowersAt = now + EventSceneConfig.wallSeconds + EventSceneConfig.returnSeconds
		EclipseMoon.draw(1, 1, 1)
	elseif not (status.id == "eclipse" and status.sceneAt) then
		task.spawn(remove)
	end
end

return EclipseMoon
