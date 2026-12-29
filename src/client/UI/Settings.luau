--!strict
-- Configurações: botão ao lado dos ícones do Roblox e janela com um volume para cada tipo de som e o nível de qualidade.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local QualityConfig = require(ReplicatedStorage.Shared.Config:WaitForChild("QualityConfig"))
local Types = require(ReplicatedStorage.Shared.Types)

local HudKit = require(script.Parent:WaitForChild("HudKit"))
local Icons = require(script.Parent:WaitForChild("Icons"))
local Kit = require(script.Parent.Kit)
local MenuKit = require(script.Parent:WaitForChild("MenuKit"))
local SoundMixer = require(script.Parent:WaitForChild("SoundMixer"))
local Quality = require(script.Parent.Parent:WaitForChild("World"):WaitForChild("Quality"))
local request = require(script.Parent.request)

local SIZE = Vector2.new(660, 578)
local GAP = 14
local ROW = Vector2.new(SIZE.X - GAP * 2, 106)
local TRACK = Vector2.new(356, 30)
local TOUCH_HEIGHT = 64 -- a área que aceita o dedo é mais alta que a barra
local KNOB = 46
local STEP = 0.05
local SAVE_SECONDS = 1 -- espera o jogador parar de mexer
local TOPBAR_BUTTON = 44 -- como os do Roblox
local MUTED: MenuKit.Theme = "gray"

type Row = { kind: SoundMixer.Kind, title: string, theme: MenuKit.Theme, icon: string, mutedIcon: string }
local ROWS: { Row } = {
	{ kind = "music", title = "Música", theme = "purple", icon = Icons.musicOn, mutedIcon = Icons.musicOff },
	{ kind = "effects", title = "Efeitos", theme = "orange", icon = Icons.soundOn, mutedIcon = Icons.soundOff },
	{ kind = "ambience", title = "Ambiente", theme = "green", icon = Icons.ambience, mutedIcon = Icons.ambience },
}

local Settings = {}

local window: Kit.Window
local volumes: Types.Volumes = { music = 1, effects = 1, ambience = 1 }
local quality: Types.Quality = { computer = 0, mobile = 0 }
local drawQuality: () -> ()
local loaded = false
local changes = 0
local draws: { (volume: number) -> () } = {}

local function save()
	changes += 1
	local mine = changes
	task.delay(SAVE_SECONDS, function()
		if mine == changes then
			request("SaveVolumes", volumes)
		end
	end)
end

local function addRow(index: number, row: Row)
	local kind = row.kind
	local plate = MenuKit.plate(window.body, {
		name = row.title,
		size = ROW,
		at = Vector2.new(GAP, 12 + (index - 1) * (ROW.Y + 12)),
		theme = "slate",
	})
	local beforeMute = 1
	local function set(volume: number)
		if volume == volumes[kind] then
			return
		end
		volumes[kind] = volume
		SoundMixer.set(kind, volume)
		draws[index](volume)
		save()
	end

	local mute = MenuKit.button(plate, {
		name = "Mute",
		size = Vector2.new(80, 80),
		at = Vector2.new(13, 13),
		theme = row.theme,
		text = "",
		max = 46,
		icon = row.icon,
		onActivated = function()
			if volumes[kind] > 0 then
				beforeMute = volumes[kind]
				set(0)
			else
				set(beforeMute)
			end
		end,
	})
	MenuKit.text(plate, row.title, {
		size = Vector2.new(260, 36),
		at = Vector2.new(112, 8),
		max = 32,
		align = Enum.TextXAlignment.Left,
	})
	local percent = MenuKit.text(plate, "", {
		name = "Percent",
		size = Vector2.new(116, 50),
		at = Vector2.new(ROW.X - 130, 44),
		max = 36,
	})

	local bar = MenuKit.plate(plate, {
		name = "Track",
		size = TRACK,
		at = Vector2.new(118, 57),
		theme = "night",
		corner = 15,
		studs = false,
	})
	local fill = MenuKit.plate(bar, {
		name = "Filled",
		size = TRACK,
		at = Vector2.zero,
		z = 4,
		theme = row.theme,
		corner = 15,
		outline = 0,
		studs = false,
	})
	local knob = MenuKit.plate(bar, {
		name = "Knob",
		size = Vector2.new(KNOB, KNOB),
		at = Vector2.zero,
		z = 6,
		theme = { Color3.new(1, 1, 1), Color3.fromRGB(196, 202, 222) },
		corner = KNOB / 2,
		studs = false,
	})
	knob.AnchorPoint = Vector2.new(0.5, 0.5)

	draws[index] = function(volume: number)
		local muted = volume == 0
		-- A bolinha para antes das pontas, para não sair da barra.
		local center = KNOB / 2 + (TRACK.X - KNOB) * volume
		knob.Position = UDim2.new(0, center, 0.5, 0)
		fill.Size = UDim2.fromOffset(center, TRACK.Y)
		MenuKit.setTheme(fill, if muted then MUTED else row.theme)
		mute.set("", if muted then MUTED else row.theme, true, if muted then row.mutedIcon else row.icon)
		percent.Text = `{math.round(volume * 100)}%`
		percent.TextTransparency = if muted then 0.4 else 0
	end

	-- Um botão, para soltar a barra também tocar o clique: o jogador ouve o volume dos efeitos.
	local touch = Instance.new("TextButton")
	touch.Name = "Touch"
	touch.BackgroundTransparency = 1
	touch.Text = ""
	touch.AnchorPoint = Vector2.new(0.5, 0.5)
	touch.Position = UDim2.fromScale(0.5, 0.5)
	touch.Size = UDim2.new(1, 16, 0, TOUCH_HEIGHT)
	touch.ZIndex = 8
	touch.Parent = bar
	local dragging: InputObject?
	local function follow(input: InputObject)
		local margin = KNOB / 2 / TRACK.X
		local at = (input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X
		local volume = math.clamp((at - margin) / (1 - margin * 2), 0, 1)
		set(math.round(volume / STEP) * STEP)
	end
	touch.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = input
			follow(input)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		local held = dragging
		-- O dedo move o próprio toque; o mouse avisa o movimento à parte.
		local byMouse = held ~= nil and held.UserInputType == Enum.UserInputType.MouseButton1
		if input == held or (byMouse and input.UserInputType == Enum.UserInputType.MouseMovement) then
			follow(input)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input == dragging then
			dragging = nil
		end
	end)
	draws[index](volumes[kind])
