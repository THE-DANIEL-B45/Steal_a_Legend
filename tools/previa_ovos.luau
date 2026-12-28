-- Prévia dos ovos e ninhos no Studio, sem dar Play. Cole na Command Bar, com o Rojo conectado.
-- Uma fileira por região (da Floresta aos Yokais) e uma coluna por raridade, 100 studs acima do chão.
-- Para limpar: workspace._PreviaOvos:Destroy()
local antiga = workspace:FindFirstChild("_PreviaOvos")
if antiga then
	antiga:Destroy()
end
-- Uma cópia, porque o require guarda a primeira versão de cada módulo.
local shared = game.ReplicatedStorage.Shared:Clone()
shared.Parent = game.ServerStorage
local ok, problema = pcall(function()
	local PieceBuilder = require(shared.PieceBuilder)
	local EggConfig = require(shared.Config.EggConfig)
	local EggLookConfig = require(shared.Config.EggLookConfig)
	local CliffConfig = require(shared.Config.CliffConfig)
	local pasta = Instance.new("Folder")
	pasta.Name = "_PreviaOvos"
	pasta.Parent = workspace

	local function montar(funcao, base, escala)
		local modelo = Instance.new("Model")
		local b = PieceBuilder.new(modelo, 1)
		funcao(b)
		for _, peca in b.pieces do
			local lugar = if peca.spin then peca.spin.center * peca.offset else peca.offset
			peca.part.Size *= escala
			peca.part.CFrame = base * (lugar.Rotation + lugar.Position * escala)
		end
		modelo.Parent = pasta
	end

	for regiao, tema in require(shared.Eggs.EggLooks) do
		local z = regiao * 40
		local chao = Instance.new("Part")
		chao.Anchored = true
		chao.Size = Vector3.new(90, 1, 36)
		chao.Position = Vector3.new(0, 99.5, z)
		chao.Color = CliffConfig.regions[regiao].floor or Color3.fromRGB(75, 190, 55)
		chao.Material = Enum.Material.SmoothPlastic
		chao.Parent = pasta
		for nivel, raridade in EggConfig.rarities do
			local look = EggLookConfig.looks[raridade.id]
			local ninho = CFrame.new(35 - (nivel - 1) * 14, 100, z)
			local ovo = ninho * CFrame.new(0, EggLookConfig.nestHeight, 0)
			montar(tema.nest, ninho, 1)
			montar(function(b)
				tema.body(b, nivel, look.tone)
				tema.aura(b, nivel, look.tone)
			end, ovo, look.size)
		end
		task.wait()
	end
end)
shared:Destroy()
print(if ok then "Prévia dos ovos pronta" else problema)
