--!strict
-- Vida nas janelas: letras em onda com cores correndo, brilho atrás de uma foto, reflexo passando, balanço e flutuação.
-- Um laço só move tudo, e apenas o que está na tela: por isso cabe usar muito, mesmo no celular.
local RunService = game:GetService("RunService")

local MenuKit = require(script.Parent:WaitForChild("MenuKit"))
local StudUI = require(script.Parent:WaitForChild("StudUI"))
local Translate = require(script.Parent:WaitForChild("Translate"))

local rgb = Color3.fromRGB
local WHITE = Color3.new(1, 1, 1)
local VISIBLE_CHECK_SECONDS = 0.2
local LETTER_WIDTH, SPACE_WIDTH = 0.68, 0.28 -- em relação ao tamanho da letra
local WAVE_PIXELS = 0.07 -- altura da onda, em relação ao tamanho da letra
local JOINED = "[\216-\219\224]" -- primeiro byte das letras árabes, hindis e tailandesas em UTF-8
local GLOW_RINGS = 14 -- muitos e fracos, para não se ver o degrau

export type WaveOptions = MenuKit.Place & {
	max: number, -- tamanho da letra; diminui para caber
	colors: { Color3 }, -- correm pelas letras, em círculo
	align: Enum.HorizontalAlignment?,
	still: boolean?, -- só as cores se mexem
}
type Moving = { draw: (now: number) -> (), visible: boolean }

local MenuFx = {}

-- De cima para baixo, para MenuKit.text.
MenuFx.text = table.freeze({
	gold = { rgb(255, 255, 175), rgb(255, 196, 35) },
	lime = { rgb(246, 255, 165), rgb(110, 255, 75) },
	mint = { rgb(225, 255, 235), rgb(90, 255, 175) },
	sky = { rgb(225, 250, 255), rgb(85, 215, 255) },
	rose = { rgb(255, 235, 250), rgb(255, 150, 225) },
	sun = { rgb(255, 250, 170), rgb(255, 225, 60) },
})
-- Para `wave`.
MenuFx.flow = table.freeze({
	offer = { rgb(255, 255, 110), rgb(255, 215, 50), rgb(255, 145, 215), rgb(255, 215, 50) },
	gold = { rgb(255, 220, 50), rgb(255, 255, 185) },
	lime = { rgb(125, 255, 80), rgb(250, 255, 130) },
	sky = { rgb(90, 210, 255), rgb(215, 250, 255) },
})

local moving: { [GuiObject]: Moving } = {}

local function animate(object: GuiObject, draw: (now: number) -> ())
	moving[object] = { draw = draw, visible = false }
	object.Destroying:Once(function()
		moving[object] = nil
	end)
end

local function sample(colors: { Color3 }, at: number): Color3
	local place = at % 1 * #colors
	local index = math.floor(place)
	return colors[index % #colors + 1]:Lerp(colors[(index + 1) % #colors + 1], place - index)
end

-- Balança como uma placa pendurada.
function MenuFx.sway(object: GuiObject, degrees: number, seconds: number)
	local rest = object.Rotation
	animate(object, function(now)
		object.Rotation = rest + math.sin(now / seconds * 2 * math.pi) * degrees
	end)
end

-- Sobe e desce devagar.
function MenuFx.float(object: GuiObject, pixels: number, seconds: number)
	local rest = object.Position
	animate(object, function(now)
		object.Position = rest + UDim2.fromOffset(0, math.sin(now / seconds * 2 * math.pi) * pixels)
	end)
end

-- Um reflexo que atravessa a peça de tempos em tempos. `offset` desencontra as vizinhas, em segundos.
function MenuFx.gleam(parent: GuiObject, corner: number, every: number, offset: number?): Frame
	local shine = Instance.new("Frame")
	shine.Name = "Gleam"
	shine.BackgroundColor3 = WHITE
	shine.BorderSizePixel = 0
	shine.Size = UDim2.fromScale(1, 1)
	shine.ZIndex = 2
	MenuKit.corner(shine, corner)
	local band = Instance.new("UIGradient")
	band.Rotation = 20
	band.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.36, 1),
		NumberSequenceKeypoint.new(0.42, 0.38),
		NumberSequenceKeypoint.new(0.5, 0.38),
		NumberSequenceKeypoint.new(0.54, 1),
		NumberSequenceKeypoint.new(0.58, 0.55), -- um segundo risco, mais fino
		NumberSequenceKeypoint.new(0.61, 0.55),
		NumberSequenceKeypoint.new(0.64, 1),
		NumberSequenceKeypoint.new(1, 1),
	})
	band.Offset = Vector2.new(-1, 0)
	band.Parent = shine
	shine.Parent = parent
	animate(shine, function(now)
		local progress = (now + (offset or 0)) % every / 0.9 -- atravessa em 0,9 s e espera
		band.Offset = Vector2.new(math.min(progress, 1) * 2 - 1, 0)
	end)
	return shine