end

-- Um botão por nível e o automático. No automático, o nível em que o jogo está agora também fica aceso, mais fraco.
local function addQuality()
	local plate = MenuKit.plate(window.body, {
		name = "Quality",
		size = ROW,
		at = Vector2.new(GAP, 12 + #ROWS * (ROW.Y + 12)),
		theme = "slate",
	})
	MenuKit.text(plate, "Qualidade", {
		size = Vector2.new(260, 36),
		at = Vector2.new(16, 6),
		max = 32,
		align = Enum.TextXAlignment.Left,
	})
	local names = { "Auto" }
	for _, level in QualityConfig.levels do
		table.insert(names, level.name)
	end
	local width = (ROW.X - 26 - (#names - 1) * 8) / #names
	local buttons: { MenuKit.Button } = {}
	for index, name in names do
		local choice = index - 1
		buttons[index] = MenuKit.button(plate, {
			name = `Quality{choice}`,
			size = Vector2.new(width, 50),
			at = Vector2.new(13 + (index - 1) * (width + 8), 46),
			theme = "gray",
			text = name,
			max = 22,
			onActivated = function()
				if quality[Quality.device] ~= choice then
					quality[Quality.device] = choice
					Quality.set(choice)
					request("SaveQuality", quality)
				end
			end,
		})
	end
	drawQuality = function()
		local chosen = quality[Quality.device]
		for index, button in buttons do
			local choice = index - 1
			local now = chosen == 0 and choice == Quality.getLevel()
			button.set(names[index], if choice == chosen then "green" elseif now then "teal" else "gray", true)
		end
	end
	drawQuality()
	Quality.onChanged(drawQuality)
end

-- A área segura da barra do topo começa logo depois dos ícones do Roblox, em qualquer aparelho.
local function createTopbarButton()
	local screen = Kit.screen("TopbarSettings", 1)
	screen.ScreenInsets = Enum.ScreenInsets.TopbarSafeInsets
	local button = Instance.new("ImageButton")
	button.Name = "Settings"
	button.AutoButtonColor = false
	button.AnchorPoint = Vector2.new(0, 1)
	button.Position = UDim2.new(0, 8, 1, -2) -- a distância e a altura dos ícones do Roblox
	button.Size = UDim2.fromOffset(TOPBAR_BUTTON, TOPBAR_BUTTON)
	button.BackgroundColor3 = Color3.fromRGB(18, 18, 21)
	button.BackgroundTransparency = 0.08
	MenuKit.corner(button, TOPBAR_BUTTON / 2)
	local icon = Instance.new("ImageLabel")
	icon.Name = "Icon"
	icon.BackgroundTransparency = 1
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Position = UDim2.fromScale(0.5, 0.5)
	icon.Size = UDim2.fromOffset(32, 32)
	icon.Image = Icons.settings
	icon.Parent = button
	HudKit.bounce(button, icon)
	button.Activated:Connect(function()
		if window.isOpen() then
			window.close()
		else
			window.open()
		end
	end)
	button.Parent = screen
end

-- Só a primeira vez: depois, quem manda é a janela, e o servidor apenas guarda.
function Settings.update(state: Types.PlayerState)
	if loaded then
		return
	end
	loaded = true
	for index, row in ROWS do
		volumes[row.kind] = state.volumes[row.kind]
		SoundMixer.set(row.kind, volumes[row.kind])
		draws[index](volumes[row.kind])
	end
	quality = state.quality
	if quality[Quality.device] ~= 0 then
		Quality.set(quality[Quality.device])
	end
end

function Settings.start()
	window = Kit.window("Configurações", { maxSize = SIZE, icon = Icons.settings, theme = "blue", drawn = true })
	for index, row in ROWS do
		addRow(index, row)
	end
	addQuality()
	createTopbarButton()
end

return Settings
