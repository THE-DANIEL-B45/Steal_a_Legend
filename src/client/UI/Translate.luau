--!strict
-- Traduz os textos que o Roblox não traduz sozinho: os montados em pedaços e os mostrados letra por letra.
-- Um texto comum não precisa daqui: basta estar em Traducao/textos.csv.
local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")

local SEPARATORS = { "\n", " + ", " · ", ". " }
-- O que vem depois delas é uma lista de pedaços.
local HEADERS = { "Você recebeu:", "Prêmio do Índice:" }

local Translate = {}

local translator: Translator?
local waiting: { () -> () } = {}

local function whole(text: string): string
	if not translator or not string.find(text, "%a") then
		return text
	end
	local ok, translated = pcall(translator.Translate, translator, game, text)
	return if ok and translated ~= "" then translated else text
end

local function pieces(text: string, level: number): string
	local separator = SEPARATORS[level]
	if not separator then
		return whole(text)
	end
	local parts = string.split(text, separator)
	for index, part in parts do
		parts[index] = pieces(part, level + 1)
	end
	return table.concat(parts, separator)
end

-- Sem tradução, o pedaço continua em português.
function Translate.text(text: string): string
	for _, header in HEADERS do
		if string.sub(text, 1, #header + 1) == header .. " " then
			return `{whole(header)} {pieces(string.sub(text, #header + 2), 1)}`
		end
	end
	-- Uma lista não pode ir inteira: "{n} diamantes" aceitaria tudo o que vem antes da última palavra.
	if not string.find(text, " + ", 1, true) and not string.find(text, " · ", 1, true) then
		local complete = whole(text)
		if complete ~= text then
			return complete
		end
	end
	return pieces(text, 1)
end

-- O texto já vai traduzido, então o Roblox não deve mexer nele.
function Translate.set(label: TextLabel | TextButton, text: string)
	label.AutoLocalize = false
	label.Text = Translate.text(text)
end

-- Chama agora, ou quando a lista de traduções chegar; e de novo se o jogador trocar de língua. Devolve a função que desiste.
function Translate.whenReady(callback: () -> ()): () -> ()
	table.insert(waiting, callback)
	if translator then
		callback()
	end
	return function()
		local index = table.find(waiting, callback)
		if index then
			table.remove(waiting, index)
		end
	end
end

task.spawn(function()
	local ok, found = pcall(LocalizationService.GetTranslatorForPlayerAsync, LocalizationService, Players.LocalPlayer)
	if not ok then
		warn(`[Translate] {found}`)
		return
	end
	local ready = found :: Translator
	translator = ready
	local function run()
		for _, callback in table.clone(waiting) do
			task.spawn(callback)
		end
	end
	run()
	ready:GetPropertyChangedSignal("LocaleId"):Connect(run)
end)

return Translate
