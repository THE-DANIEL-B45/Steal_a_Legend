--!strict
-- Efetiva uma troca entre dois saves, que o Roblox não sabe gravar juntos:
-- 1. cada save guarda a troca pendente, ainda com as criaturas do dono;
-- 2. um registro único decide se ela valeu: é a gravação que conta;
-- 3. as criaturas mudam de dono e os saves perdem a pendência.
-- Quem cair no meio tem a pendência resolvida pelo mesmo registro ao entrar de novo (DataService).
-- Sem serviços do Roblox, para rodar em tests/run.luau.
export type Side = {
	prepare: () -> (), -- põe a pendência nos dados
	save: () -> boolean, -- true só com a gravação confirmada
	isPresent: () -> boolean, -- os dados ainda são desta sessão
	finish: (committed: boolean) -> (), -- tira a pendência; true = aplica a troca
}

local Settlement = {}

local function arePresent(sides: { Side }): boolean
	for _, side in sides do
		if not side.isPresent() then
			return false
		end
	end
	return true
end

local function isAnyPresent(sides: { Side }): boolean
	for _, side in sides do
		if side.isPresent() then
			return true
		end
	end
	return false
end

-- Grava os dois mesmo se o primeiro falhar.
local function saveAll(sides: { Side }): boolean
	local saved = true
	for _, side in sides do
		saved = side.save() and saved
	end
	return saved
end

local function finishAll(sides: { Side }, committed: boolean)
	for _, side in sides do
		if side.isPresent() then
			side.finish(committed)
		end
	end
end

-- `commit` devolve a decisão registrada, ou nil se não deu para saber. `pause` espera antes da tentativa seguinte.
function Settlement.run(
	sides: { Side },
	commit: () -> boolean?,
	forget: () -> (),
	pause: (attempt: number) -> ()
): boolean
	for _, side in sides do
		side.prepare()
	end
	if not saveAll(sides) or not arePresent(sides) then
		-- Nada foi registrado: uma pendência que tenha ficado em um save não vale.
		finishAll(sides, false)
		return false
	end

	local committed = commit()
	local attempt = 1
	while committed == nil do
		-- Pode ter gravado sem responder: adivinhar duplicaria ou apagaria criaturas.
		if not isAnyPresent(sides) then
			return false
		end
		pause(attempt)
		attempt += 1
		committed = commit()
	end

	local complete = arePresent(sides)
	finishAll(sides, committed :: boolean)
	-- O registro só sai quando nenhum save depende mais dele.
	if complete and saveAll(sides) then
		forget()
	end
	return committed :: boolean
end

return Settlement