end

-- Uma luz que corre pela borda da peça, por dentro do contorno.
function MenuFx.edge(parent: GuiObject, corner: number, color: Color3, seconds: number, offset: number?): Frame
	local frame = Instance.new("Frame")
	frame.Name = "Edge"
	frame.BackgroundTransparency = 1
	frame.Position = UDim2.fromOffset(3, 3)
	frame.Size = UDim2.new(1, -6, 1, -6)
	frame.ZIndex = 7
	MenuKit.corner(frame, math.max(corner - 3, 0))
	local stroke = MenuKit.stroke(frame, WHITE, 4)
	local light = Instance.new("UIGradient")
	light.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, color),
		ColorSequenceKeypoint.new(0.5, WHITE),
		ColorSequenceKeypoint.new(1, color),
	})
	light.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.75),
		NumberSequenceKeypoint.new(0.3, 0.6),
		NumberSequenceKeypoint.new(0.5, 0),
		NumberSequenceKeypoint.new(0.7, 0.6),
		NumberSequenceKeypoint.new(1, 0.75),
	})
	light.Parent = stroke
	frame.Parent = parent
	animate(frame, function(now)
		light.Rotation = ((now + (offset or 0)) / seconds * 360) % 360
	end)
	return frame
end

-- Cores que correm por um texto que muda, como um valor. Para um texto fixo, `wave`.
function MenuFx.flowText(label: TextLabel, colors: { Color3 })
	local gradient = label:FindFirstChildOfClass("UIGradient") or Instance.new("UIGradient")
	gradient.Rotation = 0
	gradient.Parent = label
	animate(label, function(now)
		local keys = {}
		for index = 0, 4 do
			table.insert(keys, ColorSequenceKeypoint.new(index / 4, sample(colors, index * 0.2 - now * 0.45)))
		end
		gradient.Color = ColorSequence.new(keys)
	end)
end

-- Raios girando e um clarão que respira, com o centro em `center`: ponha a foto em cima.
function MenuFx.halo(parent: GuiObject, center: Vector2, radius: number, color: Color3)
	MenuKit.rays(parent, 0.38, color, center)
	local clip = Instance.new("Frame")
	clip.Name = "Halo"
	clip.BackgroundTransparency = 1
	clip.ClipsDescendants = true
	clip.Position = UDim2.fromOffset(3, 3)
	clip.Size = UDim2.new(1, -6, 1, -6)
	clip.ZIndex = 1
	local glow = Instance.new("Frame")
	glow.BackgroundTransparency = 1
	glow.AnchorPoint = Vector2.new(0.5, 0.5)
	glow.Position = UDim2.fromOffset(center.X - 3, center.Y - 3)
	glow.Size = UDim2.fromOffset(radius * 2, radius * 2)
	for ring = 1, GLOW_RINGS do
		local circle = Instance.new("Frame")
		circle.AnchorPoint = Vector2.new(0.5, 0.5)
		circle.Position = UDim2.fromScale(0.5, 0.5)
		circle.Size = UDim2.fromScale(1 - (ring - 1) / GLOW_RINGS, 1 - (ring - 1) / GLOW_RINGS)
		circle.BackgroundColor3 = color:Lerp(WHITE, ring / GLOW_RINGS)
		circle.BackgroundTransparency = 0.93
		circle.BorderSizePixel = 0
		local round = Instance.new("UICorner")
		round.CornerRadius = UDim.new(0.5, 0)
		round.Parent = circle
		circle.Parent = glow
	end
	local breath = Instance.new("UIScale")
	breath.Parent = glow
	glow.Parent = clip
	clip.Parent = parent
	animate(clip, function(now)
		breath.Scale = 1 + math.sin(now * 2.6) * 0.07
	end)
end

-- Um acento separado fica com a letra dele; nas escritas que ligam as letras, como a árabe, cada palavra fica inteira.
local function splitLetters(text: string): { string }
	local letters = {}
	if string.find(text, JOINED) then
		for index, word in string.split(text, " ") do
			if index > 1 then
				table.insert(letters, " ")
			end
			table.insert(letters, word)
		end
		return letters
	end
	for first, last in utf8.graphemes(text) do
		table.insert(letters, string.sub(text, first, last))
	end
	return letters
