--!strict
-- Formatos compartilhados. Alterar só pelo agente mestre.

-- Um item existe uma única vez em PlayerData.items. `slot` nil = está no inventário.
export type Egg = {
	kind: "egg",
	id: string,
	regionId: number,
	rarity: string,
	modifier: string,
	slot: number?,
	hatchAt: number?, -- os.time() em que fica pronto; nil fora de um slot
}

export type Creature = {
	kind: "creature",
	id: string,
	creatureId: string,
	regionId: number,
	rarity: string,
	modifier: string,
	quality: string,
	slot: number?,
}

export type Item = Egg | Creature

export type PlayerData = {
	version: number,
	money: number,
	pendingMoney: number, -- gerado e ainda não coletado
	velocidade: number,
	slotCount: number,
	treadmillLevel: number,
	followerId: string?, -- id de uma criatura que está em um slot
	tutorialStep: string, -- TutorialConfig; "done" = terminado
	discovered: { [string]: boolean }, -- creatureId já chocado alguma vez, para o Índice
	indexClaimed: { [string]: boolean }, -- creatureId cujo prêmio de descoberta já foi resgatado
	lastSeenAt: number?, -- os.time() do último salvamento da visita anterior; nil na primeira
	items: { [string]: Item },
}

-- O que o cliente recebe para desenhar a UI.
export type PlayerState = PlayerData & {
	incomePerSecond: number,
	velocidadePerSecond: number,
	bubbleBonusEndsAt: number?, -- workspace:GetServerTimeNow()
}

export type Result = { ok: boolean, message: string? }

return nil
