# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Current state

"Roube uma Lenda" (Steal a Legend) is a Roblox game for 8-player servers, building its **MVP**. The MVP loop of `MVP_Plano.md` works, plus the tutorial, the reward calculation, the Índice, the playtime rewards, the Diário, the leaderboards, the crates, the offline income, the boss, the 7 regions, the rebirth and the Robux store. The current phase is in `Fase3_Plano.md`. The code is on GitHub (private, remote `origin`). `WorldService` builds the map at server start, so it is only visible during Play.

- `Roube_uma_Lenda_GDD.md`: the game design document and source of truth. Read the relevant section before implementing a system.
- `MVP_Plano.md`: MVP scope, architecture, agent areas, stages and test checklist.
- `MVP_Parametros.md`: every configured value and where it came from. Update it whenever a config value changes.
- `Fase3_Plano.md`: the current phase, one stage at a time with the owner's feedback between stages. Check its status table before starting work. Start each stage by reminding the owner what it covers and asking any open question; end it with a commit and push.
- `Plano_de_Testes.md`: what to check in each stage and who checks it. Tick items only after they pass.
- `Fase2_Plano.md`: the previous phase, finished.
- `Dica.txt`: the owner's tips for working with AI; the ones that affect how you work are under "Working rules".
- The GDD references `Guia_Gerador_de_Prompts_3D.md` (3D prompt guide), which is not in this folder.

Project docs are in Brazilian Portuguese, and so are the game's terms.

## Commands

Rojo 7.8.1 is at `%LOCALAPPDATA%\Programs\Rojo\rojo.exe` (not on PATH; matches the Studio plugin version).

- Sync to Studio: `rojo serve`, then Connect in the Studio plugin.
- Check that the project builds: `rojo build -o build/check.rbxlx`
- Test the pure rules: `luau tests/run.luau`. It runs every test; there is no filter. The Luau CLI is not installed permanently; get it from the `luau-lang/luau` GitHub releases.

## Code structure