end

-- Texto letra por letra, em onda. O contorno fica em uma camada de baixo, para não cortar a letra vizinha.
-- O Roblox não traduz letras soltas: o texto passa por Translate, e as letras são refeitas quando a tradução chega.
function MenuFx.wave(parent: Instance, text: string, options: WaveOptions): Frame
	local holder = Instance.new("Frame")
	holder.Name = options.name or "Wave"
	holder.BackgroundTransparency = 1
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	local at = options.at or Vector2.zero
	holder.Position = UDim2.fromOffset(at.X + options.size.X / 2, at.Y + options.size.Y / 2)
	holder.Size = UDim2.fromOffset(options.size.X, options.size.Y)
	holder.ZIndex = options.z or 6

	local labels: { { TextLabel } } = { {}, {} }
	local height = 0
	local function addLetter(slot: Frame, layer: number, letter: string, textSize: number)
		local label = Instance.new("TextLabel")
		label.AutoLocalize = false
		label.BackgroundTransparency = 1
		label.AutomaticSize = Enum.AutomaticSize.X
		label.Size = UDim2.fromScale(0, 1)
		label.FontFace = StudUI.Fonts.Heavy
		label.TextSize = textSize
		label.Text = letter
		label.TextColor3 = if layer == 1 then MenuKit.outline else WHITE
		if layer == 1 then
			local stroke = Instance.new("UIStroke")
			stroke.Color = MenuKit.outline
			stroke.Thickness = math.clamp(textSize / 9, 2, 5)
			stroke.Parent = label
		else
			local shade = Instance.new("UIGradient")
			shade.Color = ColorSequence.new(WHITE, rgb(240, 240, 240))
			shade.Rotation = 90
			shade.Parent = label
		end
		label.Parent = slot
		table.insert(labels[layer], label)
	end
	local function draw(now: number)
		for index, label in labels[2] do
			local position = UDim2.fromOffset(0, math.sin(now * 4 - index * 0.55) * height)
			label.Position = position
			labels[1][index].Position = position
			label.TextColor3 = sample(options.colors, index * 0.07 - now * 0.35)
		end
	end
	local function write(shown: string)
		holder:ClearAllChildren()
		labels = { {}, {} }
		local units = 0
		local letters = splitLetters(shown)
		for _, letter in letters do
			units += if letter == " " then SPACE_WIDTH else LETTER_WIDTH
		end
		local textSize = math.floor(math.min(options.max, options.size.X / units))
		height = if options.still then 0 else textSize * WAVE_PIXELS
		for layer = 1, 2 do
			local row = Instance.new("Frame")
			row.BackgroundTransparency = 1
			row.Size = UDim2.fromScale(1, 1)
			row.ZIndex = layer
			local layout = Instance.new("UIListLayout")
			layout.FillDirection = Enum.FillDirection.Horizontal
			layout.HorizontalAlignment = options.align or Enum.HorizontalAlignment.Center
			layout.VerticalAlignment = Enum.VerticalAlignment.Center
			layout.SortOrder = Enum.SortOrder.LayoutOrder
			layout.Parent = row
			for index, letter in letters do
				local slot = Instance.new("Frame")
				slot.BackgroundTransparency = 1
				slot.LayoutOrder = index
				slot.Size = UDim2.fromOffset(if letter == " " then textSize * SPACE_WIDTH else 0, textSize)
				if letter ~= " " then
					slot.AutomaticSize = Enum.AutomaticSize.X
					addLetter(slot, layer, letter, textSize)
				end
				slot.Parent = row
			end
			row.Parent = holder
		end
		draw(os.clock())
	end

	local written = text
	write(text)
	local giveUp = Translate.whenReady(function()
		local translated = Translate.text(text)
		if translated ~= written then
			written = translated
			write(translated)
		end
	end)
	holder.Destroying:Once(giveUp)
	holder.Parent = parent
	animate(holder, draw)
	return holder
end

local lastCheck = 0
RunService.RenderStepped:Connect(function()
	local now = os.clock()
	local check = now - lastCheck >= VISIBLE_CHECK_SECONDS
	if check then
		lastCheck = now
	end
	for object, entry in moving do
		if check then
			entry.visible = MenuKit.isVisible(object)
		end
		if entry.visible then
			entry.draw(now)
		end
	end
end)

return MenuFx