- `src/shared` → `ReplicatedStorage.Shared`, `src/server` → `ServerScriptService.Server`, `src/client` → `StarterPlayerScripts.Client`.
- `src/first` → `ReplicatedFirst`: `Loading.client.luau`, the loading screen. It runs before `Shared` exists, so it requires nothing. It opens only after `Main.client` sets the local `DataReady` attribute, on the first `StateChanged`.
- `src/server/Main.server.luau` is the only server script. It loads the services in a fixed order, then calls `init`, `start`, `playerReady` and `playerRemoving` on them.
- `src/server/Contracts.luau` defines what each service exposes. Services get each other through `init(services)`, never through `require`, and only the owner changes its own data.
- `src/shared/Remotes.luau` lists all client/server communication. `Formulas.luau` must stay free of Roblox APIs so it runs in the tests.
- `src/server/DevTools.luau` creates `ServerStorage.Dev` in Studio only (the owner's guide is `Comandos_de_Teste.md`; keep it in step): `Dev:Invoke("hatchNow", player)`, `("hatchSlot", player, slot)`, `("giveMoney", player, n)`, `("giveDiamonds", player, n)`, `("giveVelocidade", player, n)`, `("setVelocidade", player, n)`, `("addCreature", player, id, quality)`, `("nightIn", seconds)`, `("setData", player, field, value)`, `("bossIn", seconds)`, `("eventIn", "medusa" or "fury" or "eclipse", seconds)` (ignored while an event is running), `("resetData", player)`, `("setPass", player, key, owned)`, `("buyProduct", player, key, purchaseId?)`, `("call", "Service", "fn", ...)`. It returns copies: changing a returned table changes nothing in the game.
- To test as a new player without touching the owner's save, set the attribute `TestData = true` on `ServerStorage` in Edit mode before Play: data stays in memory. Remove it afterwards.
- `TutorialService` deduces the step from the player's state (`Formulas.nextTutorialStep`), so it never needs events from other services. While `isActive`, the bat works neither for nor against the player, who can only take their own tutorial egg; the guardian hits them normally. That egg has the `OnlyFor` attribute (UserId), and `EggPrompts` (client) removes it for everyone else.
- Prizes go through `RewardService`, sized in seconds of income or treadmill gain. A permanent multiplier belongs in `EconomyService.getMultiplier` or `SpeedService.getMultiplier`, so income, prizes and crates all get it. Never compute one from the balance.
- A `Prize` (Types) is plain config: `RewardService.claimPrize` delivers any of them, `PrizeText` describes them in notices and `PrizeWindow` (client) shows them as cards. Reuse these for new prizes. Eggs and creatures come from `Formulas.farthestRegion`.
- `BoostService` owns the timed 2x. `getIncome` and `getGainPerSecond` stay without it, so it never inflates prizes. Reward days change at midnight in Brasília (`Formulas.dayNumber`).
- `RebirthService` owns `rebirths`. A rebirth never touches the temple (slots, creatures, hatching eggs), by the owner's decision. Its multipliers are already inside `getIncome` and `getGainPerSecond`, so prizes scale with them; a single creature's income (`Formulas.incomePerSecond`) never includes them. Slot and treadmill prices assume the rebirths: after changing any of them, check the pace again.
- Robux: `StoreService` owns `receipts` and `starterPack`; `StoreConfig` lists passes and products. Prices and the for-sale state live in the Creator Hub, and the `Store` window reads them with `GetProductInfoAsync`. Products and passes can't be deleted, so list the existing ones before creating any.
- A receipt is confirmed only after `DataService.save` returns true. Don't yield between giving the prize and recording the receipt.
- Pass ownership is never saved. With `TestData` everyone starts without passes, because Roblox reports the owner as having all of them. Open slots = `slotCount` + `StoreService.getExtraSlots`; never use `slotCount` alone.
- `client/World/CollectSpot` draws the text above the collect button and the small sign that sells the `autoCollect` pass, both only for the owner. With the pass, `EconomyService` collects every second anywhere (not in the tutorial), and `WorldService.setAutoCollect` covers the button in blue for everyone. `Store.buy` and `Store.getPrice` serve any purchase outside the store window. The store shows 3 passes as cards and the rest as wide banners; a new pass needs its look in `PASS_LOOKS`.
- `client/World/GuardianSigns` draws the sign beside each guardian with the region's `requirement`, green or red for the local player's Velocidade times the follower, the same value the chase uses. `client/World/WoodSign` builds client-only wooden signs; reuse it.
- Exclusive creatures have `exclusiveQuality` in `CreatureConfig`: excluded from rolls, sales and `farthestRegion` (`Formulas.isExclusive`). `ModelShapes` has `glow` (Neon colors, which render much lighter than their RGB) and `fireTrail`.
- Índice: `TempleService` marks `discovered` on hatch; `IndexService` owns `indexClaimed` and pays on `ClaimDiscovery`, `ClaimRegion` and `ClaimAllDiscoveries`. Completing a region pays `RewardConfig.regionDiamonds` once; its claim is the `Formulas.regionPrizeKey` entry in the same `indexClaimed` set. The photos clone `ReplicatedStorage.CreatureModels`, built by `ModelService`, so new models show up there by themselves.
- `LeaderboardService` only displays: the Velocidade board, the top-3 podium (`Podium`) and the player attributes `Income`, `Velocidade` and `Rebirths`, which `client/UI/Leaderboard` draws in place of the Roblox player list (disabled, so its Friends/Global tabs are not visible). It also writes the `GlobalVelocidade` OrderedDataStore. It skips the global write when `DataService.isPersistent()` is false.
- `DiamondService` owns `diamonds` and `pendingDiamonds`: one roll per minute for the creatures in slots, only while online, collected by `EconomyService` on the green button. `AmuletService` owns `amulets` and `equippedAmulets`; its multipliers are inside both `getMultiplier`s. A rebirth touches none of them.
- Fusion: `Formulas.fuse` holds the rules for both sides, and `TempleService` applies it. The result always goes to the player's hand, never to a slot. It gets a new id, because `InventoryTools` builds one Tool per id.
- `FriendService` gives the friend bonus, already inside both `getMultiplier`s. Fake test players have no friends: use `call FriendService setFriendsForTest(a, b, true)`.
- Day and night light is client-side (`client/World/Sky`), from `Formulas.nightDarkness`. Only `Sky` writes to `Lighting`: any other light effect goes through it. A boss fighter always sees day (`Sky.setFight`). The day's light, sky and color correction are in `LightingConfig`, applied at runtime, so changing `Lighting` in Studio has no effect in the game.
- `CrateService` drives crates and attacks. The follower is not attached to its player: the server only sets its owner and `AttackFrom` attributes (`TempleService.sendFollower`/`recallFollower`), and each client moves it (`client/World/Followers`). Its server position means nothing. `flies` in `CreatureConfig` makes a follower hover; visual only.
- Boss (`src/server/Boss`): `BossService` owns the sign-ups and prizes, `Fight` one fight, and `Tail`, `Gaze` and `Snakes` one attack each. The server sends an attack's start time and decides the hits; `client/World/BossView` draws it. Both use `shared/BossMath`, so change geometry there. The arena is at Z = 1000, so it counts as safe zone. Test with `Dev:Invoke("bossIn", seconds)`.
- `EventService` (`src/server/Event`) draws the next event, waits its time, runs it and draws again. A new event needs an `EventConfig` entry, a function in its `RUN` that yields until the end, and its entry in `EventNoticeConfig`. Lightning goes through `GuardianService.strike`, so it adds to the guardian's hits.
- Lightning and the Eclipse bats (`Event/Bats`) share `getStrikable`, which says who can be hit. The server sends each bat's flight leg, and both sides compute its position with `shared/BatMath`; `client/World/BatView` draws it. During the Eclipse, `Sky` swaps the Atmosphere for fog, and `Blindness` hides distant world labels.
- Trades: `TradeService` owns `regionReached` (raised only when a stolen egg reaches the base) and the open trades; `shared/TradeRules` holds the rules for both sides. Roblox can't save two players at once, so `Data/Settlement` writes `pendingTrade` in both saves, then one decision record (`DataService.decideTrade`), and only then moves the creatures. `DataService` settles a leftover `pendingTrade` on load. Never move items between players any other way, and refuse any action that destroys a creature while `TradeService.isSettling`. `tests/run.luau` simulates a failure at every write.
- A traded creature never sets `discovered`, so it gives no Índice prize.
- Windows: `Kit.window` draws the frame (`icon`, `theme`, `footerHeight`, `onClose`) and `MenuKit` the content: plates with rays, buttons, chips, progress bars, stickers. With `drawn`, the content is placed in fixed pixels and the whole window shrinks to fit the screen; add `scroll` and `Kit.page` for lists. Without it, it is a plain list (Trade, HatchPopup, boss result). `itemTile` draws a creature or egg on its rarity color, `prizeLook` gives a `Prize`'s icons, and `MenuKit.whenVisible` delays 3D photos until they are on screen. Prefer icons, numbers and before → after to sentences, by the owner's decision.
- `client/UI/Hotbar` replaces the Roblox item bar, which shows only names: one photo per Tool (`fillPhoto` for creatures, a copy of the Tool's parts for the rest) on the rarity color, and a "+N" button that opens a grid with what doesn't fit. It only mirrors the Tools and equips them. An open window hides it (`Kit.setBackdrop`), and so does the hatch reveal. `Kit` requires it, so it can't require `Kit`.
- Each rebirth gives a new bat (`CombatConfig.bats`: name and cooldown; looks in `Chase/createBat`), the Divino always last; a new rebirth needs its bat in both. `CombatService.giveBat` swaps the old one, and `ReplicatedStorage.Bats` holds one of each for the photos in the Rebirth window (`toolPhoto`).
- The bat and the slingshot are built from parts with `server/World/ToolParts`. `swingBat` sets the bat's `SwungAt` and `HitAt` attributes, and `client/World/BatEffects` draws the swing and the hit for everyone. `EffectParts.burst` and `EffectParts.sound` serve any effect; the sounds are Roblox's built-in ones.
- `MenuKit.confirmButton` asks for a second tap: use it for anything that destroys items.
- `EventNotice` announces the Fúria and the Eclipse above the windows, then leaves a reminder at the top until the end. Texts are in `EventNoticeConfig`: a new event needs its entry there.
- Artist models: `CreatureMeshConfig` lists them (`fada` and `centauro` so far); the rest use `ModelShapes`, which is also the fallback when a model fails to load. The model is loaded by id at server start (`World/CreatureMeshes`), `shared/CreatureRig` poses its pieces from `shared/Animations/<id>`, and `client/World/CreatureAnimator` plays `idle`, `move` or `attack` (`Followers` chooses). `attackEffect` names the module in `client/World/AttackEffects` that draws the attack. No Animator and no animation assets. The invisible `Root` holds the pivot.
- To add one: add its pivots, actions and effects to `tools/exportar_criatura.py` and run it (never save the artist's .blend; rigid pivots only, one mesh per pivot, one palette), upload the GLB with the owner's consent, then add the config entry and its texture in `World/CreatureTextures.model.json` (scripts can't set a `SurfaceAppearance` image, and only its `Color` and `Emissive*` change a textured mesh; the entry also needs `EmissiveMaskContent`, the same texture, to glow).
- Artist scenery (shops, slots, 6 temples, 7 treadmills): `tools/exportar_cenario.py` writes `build/fada/<id>.glb` and `server/World/Scenery/<id>.luau` (piece positions, slot places, collision boxes; generated, don't edit). `SceneryConfig` has the asset ids, and `World/Scenery` loads and places them. The meshes don't collide: `WorldService` adds invisible boxes, which show if a model fails to load. The camera ignores them, and `client/World/TempleFade` fades the side of a temple (`Wall*` and `Roof*` pieces) between the camera and the player. Temples and their yards are placed at `WorldConfig.templeScale`; slots and treadmills keep their size. Glowing pieces need their palette in `World/SceneryTextures.model.json`. The safe zone's grass image and its rocks come from `Blender/map` (`mapa` in the exporter), a mockup: the map keeps its own size. No baked text in Portuguese, by the owner's decision: use game text, which Roblox can translate.
- Map walls are stepped cliffs: `World/Cliffs` builds them from parts and `World/Flora` the plants, always the same for `CliffConfig.seed`. Everything, including each region's theme, is set in `CliffConfig`. The relief grows outwards, behind an invisible `Barrier` at the foot of the wall, so play space never changes. Runs must overlap at inner corners and use `corner` at outer ones, or gaps show. The map has about 6,000 parts: check the frame rate before adding more.
- The temple stage follows the purchased `slotCount` (`WorldService.setTemple`), and each stage moves the `Slot{n}` parts; closed slots are out of the map. `slotLayout` fits the pass slots, always the last ones, drawn with the purple `Pass*` pieces. `client/World/SceneryPreload` downloads the next stage and treadmill before the purchase.
- `client/World/TreadmillRun` puts the player on their own treadmill and holds them there until they jump; it lets go if something moves them away (night, boss). The run uses the same animation as the default `Animate` script, whose stop also ends it on other clients, so each client plays it again for the others. The server still only checks who is standing on the `Treadmill` part.
- Treadmill animations: `TreadmillMotionConfig` sets each piece's motion and the particles, and `client/World/TreadmillMotion` draws them (idle, and faster while someone runs). The moving pieces are split in the exporter (`MOVING`, `MOVING_KEYS`); the server stores `Rest`, `Pivot` and `Travel` as attributes on each one. A motion for a piece that is still inside `Solid` needs a new export and upload. `esteiras:4` exports a single treadmill, so all 7 can run in parallel. The exporter keeps the palette order, so the images in `SceneryTextures` stay valid: compare them before uploading.
- `client/World/TreadmillGain` shows the owner their treadmill's gain: the board above it and the numbers that jump out of the runner, which add up to the real gain (`velocidadePerSecond` times the timed bonuses). Looks per gain, and where the 2x bubble (`UI/Bubble`) may appear, are in `TreadmillGainConfig`. `Format.gain` keeps one decimal below 100.
- Hatch reveal: `client/World/HatchShow` runs it only for the owner, on the real slot model (found by its `ItemId` attribute): pop, spin with the odds counting up, close-up camera, then `UI/QualityReel`. The server has already rolled and saved the creature, so an interruption loses nothing; `finish` puts everything back. Settings in `HatchShowConfig`. The count uses `Formulas.chanceBeforeQuality`, to keep the quality secret until the reel stops. Prizes without a slot, and eggs hatched far away, use `HatchPopup`. The reel's images (one illustration per quality, ring, sparkle, arrow) are drawn by `node tools/desenhar_roleta.mjs`; upload them with the owner's consent and set the ids in `HatchShowConfig`. A new quality needs its strip there. The golden frame stays open while the reel spins and snaps shut on the result. The reveal's sounds, chosen by the owner, are in `HatchShowConfig.sounds`, and `client/UI/HatchSounds` plays them (`skip`, rising pitch, minimum interval). Claude can't hear: to choose a sound, measure candidates in Studio with an `AudioAnalyzer`, then let the owner pick by ear from a temporary panel. Prefer Roblox and Pro Sound Effects audio, and never use audio taken from another game's recording.
- `shared/ModifierLook` gives a creature its modifier's look, all set in `ModifierLookConfig`: `apply` adds everything, `paint` only the colors (photos). `client/World/ModifierCycle` animates the looks with `cycle`. Lights add up in a full base, so keep them weak. Outlines use up to one `Highlight` per creature. Always pass the modifier to `ModelService.createCreature`; the models in `CreatureModels` have none.
- The server sees player movement about 0.2 s late. Any attack the player dodges must compensate with `Chase/getViewDelay`, as `Tail`, `Rocks`, `Tentacles` and `Venom` do.
- A new region needs: `RegionConfig`, 6 creatures in `CreatureConfig` (one per rarity), their shapes, the guardian and the egg color in `ModelShapes`, the floor color in `WorldService`, the cliff theme in `CliffConfig.regions`, and its look in `AnnouncementConfig`. Map, eggs, crates, Índice and prizes follow the config.
- Hatch times are `EggConfig.hatchSeconds`, one row per region; a new region needs its row. Modifiers never exceed the region's Mítico time.
- Guardian abilities: settings in `GuardianConfig` with a `regionId`, one module each in `server/Chase`, called from `GuardianService.chase`. Abilities that run while the guardian keeps chasing (`Rocks`, `Tentacles`, `Venom`, `Portals`, `Parade`) go in `RUNNING_ABILITIES` with `start` and `update`; `Charge` replaces the chase. On the client, `EffectParts.chaseFolder` removes an attack's effects when its target's chase ends. Only the chased player can be hit. A stolen egg is welded to the left hand, never a Tool, so picking one up also equips the bat (`CombatService.equipBat`). `CombatService.hold` traps a player without counting as a hit.
- The Oni's `Parade` is a single volley that alternates a closing ring and an ambush until the chase ends. The ring follows the player until `locksAt`; then the server sends the center it uses, which keeps drifting to the exit at half the player's speed: without the drift, a 5x player has no time to react. Ring geometry is in `shared/ParadeMath`, for both sides; `client/World/ParadeView` draws it with the ghosts from `Yokai`.
- `OfflineService` adds to `offlineMoney` once per visit, from `lastSeenAt`, which keeps the previous visit's time during the whole session.
- When `PlayerData` changes, raise `DataConfig.version` and add the migration in `Profile.luau`.
- Studio playtests without `TestData` write to the owner's real save. Before testing with fake items, copy the profile (`call DataService get`, as JSON); afterwards, give it back with `resetData(player, saved)`.
- Two-player tests: `StudioTestService:ExecuteMultiplayerTestAsync(2, args)` from the Edit datamodel, with a temporary server Script that returns its log through `EndTest`. Remove the scripts afterwards.
- To make a character jump in a test, use `Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)`; setting `Humanoid.Jump` does nothing, because the default controls overwrite it.
- A ProximityPrompt only fires when it is on screen: point the camera at it in automated tests.
- Studio falls back to in-memory data when DataStore API access is off, with a warning.
- Rojo can miss a file replaced by `perl -i` or `sed -i`. If a script is missing or old in Studio, rewrite the file.
- An item exists once in `PlayerData.items`; its `slot` field says where it is. `slot` nil means the **Roblox Backpack**: `InventoryTools` mirrors those items as Tools. There is no custom inventory screen, by the owner's decision; only the item bar is ours (`Hotbar`).
- `SlotPrompts` (client) keeps one meaning per key near the player's own slots, because many children don't read the prompt: E places, replaces or stores (the last two are held); F follows, unfollows or hatches. `TempleService` validates again using the Tool in hand.
- `client/UI/Announcements` shows the big texts: the eggs with a modifier when the corridor reopens (`EggsRenewed`) and the region's name on entering it. `shared/TextStyle` gives a label the rounded font, gradient and outline; `NameTag` uses it too.
- The main screen is `Hud`, built with `HudKit` (outlined text, icon buttons with a badge, one scale for the whole HUD) and `Icons`. Windows still use `Kit`. Other modules add to it through `Hud.addToResources`, `Hud.addToRightMenu`, `Hud.addToTop` (below the alerts) and `Hud.addToTopRight`, so they start after `Hud.start`. A gradient tints emojis: keep them in their own white label.
- `client/UI/StudUI` is the third-party kit of the `stud-ui-clean-roblox` skill (MIT): stud panels, 3D buttons and outlined text, used by the leaderboard and by `HudKit.card` (boss invite) and `HudKit.alert` (the alerts at the top). Don't edit it. One `UIScale` per object: put a button in a holder to scale it for the screen, because its own scale is the press animation.
- The boss has no menu button, by the owner's decision: `BossEvent` shows an invite at the top and, after an answer, a small button.
- Studio screenshots never show a `BillboardGui` with `AlwaysOnTop`.
- Upgrades are bought on signs in the base (`UpgradeSigns`), never in a menu, by the owner's decision. Server parts, client-side `SurfaceGui` with `Adornee`.
- Money, income and Velocidade always go through `Format.number`: English abbreviations with up to 3 digits (`1.23K`, `405K`, `3.45M`), rounded down. `Format.full` writes a number out (`26,000,000`). Decimals use a point everywhere.
- The text above creatures and eggs is `World/NameTag`. Creature (its modifier, if any, name in the rarity's gradient, income, quality with the odds from `Formulas.creatureChance`), set in `NameTagConfig`. A follower shows only its name. Eggs show the modifier and the name, except in the hand; a new modifier needs its entry there. `StudsOffsetWorldSpace` follows the axes of the part it is attached to, despite its name, so the offset is converted: a main piece may be a cylinder lying down. `TempleService` adds it after the model has its final size; `createCreature` adds none.
- Subagents edit only their own area (see `MVP_Plano.md`); the coordinator owns `src/shared`, `Main` and `Contracts`.

## GDD markers

- Unmarked text: closed decision; don't change it.
- **[TESTAR]**: placeholder number that needs balancing; keep it easy to tune.
- **[PROPOSTA]**: suggestion, not approved.
- **[FASE 3]**: approved but not in the game yet. Remove the mark when its stage is done.
- **[DECIDIR]**: open; ask rather than invent. Section 21 lists most pending items. The first release has all 7 regions (section 20), after the art and a new list of items.

## Core loop

Steal an egg from a region in the corridor, which wakes its guardian; escape to the safe zone; hatch the egg in your temple; the creature earns money. Money buys slots, temple and treadmill upgrades; the treadmill raises Velocidade, which opens harder regions.

## Rules that span systems

- **Velocidade and the follower.** The player's own *Velocidade* (treadmill, rewards) sets the walking speed, from 1x to 5x (`SpeedConfig.walkPoints`, `Formulas.walkSpeed`). The follower never changes the walk: it multiplies Velocidade only against guardians (`Formulas.followerMultiplier`, x1.2 to x10; `SpeedService.getChaseVelocidade`) and shows as "x10" on the HUD. Never use the multiplied value for walking, prizes, leaderboards or the save.
- **Walk limit in temples.** `client/World/TempleWalk` caps the walk at 1x on the temple floor and stairs. It writes the local `Humanoid.WalkSpeed` from the `WalkSpeed` attribute that `SpeedService.refreshWalkSpeed` sets, so change the walking speed only through `SpeedService`.
- **Guardian speed is relative** to the chased player's current movement speed. At or above the region's requirement, it runs slightly slower than the player, so it never catches someone who keeps running but does hit anyone who stops; below it, it closes in faster the larger the gap. Requirements assume an Incomum follower from the previous region: after changing a follower multiplier, check the pace again. Players run at 16 to 80 studs/s, so set guardian distances in seconds of running, not in studs.
- **Income multipliers multiply:** `income/s = biome base × rarity × modifier × quality`.
- **Three separate rolls:** rarity and modifier are rolled when eggs renew at night; quality is rolled when the egg cracks. Egg appearance shows biome and rarity, never the creature.
- **Rewards scale with income per second** (or treadmill gain per second for Velocidade), never with the current balance. This covers boss, Índice and other rewards. Crates use the typical gain of their own region (`Formulas.crateGains`) times the player's permanent multipliers.
- **Guardian hits:** both hits push and knock the player down. The first drops the egg with a 10 s timer and frees the guardian (next thief or back to the nest; it returns if the egg is recovered); the second returns the egg to the nest. The count resets when the egg returns to the nest or changes owner. Bat hits don't count.
- **A follower stays in its slot** and keeps earning; replacing it in the slot stops it following.
- **Night (every 5 min)** is the only time eggs respawn. It returns everyone to base, and carried stolen eggs are lost.
- **Safe zone:** no stealing or bat use there, and temples can never be robbed.
- **Tutorial exceptions:** a personal egg (always Comum, visible only to its owner, the only one they can take), automatic hatching and no bat. The guardian still hits the player.

## Technical requirements

- Progress saving is the top priority: creatures, eggs, slots, money, Velocidade, Índice and purchases.
- Money, eggs, steals and rolls are validated on the server.
- All tunable numbers live in config scripts grouped by area (eggs, guardians, economy, events) so the owner can edit them directly.
- All odds are visible to players. No loot boxes sold for Robux.

## Art, UI and feedback

- Style: stylized faceted low-poly / chunky geometric 3D, with matte solid colors (usually 3 to 6 per creature). Avoid a Minecraft look, noise and photorealism.
- Outlines are applied in-game, not painted on models. `Highlight` is reserved for creatures, guardians and eggs because of its 255-instance limit.
- Size things relative to the default Roblox character.
- UI is one shared kit of buttons, windows, fonts and colors, designed for mobile first.
- Every action needs both visual and sound feedback; guardian abilities need a visual and audible warning before they hit.
- Special creatures inspired by known characters need their own name, silhouette, colors and details, to avoid copyright removal.

## Working rules

- Do one thing at a time, and split large work into stages. Build maps as plain blocks first to check the space, then decorate.
- Test the game before reporting something as working.
- Save a version (Roblox version history) before each large change.
- At the end of a session, record what changed or was added in the project's rules file. No separate one exists yet, so use this file for rules and conventions, and the GDD for design decisions.
