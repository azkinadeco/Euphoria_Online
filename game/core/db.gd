class_name DB
extends RefCounted
## Static game data for Euphoria Online (v2 core).
## All gameplay numbers live here so balancing never needs UI changes.

const ART_ROOT := "res://art/characters/"
const BG := {
	"lobby": "res://backround image/backround loby.jpg",
	"battle": "res://backround image/backround battle.jpg",
	"boss": "res://backround image/backround boss maps.jpg",
	"world": "res://backround image/backround story maps.jpg",
	"forest": "res://backround image/maps forest.jpg",
	"aqua": "res://backround image/maps aqua.jpg",
	"hell": "res://backround image/maps hell.jpg",
	"ice": "res://backround image/maps es.jpg",
	"galaxy": "res://backround image/maps galaxy.jpg",
	"asgard": "res://backround image/maps assgard.jpg",
	"space": "res://backround image/maps space.jpg",
	"alien": "res://backround image/maps alien planet.jpg",
	"blackhole": "res://backround image/maps blackhole.jpg",
	"bigtree": "res://backround image/maps big tree world.jpg",
	"blackmarket": "res://backround image/backround black market.jpg",
	"pool": "res://backround image/backround kolam renang.jpg",
	"abaddon": "res://backround image/new backround maps/abadon city maps1.jpg",
	"apocalypse": "res://backround image/new backround maps/aphocalipse maps.jpg",
	"dino": "res://backround image/new backround maps/dino maps.jpg",
	"dragonfire": "res://backround image/new backround maps/dragon fire maps.jpg",
	"necro": "res://backround image/new backround maps/necro maps.jpg",
	"outland": "res://backround image/new backround maps/outland maps.jpg",
	"onsen": "res://backround image/new backround maps/onsen backround.jpg",
	"gameroom": "res://backround image/new backround maps/room game backround.jpg",
	"room1": "res://backround image/new backround maps/room1.jpg",
	"room2": "res://backround image/new backround maps/room2.jpg",
	"shower": "res://backround image/new backround maps/shower backround.jpg",
}

# ---------------------------------------------------------------- hero rarity (owner's sheet, 16 Nov 2026)
## Nine tiers, lowest first. Gear keeps its own R / SR / SSR and shares the colours of those three.
const RARITY_ORDER := ["N", "R", "SR", "SSR", "UR", "LR", "MR", "GR", "OR"]
const RARITY_NAME := {"N": "Normal", "R": "Rare", "SR": "Super Rare", "SSR": "Superior Super Rare", "UR": "Ultra Rare",
	"LR": "Legend", "MR": "Mythic", "GR": "God", "OR": "Void"}
## Border / tag colours. LR (rainbow), GR (white hologram) and OR (cosmic black) are animated on cards
## by game/ui/rarity_frame.gdshader; these are their base colours.
const RARITY_COLOR := {"N": Color("#9aa0ab"), "R": Color("#5fa8ff"), "SR": Color("#c77dff"), "SSR": Color("#ffc94a"),
	"UR": Color("#ff4747"), "LR": Color("#7ef0ff"), "MR": Color("#ff2f86"), "GR": Color("#f4f6ff"), "OR": Color("#8f6cff")}
## Summon drop rate of each tier (the sheet's numbers). Tiers without heroes yet, and whatever the sheet
## leaves over, go to N - see gacha_rates(). Owner's sheet as revised on 20 Nov 2026: SSR 7%, UR 3%,
## LR 0.01%, MR 0.001%, GR 0.0001%, OR 0.00001% (LR still comes from pity, see GACHA_PITY).
const RARITY_RATE := {"N": 0.30, "R": 0.25, "SR": 0.20, "SSR": 0.07, "UR": 0.03, "LR": 0.0001, "MR": 0.00001, "GR": 0.000001, "OR": 0.0000001}
const RARITY_START_STAR := {"N": 1, "R": 1, "SR": 2, "SSR": 3, "UR": 3, "LR": 3, "MR": 3, "GR": 3, "OR": 3}

## Rarity badge art (art/ui/rarity/, cut from the owner's "rarerity image.jpg").
static func rarity_badge(r: String) -> Texture2D:
	var p := "res://art/ui/rarity/%s.png" % r.to_lower()
	return tex(p) if ResourceLoader.exists(p) else null

## Role word art (art/ui/role/, from the owner's "Role Hero.jpg") for each battle role.
const ROLE_BADGE := {"TANK": "tank", "KNIGHT": "tank", "PALADIN": "tank", "WARRIOR": "fighter", "RANGER": "fighter",
	"ASSASSIN": "assassin", "MAGE": "mage", "WARLOCK": "mage", "HEALER": "support", "BUFFER": "support"}

static func role_badge(id: String) -> Texture2D:
	var p := "res://art/ui/role/%s.png" % str(ROLE_BADGE.get(role_of(id), "fighter"))
	return tex(p) if ResourceLoader.exists(p) else null

static func rarity_rank(r: String) -> int:
	var i := RARITY_ORDER.find(r)
	return i if i >= 0 else 1

## True when hero `id` is of rarity `r` or higher.
static func rarity_at_least(id: String, r: String) -> bool:
	return rarity_rank(rarity_of(id)) >= rarity_rank(r)

## Heroes of one tier, in roster order.
static func heroes_of_rarity(r: String) -> Array:
	return HEROES.keys().filter(func(h): return str(HEROES[h]["rarity"]) == r)

## Drop rates for a summon pool limited to `tiers` (all tiers when empty): every tier that has heroes keeps
## its sheet rate; the share of tiers left out (empty, or outside the pool) goes to the lowest tier.
static func gacha_rates(tiers: Array = []) -> Dictionary:
	var use: Array = RARITY_ORDER.filter(func(r): return (tiers.is_empty() or tiers.has(r)) and not heroes_of_rarity(r).is_empty())
	var out := {}
	var total := 0.0
	for r in use:
		out[r] = float(RARITY_RATE[r])
		total += float(RARITY_RATE[r])
	out[use[0]] = float(out[use[0]]) + (1.0 - total)
	return out
const MAX_STAR := 6

# ---- Evolution (after 6 gold stars): 4 tiers x 6 stars, star colour per tier (UI.rank_stars)
const MAX_EVO := 4
const EVO_STARS := 6
const EVO_NAMES := ["", "Azure", "Crimson", "Violet", "Abyss"]
const EVO_COLORS := ["#ffcf4a", "#5fb8ff", "#ff4d5e", "#b96bff", "#0e0a14"]
const EVO_STEP_STAT := 0.025          # +2.5% HP/ATK/DEF per evolution star (max +60% at Abyss 6)
## Duplicate hero cards (Game.copies) needed for the next gold star, by current star.
const STAR_COPIES := [0, 1, 1, 2, 2, 3, 0]
## Hero inventory (heroes + duplicate cards): base slots, +10 per expansion, price in gems.
const HERO_SLOTS_BASE := 100
const HERO_SLOTS_STEP := 10
const HERO_SLOTS_PRICE := 150
const HERO_SLOTS_MAX := 300

## Evo Crystals (item "star_stone") from dismantling one duplicate card, by rarity. A missing card in a
## rank-up can be paid with three times that many crystals, but only for half of the cards (Game.rank_pay):
## the rest must be real duplicates. SSR and rarer (a given SSR/UR hero is only ~0.2-0.6% per pull) may
## pay every card with crystals; for N / R / SR duplicates are common (5-15% per pull) so half must be real.
static func dismantle_crystals(rarity: String) -> int:
	return int(DUPE_SHARDS.get(rarity, 10))

static func copy_crystals(rarity: String) -> int:
	return 3 * dismantle_crystals(rarity)

static func all_cards_payable(rarity: String) -> bool:
	return rarity_rank(rarity) >= rarity_rank("SSR")

## Old hero-shard rewards ("shard:<id>" n) arrive as this many Evo Crystals (universal, so worth half).
static func shard_crystals(n: int) -> int:
	return (n + 1) / 2

static func evo_name(evo: int) -> String:
	return str(EVO_NAMES[clampi(evo, 0, MAX_EVO)])

static func evo_color(evo: int) -> Color:
	return Color(str(EVO_COLORS[clampi(evo, 0, MAX_EVO)]))
const MAX_BOND := 10
const MAX_DEPLOY := 5
const MAX_ROUNDS := 5
const MAX_SKILL_LV := 5

## Feature gating by player level (progressive disclosure for new players).
const FEATURE_UNLOCK := {"garden": 2, "minigame": 2, "gallery": 2, "dungeon": 3, "pass": 3, "friends": 4, "event": 4,
	"arena": 5, "worldboss": 5, "festival": 2, "bestiary": 2, "date": 4, "hunt": 12, "rift": 15, "room": 3, "photo": 2, "forge": 6, "tower": 6, "expedition": 6, "guild": 7, "messenger": 2, "kitchen": 3, "training": 4}
## Grid shown in the lobby MENU (route, icon, label).
const MENU_FEATURES := [
	["shop", "icon_shop", "Shop"], ["bag", "icon_bag", "Bag"], ["pass", "icon_pass", "Season Pass"],
	["dungeon", "icon_dungeon", "Dungeon"], ["arena", "icon_arena", "Arena"], ["tower", "icon_tower", "Tower"],
	["worldboss", "icon_boss", "World Boss"], ["hunt", "icon_combat_target", "Boss Hunt"], ["rift", "icon_awakening", "Starlight Rift"],
	["training", "icon_formation", "Training Ground"],
	["event", "icon_live_ops", "Event"], ["festival", "icon_festival", "Festival"], ["bestiary", "icon_boss", "Bestiary"],
	["expedition", "icon_afk", "Expedition"], ["garden", "icon_garden", "Garden"], ["room", "icon_room", "Private Room"], ["date", "icon_date", "Date"],
	["wardrobe", "item_skin_ticket", "Wardrobe"], ["guild", "icon_guild", "Guild"], ["friends", "icon_friends", "Friends"], ["gallery", "icon_codex", "Gallery"], ["settings", "icon_settings", "Settings"],
	["photo", "icon_zoom", "Photo Studio"], ["forge", "icon_equipment", "Forge"], ["dismantle", "icon_shards", "Dismantle"], ["messenger", "icon_messenger", "Messenger"], ["kitchen", "icon_kitchen", "Kitchen"],
]
## MENU sections (route lists, in display order). A route may be a hub key from MENU_HUBS.
const MENU_SECTIONS := [
	["BATTLE", ["challenges", "arena", "worldboss", "hunt", "rift"]],
	["EVENTS & BOND", ["events", "bond", "collection"]],
	["SHOP & SOCIAL", ["shop", "items", "dismantle", "guild", "friends", "settings"]],
]
## MENU hubs: one tile that opens a small menu of related features. key -> [icon, label, routes].
const MENU_HUBS := {
	"challenges": ["icon_dungeon", "Challenges", ["dungeon", "tower", "training"]],
	"events": ["icon_live_ops", "Events", ["event", "festival", "pass"]],
	"bond": ["icon_heart", "Bond", ["messenger", "date", "room", "kitchen", "garden", "expedition"]],
	"collection": ["icon_ticket", "Collection", ["gallery", "bestiary", "photo", "wardrobe"]],
	"items": ["icon_bag", "Bag & Forge", ["bag", "forge"]],
}
const MAX_AWAKEN := 5
const AWAKEN_STAT := 0.06          # +6% HP/ATK/DEF per awaken level
const AWAKEN_SHARDS := [40, 60, 80, 100, 120]

# ---------------------------------------------------------------- black market (daily rotating shop)
const MARKET_SIZE := 6
const MARKET_REFRESH_COST := 50
const MARKET_REFRESHES := 3
const MARKET_POOL := [
	{"give": {"summon_ticket": 2}, "price": 240, "cur": "gems", "w": 3},
	{"give": {"rune:atk:3": 1}, "price": 180, "cur": "gems", "w": 3},
	{"give": {"rune:crit:3": 1}, "price": 200, "cur": "gems", "w": 3},
	{"give": {"rune:hp:3": 1}, "price": 160, "cur": "gems", "w": 3},
	{"give": {"gear:weapon:SSR": 1}, "price": 450, "cur": "gems", "w": 1},
	{"give": {"gear:armor:SSR": 1}, "price": 450, "cur": "gems", "w": 1},
	{"give": {"skill_book": 3}, "price": 30000, "cur": "gold", "w": 4},
	{"give": {"star_stone": 10}, "price": 300, "cur": "gems", "w": 3},
	{"give": {"celestial_gem": 3}, "price": 20000, "cur": "gold", "w": 4},
	{"give": {"exp_potion": 10}, "price": 25000, "cur": "gold", "w": 5},
	{"give": {"gear_chest_ssr": 1}, "price": 380, "cur": "gems", "w": 2},
	{"give": {"rune_chest": 2}, "price": 300, "cur": "gems", "w": 2},
	{"give": {"energy_potion": 3}, "price": 90, "cur": "gems", "w": 4},
	{"give": {"oath_ring": 1}, "price": 1500, "cur": "gems", "w": 1},
]
const MARKET_SHARD_PRICE := {"N": 40, "R": 60, "SR": 120, "SSR": 260, "UR": 360, "LR": 480, "MR": 700, "GR": 1000, "OR": 1500}

## Role passives (always active in battle, both sides).
const PASSIVES := {
	"GUARD": {"name": "Iron Guard", "roles": ["TANK", "PALADIN", "KNIGHT"], "desc": "Takes 15% less damage."},
	"RAGE": {"name": "Battle Rage", "roles": ["WARRIOR"], "desc": "+8% ATK at the end of every round (max +40%)."},
	"PRECISION": {"name": "Precision", "roles": ["ASSASSIN"], "desc": "+20% Crit chance and stronger crits (x1.9)."},
	"ARCANE": {"name": "Arcane Pierce", "roles": ["MAGE", "WARLOCK"], "desc": "Ignores 25% of the target's DEF."},
	"HUNTER": {"name": "Hunter's Eye", "roles": ["RANGER"], "desc": "+20% damage to enemies outside the front line."},
	"GRACE": {"name": "Grace", "roles": ["HEALER", "BUFFER"], "desc": "End of round: heals the weakest ally for 6% of her Max HP."},
}

## Plain-language battle role for each class: [category tag, colour, one-line job description].
## Four broad classes for the Heroes filter.
const ROLE_GROUPS := ["TANK", "DPS", "MAGE", "SUPPORT"]
const ROLE_GROUP := {"TANK": "TANK", "KNIGHT": "TANK", "PALADIN": "TANK", "WARRIOR": "DPS", "ASSASSIN": "DPS", "RANGER": "DPS",
	"MAGE": "MAGE", "WARLOCK": "MAGE", "HEALER": "SUPPORT", "BUFFER": "SUPPORT"}
static func role_group(id: String) -> String:
	return str(ROLE_GROUP.get(role_of(id), "DPS"))

const ROLE_INFO := {
	"TANK": ["TANK", "#7fb8ff", "Front-line wall: soaks hits, shields allies and draws fire."],
	"KNIGHT": ["TANK", "#7fb8ff", "Armoured guard: holds the line and shields allies."],
	"PALADIN": ["TANK • SUPPORT", "#9fd8ff", "Holy guard: tanks damage and backs up allies."],
	"WARRIOR": ["FIGHTER", "#ff9a5c", "Battle fighter: steady damage that grows each round."],
	"ASSASSIN": ["ASSASSIN", "#ff5c8a", "Burst killer: high crits on priority targets."],
	"RANGER": ["FIGHTER • RANGED", "#9be36b", "Sharpshooter: hits the back line from afar."],
	"MAGE": ["MAGE", "#c58cff", "Spellcaster: arcane damage that pierces 25% DEF."],
	"WARLOCK": ["MAGE • CURSE", "#b06cff", "Dark caster: area damage plus debuffs."],
	"HEALER": ["SUPPORT • HEAL", "#6be0a0", "Keeps the team alive with heals and cleanses."],
	"BUFFER": ["SUPPORT • BUFF/DEBUFF", "#ffd479", "Empowers allies with buffs/shields and weakens foes."],
}

static func role_info(id: String) -> Array:
	var base: Array = ROLE_INFO.get(role_of(id), ["FIGHTER", "#ff9a5c", "Deals damage."])
	var rng_tag := "MELEE" if attack_range(id) == "melee" else "RANGED"
	return ["%s • %s" % [str(base[0]), rng_tag], base[1], base[2]]

# ---------------------------------------------------------------- enemy difficulty tiers (owner's sheet, 7 Dec 2026)
const ENEMY_TIER_ORDER := ["EASY", "NORMAL", "MIDDLE", "HARD", "ULTRA_HARD", "DEVIL", "DEMON_LORD", "DEMON_GOD", "EX_VOID"]
const ENEMY_TIER_NAME := {
	"EASY": "Easy",
	"NORMAL": "Normal",
	"MIDDLE": "Middle",
	"HARD": "Hard",
	"ULTRA_HARD": "Ultra Hard",
	"DEVIL": "Devil",
	"DEMON_LORD": "Demon Lord",
	"DEMON_GOD": "Demon God",
	"EX_VOID": "Ex Void",
}
const ENEMY_TIER_COLOR := {
	"EASY": Color("#9aa0ab"),        # grey
	"NORMAL": Color("#5fa8ff"),      # blue
	"MIDDLE": Color("#c77dff"),      # purple
	"HARD": Color("#ff9238"),        # orange
	"ULTRA_HARD": Color("#ff4747"),  # red
	"DEVIL": Color("#b0224e"),       # burgundy
	"DEMON_LORD": Color("#ff2f86"),  # magenta red
	"DEMON_GOD": Color("#262038"),   # black hologram
	"EX_VOID": Color("#120a24"),     # cosmic black
}

static func enemy_tier(id: String) -> String:
	var bid := base_id(id)
	return str(ENEMIES.get(bid, {}).get("tier", "NORMAL"))

static func enemy_tier_rank(t: String) -> int:
	var i := ENEMY_TIER_ORDER.find(t)
	return i if i >= 0 else 1

static func enemy_tier_name(id: String) -> String:
	var t := enemy_tier(id)
	return str(ENEMY_TIER_NAME.get(t, t.replace("_", " ").capitalize()))

static func enemy_tier_color(id: String) -> Color:
	var t := enemy_tier(id)
	return ENEMY_TIER_COLOR.get(t, Color("#5fa8ff"))

static func attack_range(id: String) -> String:
	var bid := base_id(id)
	if HEROES.has(bid):
		return str(HEROES[bid].get("range", "melee"))
	if ENEMIES.has(bid):
		return str(ENEMIES[bid].get("range", "melee"))
	return "melee"

static func passive_of(id: String) -> String:
	var r := role_of(id)
	for k in PASSIVES.keys():
		if r in PASSIVES[k]["roles"]:
			return k
	return ""

## Team synergy from the most common element group on a side.
static func synergy(ids: Array) -> Dictionary:
	var counts := {}
	for id in ids:
		var g: String = ELEMENT_GROUP.get(element_of(id), "LIGHT")
		counts[g] = int(counts.get(g, 0)) + 1
	var best := ""
	var n := 0
	for k in counts.keys():
		if int(counts[k]) > n:
			n = int(counts[k])
			best = k
	var bonus: float = [0.0, 0.0, 0.05, 0.10, 0.15, 0.20, 0.20][mini(n, 6)]
	return {"element": best, "count": n, "bonus": bonus, "distinct": counts.size()}

## Skill power scales +12% per skill level (damage, heal and DoT).
static func skill_at(skill: Dictionary, lv: int) -> Dictionary:
	if lv <= 1:
		return skill
	var s := skill.duplicate()
	var m := 1.0 + 0.12 * float(lv - 1)
	for k in ["mult", "heal", "burn"]:
		if s.has(k):
			s[k] = float(s[k]) * m
	return s

## Six combat elements. Some heroes display a sub-element (Ice, Lightning, Chaos)
## which maps onto one of these for the advantage wheel.
const ELEMENT_GROUP := {"FIRE": "FIRE", "WATER": "WATER", "ICE": "WATER", "WIND": "WIND", "LIGHTNING": "WIND", "EARTH": "EARTH", "LIGHT": "LIGHT", "DARK": "DARK", "CHAOS": "DARK"}
const ELEMENT_BEATS := {"FIRE": "WIND", "WIND": "EARTH", "EARTH": "WATER", "WATER": "FIRE", "LIGHT": "DARK", "DARK": "LIGHT"}
const ELEMENT_COLOR := {"FIRE": Color("#ff6b4a"), "WATER": Color("#4ab3ff"), "ICE": Color("#9fe3ff"), "WIND": Color("#5ee39a"), "LIGHTNING": Color("#b78cff"), "EARTH": Color("#d9a35b"), "LIGHT": Color("#ffe27a"), "DARK": Color("#b072ff"), "CHAOS": Color("#ff5fb4")}
const ELEMENT_ICON := {"FIRE": "elem_fire", "WATER": "elem_water", "ICE": "elem_water", "WIND": "elem_wind", "LIGHTNING": "elem_lightning", "EARTH": "elem_earth", "LIGHT": "elem_light", "DARK": "elem_dark", "CHAOS": "elem_dark"}

## Skill targeting (Brown Dust style):
##   aim  : "front" = closest enemy in the attacker's row (falls back to nearest row)
##          "back"  = furthest enemy in that row, "lowest" = lowest HP% enemy
##          "ally_lowest" / "ally_all" / "self" for supports
##   shape: cells hit relative to the aimed cell
##          single, pierce (target + behind), line (whole row), column, cross,
##          square (2x2 toward back/down), x (diagonals), all
const SHAPES := ["single", "pierce", "line", "column", "cross", "square", "x", "all"]

const HEROES := {
	# ---- Core & Launch Heroes (updated to 7 Dec 2026 Rarity, Role & Melee/Ranged spec)
	"fidelia": {"rarity": "SSR", "role": "TANK", "range": "melee", "hp": 2950, "atk": 135, "def": 142,
		"skill": {"name": "Tidal Bulwark", "aim": "front", "shape": "single", "mult": 1.1, "shield_self": 0.25,
		"taunt": 2, "desc": "Strikes the front enemy for 110% ATK and shields herself for 25% Max HP. Taunts enemies for 2 rounds."}},
	"lucidria": {"rarity": "UR", "role": "WARRIOR", "range": "melee", "hp": 2550, "atk": 250, "def": 108,
		"skill": {"name": "Ancient Mace Slam", "aim": "front", "shape": "pierce", "mult": 1.25, "stun": 0.35,
		"shield_self": 0.15, "desc": "Dashes in to smash the front enemy and behind for 125% ATK (35% Stun) and shields herself for 15% Max HP."}},
	"eurnipha": {"rarity": "SSR", "role": "MAGE", "range": "melee", "hp": 1880, "atk": 235, "def": 74,
		"skill": {"name": "Void Siphon", "aim": "front", "shape": "cross", "mult": 1.25, "drain": 0.4,
		"desc": "Closes in with an arcane cross siphon for 125% ATK, healing 40% of the damage dealt."}},
	"rumi": {"rarity": "N", "role": "MAGE", "range": "ranged", "hp": 1400, "atk": 210, "def": 50,
		"skill": {"name": "Crimson Exorcism", "aim": "back", "shape": "single", "mult": 1.6, "execute": 0.8,
		"desc": "Fires an exorcism talisman at the furthest enemy in her row for 160% ATK. +80% damage to targets under 35% HP."}},
	"mora": {"rarity": "SR", "role": "MAGE", "range": "ranged", "hp": 1520, "atk": 205, "def": 58,
		"skill": {"name": "Chronos Ring", "aim": "front", "shape": "column", "mult": 0.95,
		"desc": "Projects time-rings down the whole column of the front enemy for 95% ATK."}},
	"furu": {"rarity": "R", "role": "WARRIOR", "range": "melee", "hp": 1850, "atk": 185, "def": 78,
		"skill": {"name": "Radiant Halberd Strike", "aim": "front", "shape": "pierce", "mult": 1.25, "drain": 0.35,
		"desc": "Charges through the front enemy and behind with holy light for 125% ATK, healing herself for 35% of damage dealt."}},
	"glytta": {"rarity": "UR", "role": "WARRIOR", "range": "melee", "hp": 2400, "atk": 265, "def": 98,
		"skill": {"name": "Crystal Waltz", "aim": "front", "shape": "line", "mult": 1.15,
		"desc": "Dances through the entire enemy row with crystal blades for 115% ATK."}},
	"hyeonxa": {"rarity": "SSR", "role": "MAGE", "range": "ranged", "hp": 1680, "atk": 235, "def": 62,
		"skill": {"name": "Nine-Fang Venom", "aim": "front", "shape": "cross", "mult": 0.85, "burn": 0.3,
		"silence": 0.35, "desc": "Cross-shaped venom spell for 85% ATK. Poisons for 30% ATK each round (2 rounds). 35% chance to Silence."}},
	"scylla": {"rarity": "UR", "role": "ASSASSIN", "range": "melee", "hp": 1850, "atk": 305, "def": 68,
		"skill": {"name": "Kraken Ambush", "aim": "back", "shape": "single", "mult": 2.05, "crit_bonus": 0.3,
		"desc": "Ambushes the furthest enemy in her row for 205% ATK. +30% Crit chance."}},
	"lumeira": {"rarity": "R", "role": "MAGE", "range": "melee", "hp": 1620, "atk": 185, "def": 64,
		"skill": {"name": "Astral Wing Slash", "aim": "front", "shape": "column", "mult": 0.9, "team_atk": 0.15,
		"desc": "Sweeps her astral butterfly wings in melee across a column for 90% ATK and grants allies +15% ATK for 2 rounds."}},
	"gemora": {"rarity": "SSR", "role": "ASSASSIN", "range": "ranged", "hp": 1600, "atk": 255, "def": 58,
		"skill": {"name": "Void Railgun", "aim": "back", "shape": "line", "mult": 1.1, "crit_bonus": 0.25,
		"desc": "Snipes through the entire row from afar for 110% ATK. +25% Crit chance."}},
	"shina": {"rarity": "LR", "role": "ASSASSIN", "range": "melee", "hp": 2250, "atk": 335, "def": 82,
		"skill": {"name": "Dragonic Inferno", "aim": "front", "shape": "square", "mult": 1.4, "burn": 0.35, "crit_bonus": 0.2,
		"desc": "Blitzes a 2x2 area in dragonfire for 140% ATK (+20% Crit) and Burns for 35% ATK each round (2 rounds)."}},
	"xylia": {"rarity": "UR", "role": "ASSASSIN", "range": "melee", "hp": 1860, "atk": 308, "def": 70,
		"skill": {"name": "Pandemonium Blueprint", "aim": "back", "shape": "x", "mult": 1.45, "def_down": 0.25, "crit_bonus": 0.2,
		"desc": "Dashes in to carve an X-shaped demonic seal for 145% ATK (+20% Crit). Reduces DEF by 25% for 2 rounds."}},
	"micca": {"rarity": "MR", "role": "WARRIOR", "range": "melee", "hp": 2980, "atk": 325, "def": 118,
		"skill": {"name": "Pandora Unboxed", "aim": "front", "shape": "all", "mult": 0.95, "stun": 0.25,
		"desc": "Leaps into the fray and unleashes Pandora chaos on ALL enemies for 95% ATK. 25% chance to Stun each."}},
	"cthollia": {"rarity": "MR", "role": "WARRIOR", "range": "melee", "hp": 3080, "atk": 320, "def": 122,
		"skill": {"name": "Abyssal Maelstrom", "aim": "front", "shape": "cross", "mult": 1.3, "stun": 0.25, "drain": 0.25,
		"desc": "Crashes into a cross-shaped maelstrom for 130% ATK (25% Freeze) and drains 25% of damage dealt."}},
	"valeria": {"rarity": "UR", "role": "WARRIOR", "range": "melee", "hp": 2650, "atk": 258, "def": 112,
		"skill": {"name": "Frostvale Judgement", "aim": "front", "shape": "column", "mult": 1.15, "stun": 0.35, "shield_self": 0.2,
		"desc": "Cleaves a whole column with frost steel for 115% ATK (35% Freeze) and shields herself for 20% Max HP."}},
	"eropatra": {"rarity": "UR", "role": "MAGE", "range": "ranged", "hp": 1920, "atk": 305, "def": 72,
		"skill": {"name": "Serpent Empress Curse", "aim": "back", "shape": "pierce", "mult": 1.85, "burn": 0.3,
		"heal_block": 1, "desc": "Casts twin serpent flames through the furthest enemy (and behind) for 185% ATK, Burning and blocking healing for 2 rounds."}},
	# ---- November 2026 heroes
	"abadonia": {"rarity": "LR", "role": "WARRIOR", "range": "melee", "hp": 2920, "atk": 298, "def": 120,
		"skill": {"name": "Lion Sovereign's Charge", "aim": "front", "shape": "pierce", "mult": 1.45, "shield_self": 0.2, "stun": 0.25,
		"desc": "Rides through the front enemy and behind for 145% ATK (25% Stun) and gains a 20% Max HP shield."}},
	"atalanta": {"rarity": "SSR", "role": "ASSASSIN", "range": "melee", "hp": 1780, "atk": 272, "def": 64,
		"skill": {"name": "Thunderstep Dash", "aim": "back", "shape": "pierce", "mult": 1.85, "crit_bonus": 0.25,
		"desc": "Lightning-dashes to the furthest enemy in her row (and behind) for 185% ATK. +25% Crit chance."}},
	"kali": {"rarity": "UR", "role": "ASSASSIN", "range": "melee", "hp": 1920, "atk": 308, "def": 72,
		"skill": {"name": "Hundred Blade Rain", "aim": "front", "shape": "line", "mult": 1.2, "def_down": 0.2, "crit_bonus": 0.2,
		"desc": "Flashes across the whole row with a hundred blades for 120% ATK (+20% Crit) and lowers DEF by 20%."}},
	"zennyo": {"rarity": "SSR", "role": "MAGE", "range": "ranged", "hp": 1820, "atk": 255, "def": 68,
		"skill": {"name": "Ryuo Dragon Parade", "aim": "front", "shape": "all", "mult": 0.85, "burn": 0.2,
		"desc": "Her dragon brood scorches ALL enemies from afar for 85% ATK and Burns them for 2 rounds."}},
	"aqua": {"rarity": "SR", "role": "HEALER", "range": "ranged", "hp": 1820, "atk": 165, "def": 78,
		"skill": {"name": "Chalice of the Tides", "aim": "ally_all", "shape": "all", "heal": 1.0,
		"revive": 0.3, "cleanse": true, "desc": "Pours the holy chalice, healing every ally for 100% ATK. Once per battle, revives a fallen ally with 30% HP. Cleanses debuffs."}},
	"rubby": {"rarity": "SSR", "role": "ASSASSIN", "range": "ranged", "hp": 1580, "atk": 252, "def": 56,
		"skill": {"name": "Big Bang Ballad", "aim": "back", "shape": "square", "mult": 1.15, "burn": 0.25, "crit_bonus": 0.2,
		"desc": "Hurls precision bomb-friends onto a 2x2 backline area for 115% ATK (+20% Crit) and Burns for 2 rounds."}},
	"schylua": {"rarity": "SSR", "role": "WARRIOR", "range": "melee", "hp": 2250, "atk": 232, "def": 92,
		"skill": {"name": "Glacial Reap", "aim": "front", "shape": "line", "mult": 1.05, "stun": 0.25,
		"heal_block": 1, "desc": "An ice scythe sweep across the whole row for 105% ATK. 25% chance to Freeze. Blocks healing for 2 rounds."}},
	"vexira": {"rarity": "N", "role": "MAGE", "range": "ranged", "hp": 1520, "atk": 205, "def": 58,
		"skill": {"name": "Charm of Ruin", "aim": "front", "shape": "cross", "mult": 0.8, "def_down": 0.3,
		"silence": 0.4, "desc": "Cross-shaped imp swarm for 80% ATK. Charmed enemies lose 30% DEF for 2 rounds. 40% chance to Silence."}},
	"siv": {"rarity": "SSR", "role": "ASSASSIN", "range": "melee", "hp": 1820, "atk": 265, "def": 68,
		"skill": {"name": "Thunder Tap", "aim": "back", "shape": "pierce", "mult": 1.65, "stun": 0.3, "crit_bonus": 0.2,
		"desc": "Rocket-leaps to hammer the backline enemy and behind for 165% ATK (+20% Crit, 30% Stun)."}},
	"sven": {"rarity": "LR", "role": "ASSASSIN", "range": "melee", "hp": 2180, "atk": 328, "def": 80,
		"skill": {"name": "Rift Cleaver", "aim": "back", "shape": "column", "mult": 1.25, "crit_bonus": 0.25, "execute": 0.5,
		"desc": "Shadow-steps to cleave an enemy column for 125% ATK (+25% Crit, +50% to foes under 35% HP)."}},
	# ---- 4 November 2026 heroes
	"angela": {"rarity": "LR", "role": "ASSASSIN", "range": "melee", "hp": 2220, "atk": 332, "def": 82,
		"skill": {"name": "Seraph's Verdict", "aim": "back", "shape": "column", "mult": 1.3, "team_atk": 0.15, "crit_bonus": 0.2,
		"desc": "Dives from heaven to smite an enemy column for 130% ATK (+20% Crit) and raises all allies' ATK by 15%."}},
	"kara": {"rarity": "UR", "role": "ASSASSIN", "range": "melee", "hp": 1850, "atk": 318, "def": 66,
		"skill": {"name": "Phoenix Harvest", "aim": "back", "shape": "single", "mult": 2.2, "burn": 0.35, "crit_bonus": 0.25,
		"desc": "Twin scythes reap the furthest enemy for 220% ATK and set her ablaze (35% ATK burn). +25% Crit chance."}},
	"mei": {"rarity": "UR", "role": "ASSASSIN", "range": "melee", "hp": 1950, "atk": 310, "def": 72,
		"skill": {"name": "Crimson Moon Slash", "aim": "front", "shape": "square", "mult": 1.35, "def_down": 0.25, "crit_bonus": 0.2,
		"desc": "A blood-red katana flash hits a 2x2 area for 135% ATK (+20% Crit) and lowers DEF by 25% for 2 rounds."}},
	"ninger": {"rarity": "UR", "role": "BUFFER", "range": "ranged", "hp": 2150, "atk": 215, "def": 92,
		"skill": {"name": "Rain of Golden Fortune", "aim": "ally_all", "shape": "all", "heal": 0.45, "team_atk": 0.25, "shield_team": 0.15, "cleanse": true,
		"desc": "Showers every ally in lucky coins: +25% ATK for 2 rounds, 15% Max HP shield, 45% ATK heal and Cleanse."}},
	"luby": {"rarity": "LR", "role": "ASSASSIN", "range": "melee", "hp": 2120, "atk": 330, "def": 78,
		"skill": {"name": "Mecha-Cat Pounce", "aim": "back", "shape": "cross", "mult": 1.4, "stun": 0.25, "crit_bonus": 0.2,
		"desc": "Her mecha cat pounces on the furthest enemy in a cross for 140% ATK (25% Stun). +20% Crit chance."}},
	"spimei": {"rarity": "UR", "role": "WARRIOR", "range": "ranged", "hp": 2250, "atk": 265, "def": 88,
		"skill": {"name": "Scarlet Drone Swarm", "aim": "back", "shape": "all", "mult": 0.72, "burn": 0.2,
		"desc": "Her spider-drones strafe EVERY enemy from afar for 72% ATK and leave them burning (20% ATK)."}},
	# ---- 8 November 2026 heroes
	"gala": {"rarity": "UR", "role": "MAGE", "range": "ranged", "hp": 1900, "atk": 292, "def": 70,
		"skill": {"name": "Nebula Parasol", "aim": "front", "shape": "all", "mult": 0.82, "burn": 0.25,
		"desc": "Her lava-octopus parasol erupts over EVERY enemy for 82% ATK and sets them burning (25% ATK)."}},
	"morana": {"rarity": "LR", "role": "HEALER", "range": "ranged", "hp": 2450, "atk": 225, "def": 98,
		"skill": {"name": "Black Mass Benediction", "aim": "ally_all", "shape": "all", "heal": 1.05, "shield_team": 0.12, "cleanse": true,
		"desc": "A forbidden hymn heals every ally for 105% ATK, grants a 12% Max HP shield and cleanses debuffs."}},
	"seraph": {"rarity": "LR", "role": "BUFFER", "range": "melee", "hp": 2480, "atk": 265, "def": 102,
		"skill": {"name": "Thousand-Eye Judgement", "aim": "front", "shape": "cross", "mult": 1.15, "team_atk": 0.25, "def_down": 0.25, "stun": 0.2,
		"desc": "Descends in melee to smite a cross for 115% ATK (20% Stun, -25% DEF) while blessing all allies with +25% ATK."}},
	"tamo": {"rarity": "LR", "role": "WARRIOR", "range": "melee", "hp": 2880, "atk": 302, "def": 115,
		"skill": {"name": "Nine-Tail Greatsword", "aim": "front", "shape": "line", "mult": 1.35, "burn": 0.2, "def_down": 0.2,
		"desc": "A foxfire greatsword sweep hits the enemy row for 135% ATK, Burns (20% ATK) and lowers DEF by 20%."}},
	# ---- 19 November 2026 heroes
	"aura": {"rarity": "UR", "role": "ASSASSIN", "range": "ranged", "hp": 1780, "atk": 298, "def": 64,
		"skill": {"name": "Starbow Ring Volley", "aim": "back", "shape": "column", "mult": 1.15, "crit_bonus": 0.25, "stun": 0.15,
		"desc": "Arcane rings guide her arrows down the furthest column for 115% ATK (15% Freeze). +25% Crit chance."}},
	"fuji": {"rarity": "SSR", "role": "HEALER", "range": "melee", "hp": 2050, "atk": 185, "def": 86,
		"skill": {"name": "Scarlet Injection", "aim": "ally_all", "shape": "all", "heal": 0.9, "cleanse": true,
		"desc": "Rushes in with her giant syringe of medicine, healing every ally for 90% ATK and cleansing debuffs."}},
	"kyra": {"rarity": "LR", "role": "MAGE", "range": "ranged", "hp": 2180, "atk": 318, "def": 80,
		"skill": {"name": "Jadeflame Gravity", "aim": "front", "shape": "all", "mult": 0.88, "def_down": 0.25, "silence": 0.3,
		"desc": "Oni jadefire crushes ALL enemies from afar for 88% ATK, lowering DEF by 25% for 2 rounds (30% Silence)."}},
	"sharas": {"rarity": "UR", "role": "WARRIOR", "range": "melee", "hp": 2480, "atk": 282, "def": 96,
		"skill": {"name": "Twin Chainsaw Inferno", "aim": "front", "shape": "line", "mult": 1.22, "burn": 0.2, "heal_block": 1,
		"desc": "Two blazing chainsaws rip through the row for 122% ATK, Burn (20% ATK) and block healing for 2 rounds."}},
	"toka": {"rarity": "SSR", "role": "WARRIOR", "range": "melee", "hp": 2250, "atk": 240, "def": 88,
		"skill": {"name": "Blazing Uppercut", "aim": "front", "shape": "pierce", "mult": 1.5, "stun": 0.25, "burn": 0.15,
		"desc": "A flaming one-two through the front enemy and behind for 150% ATK (25% Stun, Burns for 2 rounds)."}},
	"tora": {"rarity": "SSR", "role": "WARRIOR", "range": "melee", "hp": 2280, "atk": 248, "def": 88,
		"skill": {"name": "Jade Dragon Split", "aim": "front", "shape": "cross", "mult": 1.2, "crit_bonus": 0.2,
		"desc": "A high-kick sword dance hits a cross of enemies in melee for 120% ATK. +20% Crit chance."}},
	"tsundae": {"rarity": "SR", "role": "MAGE", "range": "ranged", "hp": 1580, "atk": 212, "def": 56,
		"skill": {"name": "Azure Flame Burst", "aim": "front", "shape": "square", "mult": 1.05, "burn": 0.25,
		"desc": "Blue-and-gold fire bursts over a 2x2 area for 105% ATK and Burns for 2 rounds. ...Not that she did it for you."}},
	"vila": {"rarity": "SR", "role": "MAGE", "range": "melee", "hp": 1720, "atk": 225, "def": 64,
		"skill": {"name": "Crimson Wing Encore", "aim": "front", "shape": "cross", "mult": 1.15, "drain": 0.3,
		"desc": "Sweeps in with blazing wings over a cross of enemies for 115% ATK and drains 30% of damage as HP."}},
	"yumi": {"rarity": "UR", "role": "ASSASSIN", "range": "melee", "hp": 2050, "atk": 302, "def": 76,
		"skill": {"name": "Bunny Hammer Ambush", "aim": "back", "shape": "column", "mult": 1.2, "stun": 0.3, "crit_bonus": 0.2,
		"desc": "Leaps onto the backline column with a giant hammer smash for 120% ATK (+20% Crit, 30% Stun)."}},
	# ---- 7 December 2026 heroes (21 New Heroes)
	"zara": {"rarity": "OR", "role": "ASSASSIN", "range": "melee", "hp": 2850, "atk": 430, "def": 110,
		"skill": {"name": "Void Singularity", "aim": "back", "shape": "all", "mult": 1.25, "def_down": 0.3, "crit_bonus": 0.3, "execute": 0.6,
		"desc": "Steps through the Void to slash ALL enemies for 125% ATK (+30% Crit, +60% under 35% HP) and shatters DEF by 30%."}},
	"bellona": {"rarity": "MR", "role": "TANK", "range": "melee", "hp": 3850, "atk": 215, "def": 185,
		"skill": {"name": "Iron Citadel Bulwark", "aim": "front", "shape": "line", "mult": 1.05, "shield_self": 0.3, "shield_team": 0.15, "taunt": 2,
		"desc": "Smashes the front row for 105% ATK, shields herself for 30% Max HP and all allies for 15% Max HP, and Taunts for 2 rounds."}},
	"helia": {"rarity": "MR", "role": "WARRIOR", "range": "melee", "hp": 3150, "atk": 335, "def": 125,
		"skill": {"name": "Solar Dawn Judgement", "aim": "front", "shape": "cross", "mult": 1.35, "burn": 0.35, "team_atk": 0.15,
		"desc": "Blazes into a cross of enemies for 135% ATK, Burns for 35% ATK (2 rounds), and grants all allies +15% ATK."}},
	"sirenna": {"rarity": "MR", "role": "WARRIOR", "range": "ranged", "hp": 2950, "atk": 325, "def": 115,
		"skill": {"name": "Abyssal Siren Aria", "aim": "front", "shape": "all", "mult": 0.95, "silence": 0.3, "atk_down": 0.2,
		"desc": "Projects tidal soundwaves across ALL enemies for 95% ATK, lowering their ATK by 20% for 2 rounds (30% Silence)."}},
	"asmodea": {"rarity": "LR", "role": "WARRIOR", "range": "melee", "hp": 2820, "atk": 302, "def": 112,
		"skill": {"name": "Crimson Sin Cataclysm", "aim": "front", "shape": "square", "mult": 1.35, "burn": 0.3, "drain": 0.3,
		"desc": "Cleaves a 2x2 area in crimson sinfire for 135% ATK, Burns for 30% ATK, and drains 30% of damage dealt as HP."}},
	"azazela": {"rarity": "LR", "role": "WARRIOR", "range": "melee", "hp": 2760, "atk": 306, "def": 108,
		"skill": {"name": "Fallenstar Reaper", "aim": "front", "shape": "line", "mult": 1.3, "heal_block": 1, "execute": 0.5,
		"desc": "Reaps across the enemy row for 130% ATK (+50% to foes under 35% HP) and blocks healing for 2 rounds."}},
	"cassia": {"rarity": "LR", "role": "ASSASSIN", "range": "melee", "hp": 2150, "atk": 335, "def": 80,
		"skill": {"name": "Phantom Rose Finale", "aim": "back", "shape": "pierce", "mult": 1.95, "crit_bonus": 0.25, "def_down": 0.25,
		"desc": "Lunges through the backline target and behind for 195% ATK (+25% Crit) and lowers DEF by 25%."}},
	"lumina": {"rarity": "LR", "role": "ASSASSIN", "range": "melee", "hp": 2240, "atk": 340, "def": 82,
		"skill": {"name": "Lumina Starlight Cleave", "aim": "front", "shape": "column", "mult": 1.35, "crit_bonus": 0.25, "stun": 0.2,
		"desc": "Cleaves a starlight arc down an entire column for 135% ATK (+25% Crit, 20% Stun)."}},
	"mashiro": {"rarity": "LR", "role": "MAGE", "range": "melee", "hp": 2300, "atk": 316, "def": 88,
		"skill": {"name": "Frostblossom Spellblade", "aim": "front", "shape": "cross", "mult": 1.25, "stun": 0.35, "atk_down": 0.2,
		"desc": "Dashes in with an icy spellblade cross for 125% ATK (35% Freeze) and chills enemy ATK by 20%."}},
	"ru": {"rarity": "LR", "role": "ASSASSIN", "range": "melee", "hp": 2060, "atk": 345, "def": 76,
		"skill": {"name": "Shadowfang Instant Kill", "aim": "lowest", "shape": "single", "mult": 2.3, "crit_bonus": 0.3, "execute": 0.6,
		"desc": "Strikes the weakest enemy from their shadow for 230% ATK (+30% Crit, +60% under 35% HP)."}},
	"stella": {"rarity": "LR", "role": "TANK", "range": "melee", "hp": 3520, "atk": 195, "def": 170,
		"skill": {"name": "Celestial Aegis Formation", "aim": "front", "shape": "column", "mult": 1.0, "shield_self": 0.25, "shield_team": 0.15, "taunt": 2,
		"desc": "Strikes the front column for 100% ATK, raises a 25% Max HP personal shield and 15% team shield, and Taunts for 2 rounds."}},
	"yume": {"rarity": "LR", "role": "ASSASSIN", "range": "melee", "hp": 2150, "atk": 332, "def": 78,
		"skill": {"name": "Dreamweaver Mirage", "aim": "back", "shape": "x", "mult": 1.4, "silence": 0.35, "stun": 0.25,
		"desc": "Slices an X-shaped dream mirage onto the backline for 140% ATK (35% Silence, 25% Sleep/Stun)."}},
	"kazumi": {"rarity": "UR", "role": "WARRIOR", "range": "ranged", "hp": 2350, "atk": 272, "def": 92,
		"skill": {"name": "Stormwind Gunblade Volley", "aim": "front", "shape": "line", "mult": 1.15, "crit_bonus": 0.2, "def_down": 0.2,
		"desc": "Fires stormwind gunblade shells across the row for 115% ATK (+20% Crit) and shreds 20% DEF."}},
	"lunar": {"rarity": "UR", "role": "ASSASSIN", "range": "melee", "hp": 1900, "atk": 315, "def": 70,
		"skill": {"name": "Crescent Eclipse Hunt", "aim": "back", "shape": "pierce", "mult": 1.85, "crit_bonus": 0.25, "silence": 0.3,
		"desc": "Moonshadow dash through the furthest enemy for 185% ATK (+25% Crit, 30% Silence)."}},
	"noel": {"rarity": "UR", "role": "MAGE", "range": "melee", "hp": 2050, "atk": 286, "def": 80,
		"skill": {"name": "Winter Rune Blizzard", "aim": "front", "shape": "square", "mult": 1.2, "stun": 0.3, "def_down": 0.2,
		"desc": "Skates in to detonate winter runes over a 2x2 area for 120% ATK (30% Freeze, -20% DEF)."}},
	"osuri": {"rarity": "UR", "role": "ASSASSIN", "range": "melee", "hp": 1880, "atk": 318, "def": 68,
		"skill": {"name": "Jade Lotus Shadow Slash", "aim": "lowest", "shape": "single", "mult": 2.15, "crit_bonus": 0.25, "heal_block": 1,
		"desc": "Silently strikes the weakest enemy for 215% ATK (+25% Crit) and blocks healing for 2 rounds."}},
	"scarlet": {"rarity": "UR", "role": "ASSASSIN", "range": "ranged", "hp": 1780, "atk": 320, "def": 64,
		"skill": {"name": "Imperial Crimson Shot", "aim": "back", "shape": "pierce", "mult": 1.9, "crit_bonus": 0.35, "execute": 0.5,
		"desc": "High-calibre crimson round pierces the backline for 190% ATK (+35% Crit, +50% under 35% HP)."}},
	"sora": {"rarity": "UR", "role": "ASSASSIN", "range": "melee", "hp": 1920, "atk": 312, "def": 70,
		"skill": {"name": "Duskwing Thunder Dive", "aim": "back", "shape": "cross", "mult": 1.35, "stun": 0.25, "crit_bonus": 0.2,
		"desc": "Dives in violet lightning onto the backline in a cross for 135% ATK (25% Stun, +20% Crit)."}},
	"maxima": {"rarity": "SSR", "role": "TANK", "range": "melee", "hp": 3080, "atk": 155, "def": 148,
		"skill": {"name": "Titanium Fortress Slam", "aim": "front", "shape": "single", "mult": 1.15, "shield_self": 0.28, "taunt": 2, "stun": 0.25,
		"desc": "Slams the front enemy for 115% ATK (25% Stun), gains a 28% Max HP shield, and Taunts for 2 rounds."}},
	"miyu": {"rarity": "SSR", "role": "BUFFER", "range": "ranged", "hp": 1920, "atk": 178, "def": 82,
		"skill": {"name": "Starsong Harmony", "aim": "ally_all", "shape": "all", "heal": 0.4, "team_atk": 0.22, "shield_team": 0.12, "cleanse": true,
		"desc": "Cheers every ally with starlight harmony: +22% ATK for 2 rounds, 12% Max HP shield, 40% ATK heal, and Cleanse."}},
	"mona": {"rarity": "SSR", "role": "MAGE", "range": "ranged", "hp": 1760, "atk": 248, "def": 66,
		"skill": {"name": "Astral Mirror Reflection", "aim": "front", "shape": "x", "mult": 1.05, "def_down": 0.25, "silence": 0.25,
		"desc": "Cascades astral mirror tides in an X pattern for 105% ATK, lowering DEF by 25% (25% Silence)."}},
}

const ENEMIES := {
	# ---- EASY TIER (grey)
	"slime": {"tier": "EASY", "role": "WARRIOR", "range": "melee", "hp": 1350, "atk": 95, "def": 68,
		"skill": {"name": "Gel Crush", "aim": "front", "shape": "single", "mult": 1.05}},
	"nagini": {"tier": "EASY", "role": "BUFFER", "range": "ranged", "hp": 1260, "atk": 105, "def": 56,
		"skill": {"name": "Still-Lake Gaze", "aim": "front", "shape": "column", "mult": 0.75, "def_down": 0.2, "team_atk": 0.15}},
	"liewom": {"tier": "EASY", "role": "BUFFER", "range": "melee", "hp": 1280, "atk": 102, "def": 58,
		"skill": {"name": "Sporebloom Haze", "aim": "front", "shape": "cross", "mult": 0.75, "atk_down": 0.2, "team_atk": 0.15}},
	"pixie": {"tier": "EASY", "role": "HEALER", "range": "ranged", "hp": 1220, "atk": 108, "def": 55,
		"skill": {"name": "Dewdrop Fairy Heal", "aim": "ally_all", "shape": "all", "heal": 0.65, "cleanse": true}},
	"sl_013": {"tier": "EASY", "role": "TANK", "range": "melee", "hp": 1680, "atk": 88, "def": 96,
		"skill": {"name": "Sentinel Pulse Guard", "aim": "front", "shape": "single", "mult": 1.0, "shield_self": 0.2, "taunt": 1}},

	# ---- NORMAL TIER (blue)
	"ex_nymph": {"tier": "NORMAL", "role": "ASSASSIN", "range": "melee", "hp": 1320, "atk": 148, "def": 48,
		"skill": {"name": "Thorn Ambush", "aim": "back", "shape": "line", "mult": 0.85, "crit_bonus": 0.2}},
	"eroghost": {"tier": "NORMAL", "role": "MAGE", "range": "ranged", "hp": 1360, "atk": 162, "def": 50,
		"skill": {"name": "Phantom Rend", "aim": "back", "shape": "single", "mult": 1.45}},
	"gumi_wolf": {"tier": "NORMAL", "role": "WARRIOR", "range": "melee", "hp": 1620, "atk": 152, "def": 72,
		"skill": {"name": "Foxfire Pounce", "aim": "front", "shape": "cross", "mult": 0.85, "burn": 0.2}},
	"kurenai": {"tier": "NORMAL", "role": "ASSASSIN", "range": "melee", "hp": 1420, "atk": 168, "def": 55,
		"skill": {"name": "Mantis Guillotine", "aim": "back", "shape": "single", "mult": 1.45, "execute": 0.6}},
	"rin": {"tier": "NORMAL", "role": "ASSASSIN", "range": "ranged", "hp": 1380, "atk": 166, "def": 52,
		"skill": {"name": "Azure Venom Barb", "aim": "back", "shape": "line", "mult": 0.85, "heal_block": 1}},
	"roza": {"tier": "NORMAL", "role": "ASSASSIN", "range": "ranged", "hp": 1360, "atk": 172, "def": 50,
		"skill": {"name": "Gilded Barrage", "aim": "back", "shape": "pierce", "mult": 1.1, "crit_bonus": 0.3}},
	"snuki": {"tier": "NORMAL", "role": "MAGE", "range": "melee", "hp": 1460, "atk": 160, "def": 58,
		"skill": {"name": "Snowtail Mirage", "aim": "front", "shape": "cross", "mult": 0.9, "stun": 0.2}},

	# ---- MIDDLE TIER (purple)
	"slarkoi": {"tier": "MIDDLE", "role": "ASSASSIN", "range": "melee", "hp": 1860, "atk": 184, "def": 76,
		"skill": {"name": "Mummy Wrap", "aim": "back", "shape": "pierce", "mult": 1.15, "stun": 0.2}},
	"serpentia": {"tier": "MIDDLE", "role": "WARRIOR", "range": "ranged", "hp": 2050, "atk": 180, "def": 86,
		"skill": {"name": "Flame-Scale Coil", "aim": "front", "shape": "square", "mult": 0.9, "burn": 0.2}},
	"anthis": {"tier": "MIDDLE", "role": "WARRIOR", "range": "melee", "hp": 1960, "atk": 186, "def": 80,
		"skill": {"name": "Moonpowder Dive", "aim": "front", "shape": "cross", "mult": 0.95, "crit_bonus": 0.2}},
	"dra": {"tier": "MIDDLE", "role": "WARRIOR", "range": "melee", "hp": 2120, "atk": 188, "def": 88,
		"skill": {"name": "Drake Claw Rush", "aim": "front", "shape": "pierce", "mult": 1.2, "burn": 0.15}},

	# ---- HARD TIER (orange)
	"evy_blood_sage": {"tier": "HARD", "role": "MAGE", "range": "ranged", "hp": 2120, "atk": 208, "def": 78,
		"skill": {"name": "Blood Rite", "aim": "front", "shape": "column", "mult": 0.95, "drain": 0.35}},
	"svormentis": {"tier": "HARD", "role": "WARRIOR", "range": "melee", "hp": 2560, "atk": 202, "def": 106,
		"skill": {"name": "Devouring Maw", "aim": "front", "shape": "single", "mult": 1.35, "drain": 0.4}},
	"voodoo": {"tier": "HARD", "role": "ASSASSIN", "range": "melee", "hp": 1960, "atk": 218, "def": 72,
		"skill": {"name": "Stitched Dance", "aim": "back", "shape": "single", "mult": 1.55, "def_down": 0.25}},
	"cow_girl": {"tier": "HARD", "role": "WARRIOR", "range": "melee", "hp": 2520, "atk": 206, "def": 102,
		"skill": {"name": "Meadow Log Smash", "aim": "front", "shape": "single", "mult": 1.4, "stun": 0.3}},

	# ---- ULTRA HARD TIER (red)
	"ygg_naar": {"tier": "ULTRA_HARD", "role": "MAGE", "range": "ranged", "hp": 2860, "atk": 236, "def": 106,
		"skill": {"name": "Primordial Gaze", "aim": "front", "shape": "all", "mult": 0.72, "stun": 0.2}},
	"hairly": {"tier": "ULTRA_HARD", "role": "MAGE", "range": "ranged", "hp": 2520, "atk": 240, "def": 94,
		"skill": {"name": "Shadow Tress Bind", "aim": "front", "shape": "cross", "mult": 0.98, "silence": 0.3}},
	"ymir": {"tier": "ULTRA_HARD", "role": "MAGE", "range": "melee", "hp": 2760, "atk": 234, "def": 108,
		"skill": {"name": "Bone Throne Crush", "aim": "front", "shape": "column", "mult": 1.05, "stun": 0.25}},
	"lizamorph": {"tier": "ULTRA_HARD", "role": "WARRIOR", "range": "melee", "hp": 2960, "atk": 228, "def": 118,
		"skill": {"name": "Shadow Crawl", "aim": "front", "shape": "cross", "mult": 0.95, "silence": 0.25}},
	"skelinch": {"tier": "ULTRA_HARD", "role": "WARRIOR", "range": "melee", "hp": 2860, "atk": 236, "def": 112,
		"skill": {"name": "Hellfire Gauntlets", "aim": "front", "shape": "pierce", "mult": 1.25, "burn": 0.25}},
	"cleara": {"tier": "ULTRA_HARD", "role": "BUFFER", "range": "melee", "hp": 2650, "atk": 216, "def": 105,
		"skill": {"name": "Curse of the Gilded Tomb", "aim": "front", "shape": "column", "mult": 0.9, "def_down": 0.25, "team_atk": 0.2}},
	"graeae": {"tier": "ULTRA_HARD", "role": "WARRIOR", "range": "melee", "hp": 3020, "atk": 226, "def": 120,
		"skill": {"name": "Hungering Wrappings", "aim": "front", "shape": "single", "mult": 1.35, "drain": 0.45}},
	"lolth": {"tier": "ULTRA_HARD", "role": "TANK", "range": "melee", "hp": 3520, "atk": 196, "def": 150,
		"skill": {"name": "Web of a Thousand Whispers", "aim": "front", "shape": "all", "mult": 0.65, "silence": 0.2, "shield_self": 0.22, "taunt": 2}},
	"nox": {"tier": "ULTRA_HARD", "role": "ASSASSIN", "range": "melee", "hp": 2550, "atk": 248, "def": 95,
		"skill": {"name": "Midnight Engulf", "aim": "back", "shape": "cross", "mult": 1.05, "drain": 0.35}},
	"octavia": {"tier": "ULTRA_HARD", "role": "TANK", "range": "ranged", "hp": 3560, "atk": 194, "def": 152,
		"skill": {"name": "Abyssal Coil", "aim": "front", "shape": "square", "mult": 0.85, "silence": 0.25, "shield_self": 0.22, "taunt": 2}},
	"xaniyus": {"tier": "ULTRA_HARD", "role": "WARRIOR", "range": "melee", "hp": 2900, "atk": 234, "def": 115,
		"skill": {"name": "Lashing Tide", "aim": "front", "shape": "cross", "mult": 0.98, "stun": 0.22}},
	"bona": {"tier": "ULTRA_HARD", "role": "BUFFER", "range": "melee", "hp": 2620, "atk": 218, "def": 102,
		"skill": {"name": "Marionette Curse Encore", "aim": "front", "shape": "x", "mult": 0.9, "atk_down": 0.2, "team_atk": 0.2, "silence": 0.25}},
	"gilda": {"tier": "ULTRA_HARD", "role": "WARRIOR", "range": "melee", "hp": 2950, "atk": 238, "def": 115,
		"skill": {"name": "Gilded Heresy Lance", "aim": "front", "shape": "pierce", "mult": 1.32, "def_down": 0.2}},
	"sol": {"tier": "ULTRA_HARD", "role": "TANK", "range": "melee", "hp": 3650, "atk": 198, "def": 158,
		"skill": {"name": "Sunforged Aegis Burst", "aim": "front", "shape": "line", "mult": 0.9, "shield_self": 0.25, "shield_team": 0.12, "taunt": 2}},
	"vaelith_nova": {"tier": "ULTRA_HARD", "role": "WARRIOR", "range": "melee", "hp": 3000, "atk": 242, "def": 114,
		"skill": {"name": "Supernova Breaker", "aim": "front", "shape": "square", "mult": 1.15, "burn": 0.25}},
	"wyrm": {"tier": "ULTRA_HARD", "role": "BUFFER", "range": "ranged", "hp": 2750, "atk": 220, "def": 108,
		"skill": {"name": "Abyssal Rune Breath", "aim": "front", "shape": "line", "mult": 0.92, "def_down": 0.25, "team_atk": 0.22, "stun": 0.2}},
	"yvar": {"tier": "ULTRA_HARD", "role": "MAGE", "range": "melee", "hp": 2660, "atk": 242, "def": 98,
		"skill": {"name": "Frostpyre Runestorm", "aim": "front", "shape": "cross", "mult": 1.08, "burn": 0.2, "stun": 0.2}},

	# ---- DEVIL TIER (burgundy)
	"scomantis": {"tier": "DEVIL", "role": "WARRIOR", "range": "melee", "hp": 3350, "atk": 268, "def": 128,
		"skill": {"name": "Emerald Sting", "aim": "front", "shape": "pierce", "mult": 1.38, "burn": 0.3}},
	"octra": {"tier": "DEVIL", "role": "ASSASSIN", "range": "ranged", "hp": 3050, "atk": 286, "def": 108,
		"skill": {"name": "Abyss Beast Maw", "aim": "back", "shape": "cross", "mult": 1.15, "silence": 0.3, "crit_bonus": 0.2}},
	"amatera": {"tier": "DEVIL", "role": "MAGE", "range": "melee", "hp": 3120, "atk": 278, "def": 112,
		"skill": {"name": "Shackled Hellgrasp", "aim": "front", "shape": "cross", "mult": 1.1, "burn": 0.25, "heal_block": 1}},
	"code_zero": {"tier": "DEVIL", "role": "MAGE", "range": "melee", "hp": 3320, "atk": 274, "def": 125,
		"skill": {"name": "Skull Worm Protocol", "aim": "front", "shape": "pierce", "mult": 1.25, "shield_self": 0.2, "def_down": 0.25}},
	"selene": {"tier": "DEVIL", "role": "MAGE", "range": "ranged", "hp": 3060, "atk": 282, "def": 108,
		"skill": {"name": "Nightwing Kiss", "aim": "back", "shape": "single", "mult": 1.6, "drain": 0.5}},
	"veyr_nok": {"tier": "DEVIL", "role": "MAGE", "range": "ranged", "hp": 3020, "atk": 278, "def": 106,
		"skill": {"name": "Thousand-Eye Bouquet", "aim": "front", "shape": "x", "mult": 1.05, "def_down": 0.3}},
	"aeko": {"tier": "DEVIL", "role": "WARRIOR", "range": "melee", "hp": 3450, "atk": 276, "def": 132,
		"skill": {"name": "Crimson Horn Crash", "aim": "front", "shape": "line", "mult": 1.2, "burn": 0.25, "stun": 0.2}},
	"orbis_bunny": {"tier": "DEVIL", "role": "ASSASSIN", "range": "ranged", "hp": 3000, "atk": 292, "def": 105,
		"skill": {"name": "Orbital Bunny Laser", "aim": "back", "shape": "column", "mult": 1.2, "crit_bonus": 0.25}},
	"tenchu": {"tier": "DEVIL", "role": "ASSASSIN", "range": "melee", "hp": 3050, "atk": 295, "def": 108,
		"skill": {"name": "Bloodmoon Gale Slash", "aim": "lowest", "shape": "pierce", "mult": 1.55, "crit_bonus": 0.25, "execute": 0.5}},
	"undying": {"tier": "DEVIL", "role": "MAGE", "range": "ranged", "hp": 3160, "atk": 285, "def": 112,
		"skill": {"name": "Ash Necromancy", "aim": "front", "shape": "all", "mult": 0.85, "heal_block": 1, "atk_down": 0.2}},
	"vespera": {"tier": "DEVIL", "role": "ASSASSIN", "range": "melee", "hp": 3020, "atk": 290, "def": 106,
		"skill": {"name": "Nightsting Venom", "aim": "back", "shape": "single", "mult": 1.85, "burn": 0.3, "silence": 0.3}},

	# ---- DEMON LORD TIER (magenta red)
	"gru": {"tier": "DEMON_LORD", "role": "ASSASSIN", "range": "melee", "hp": 4200, "atk": 340, "def": 145,
		"skill": {"name": "Dreadbone Reap", "aim": "back", "shape": "cross", "mult": 1.35, "crit_bonus": 0.25, "def_down": 0.3, "execute": 0.5}},
	"lamia": {"tier": "DEMON_LORD", "role": "ASSASSIN", "range": "melee", "hp": 4100, "atk": 335, "def": 142,
		"skill": {"name": "Violet Reaping Arc", "aim": "front", "shape": "all", "mult": 0.95, "def_down": 0.25, "drain": 0.3}},
}

const VOICE := {
	"greet": ["Commander, you're back! I was waiting for you.", "Ready for another adventure today?", "The Aether feels calm... for now."],
	"tap": ["H-hey! Don't poke me so suddenly!", "Hehe, do you need something?", "Stay focused, Commander.", "If you keep staring, I'll get shy..."],
	"bond": ["I feel stronger when I'm with you.", "Let's keep fighting side by side.", "You've become someone precious to me."],
	"oath": ["I swear my blade and heart to you, forever.", "This ring... I'll never take it off."],
	"win": ["Victory is ours!", "Was that all they had?", "Another page in our legend."],
}

## Hero-specific lobby lines (fallback to VOICE when missing).
const HERO_LINES := {
	"shina": "The dragon flame inside me burns for you alone, Commander.",
	"xylia": "Every empire needs an architect. I chose to build mine around you.",
	"micca": "Wanna peek inside my box? Hehe... maybe later~",
	"cthollia": "The abyss whispers your name. I told it to be quiet.",
	"valeria": "The frost never bothers me. Your absence does.",
	"eropatra": "Kneel? No, no... you may stand beside your Empress.",
	"furu": "May the light guide your every step, Commander.",
	"glytta": "Crystal steps, one, two... want to dance with me?",
	"hyeonxa": "Nine heads, and all of them think about you.",
	"scylla": "The tide brought me here. I'm choosing to stay.",
	"lumeira": "The butterflies say today will be a lucky day!",
	"gemora": "Signal locked. Target: Commander's heart.",
	"fidelia": "My shield is yours. Stand behind me.",
	"lucidria": "Ancient walls fall, but I won't.",
	"eurnipha": "Your warmth is... sweet. Let me stay close.",
	"rumi": "Exorcism complete. Now, where's my reward?",
	"mora": "Time slows down whenever you're near.",
	"abadonia": "Kneel before the Lion Queen... or ride beside her.",
	"atalanta": "Try to keep up, Commander! Ah, too slow~",
	"kali": "A hundred blades, one heart. Guess who it belongs to.",
	"zennyo": "My little dragons like you. That's rare.",
	"aqua": "Thirsty? The holy chalice is always full for you.",
	"rubby": "Careful, my friends here are a little... explosive.",
	"schylua": "The frost reaps all. Except you.",
	"vexira": "Ara~ Shall I steal your heart, or will you give it freely?",
	"siv": "Hammer ready! Wh-where should I hit?",
	"sven": "My sword has wandered far. It rests easier near you.",
	"angela": "The heavens sent me to guard you. ...I volunteered, actually.",
	"kara": "Death walks beside you, Commander. Lucky you — she likes you.",
	"mei": "Don't stare at the ears. Stare at the sword. It's sharper.",
	"ninger": "Every coin I own says you'll have a lucky day!",
	"spimei": "Drones online. Wings online. Heart... also online, unfortunately.",
	"luby": "Nya~! My mecha cat wants head pats. ...Fine, me too.",
	"gala": "Mind the parasol, darling. The octopus bites. I only nibble.",
	"morana": "Confess, Commander. ...No, not your sins. Your feelings.",
	"seraph": "A thousand eyes on my wings, and every one of them is watching you.",
	"tamo": "The Nine-Tailed Queen greets you. ...You may pet ONE tail. For now.",
	"aura": "My rings found you before my arrows did. ...Lucky you.",
	"fuji": "Time for your check-up, Commander. Sit still~",
	"kyra": "Don't stare. ...Fine. Stare a little.",
	"sharas": "Rev, rev! The chainsaws are warm and so am I.",
	"toka": "Ready for a sparring match? I'll go easy on you! ...Maybe!",
	"tora": "Flexibility is a weapon. So is a jade dragon.",
	"tsundae": "I-it's not like I came here to see you! I was just passing by!",
	"vila": "Smile for the camera, Commander~ We're live!",
	"yumi": "Yumi and the bunnies are on guard duty. Hop hop.",
	"zara": "I stepped down from the Void Throne, Commander. Shatter my boredom.",
	"bellona": "Bellona of the Iron Citadel reporting. Your back is guarded with my life.",
	"helia": "The dawn sun has risen, Commander! Let's shine brightly and win today!",
	"sirenna": "Ara, Commander~ Did my tidal song lure you in? Fufu, welcome.",
	"asmodea": "Come to taste forbidden fruit, Commander? No need to hold back.",
	"azazela": "Need a fallen-star reaper? ...I-it's not like I was free, but I'll tag along.",
	"cassia": "Cassia, Phantom Rose Duelist, at your side. Mind the thorns, Commander.",
	"lumina": "My starlight blade is crystal clear! Let's cleave straight ahead today!",
	"mashiro": "...I like the quiet snow. Standing beside you feels just as peaceful.",
	"ru": "Shh, Commander~ I've been guarding you from your shadow this whole time!",
	"stella": "Stella Aegis, Celestial Bastion Knight, before you. No calamity passes my shield.",
	"yume": "Fwaa~ Morning, Commander. I was just on a date with you inside my dream.",
	"kazumi": "Yo, Commander! Wind's blowing our way and my gunblade chamber's fully loaded!",
	"lunar": "The crescent moon is high, Commander. Let tonight's hunt begin in silence.",
	"noel": "My winter runes are sparkling, Commander! Perfect weather for snow magic!",
	"osuri": "A jade lotus stays unstained, and my blade knows no hesitation... Your orders, my lord.",
	"scarlet": "Target locked, Commander. Not a millimetre escapes the Imperial Crimson Sniper.",
	"sora": "Dusk wind and violet lightning are humming... the night sky is ours!",
	"maxima": "Titanium Fortress Maxima deployed! Stand behind me and command without worry!",
	"miyu": "In tune with the twinkling stars~ Wanna hear Miyu's cheer song, Commander?",
	"mona": "Your reflection appeared in my astral water-mirror, Commander. Right on fate's schedule.",
}

const CHAPTERS := [
	{"name": "Whispering Woods", "bg": "forest", "pool": ["slime", "ex_nymph", "gumi_wolf"], "boss": "gumi_wolf",
		"mod": {"elem": "WIND", "atk": 0.15, "name": "Forest Breeze: WIND units +15% ATK"},
		"intro": [["mora", "Commander, the forest has grown restless. Monsters roam where children once played."], ["fidelia", "Then we clear a path. Stay behind my shield."]],
		"boss_lines": [["gumi_wolf", "Grrr... these woods belong to the Nine Tails!"], ["shina", "Then let my flames light them up!"]],
		"outro": [["shina", "The Nine Tails flee... the woods can breathe again."], ["mora", "But the corruption came from the sea. I can feel the tide turning dark."], ["furu", "Then our next path leads to the Sunken Reef, Commander."]],
		"mid": [["glytta", "Commander, look! Fox tracks... and they glow purple."], ["lucidria", "Corrupted beasts. Stay in formation."]]},
	{"name": "Sunken Reef", "bg": "aqua", "pool": ["slime", "slarkoi", "ex_nymph"], "boss": "slime",
		"mod": {"elem": "WATER", "atk": 0.15, "name": "Tidal Current: WATER units +15% ATK"},
		"intro": [["scylla", "The tide is wrong. Something is poisoning the reef."], ["hyeonxa", "Poison? Hmph. Amateurs."]],
		"boss_lines": [["slime", "Blub... BLUB! The Queen devours all!"], ["cthollia", "Let the abyss show you a real ocean."]],
		"outro": [["scylla", "The reef is clean. The Slime Queen won't poison anyone again."], ["cthollia", "Those were not ordinary monsters. Someone sent them... from a burning citadel."], ["eropatra", "Fire? How delightful. Lead the way, Commander."]],
		"mid": [["hyeonxa", "This poison... it isn't natural. Someone brewed it."], ["fidelia", "Then we find the brewer. Shields up!"]]},
	{"name": "Infernal Citadel", "bg": "hell", "pool": ["gumi_wolf", "eroghost", "evy_blood_sage"], "boss": "evy_blood_sage",
		"mod": {"elem": "FIRE", "atk": 0.15, "name": "Infernal Heat: FIRE units +15% ATK"},
		"intro": [["eropatra", "The citadel burns... a fitting stage for an Empress."], ["rumi", "Spirits everywhere. Time for some exorcism!"]],
		"boss_lines": [["evy_blood_sage", "Your blood will complete my ritual!"], ["eurnipha", "I'll be draining you first, sage."]],
		"outro": [["rumi", "The blood ritual is broken!"], ["eurnipha", "The sage spoke of a cold land where souls are frozen in place."], ["valeria", "Frostvale. My home. ...I was afraid this day would come."]],
		"mid": [["furu", "So many lost spirits here... I'll pray for them after the battle."], ["eurnipha", "Pray later, little priestess. They're coming."]]},
	{"name": "Frostvale Expanse", "bg": "ice", "pool": ["slarkoi", "eroghost", "gumi_wolf"], "boss": "eroghost",
		"mod": {"elem": "WATER", "def": 0.2, "name": "Permafrost: WATER units +20% DEF"},
		"intro": [["valeria", "Welcome to my homeland. Mind the cold, Commander."], ["glytta", "So pretty! Like dancing on crystal."]],
		"boss_lines": [["eroghost", "Hehehe... frozen souls taste the best."], ["valeria", "Then freeze, phantom."]],
		"outro": [["valeria", "The phantom is gone. Frostvale is free."], ["glytta", "Look! The northern lights are pointing at the sky... at a rift!"], ["gemora", "Signal confirmed. The Eclipse leaks through the Void Rift."]],
		"mid": [["scylla", "...The ice is cracking. Something moves beneath."], ["valeria", "My people's souls. Free them, Commander!"]]},
	{"name": "Void Rift", "bg": "galaxy", "pool": ["eroghost", "evy_blood_sage", "ygg_naar"], "boss": "ygg_naar",
		"mod": {"elem": "DARK", "atk": 0.15, "name": "Void Pressure: DARK units +15% ATK"},
		"intro": [["gemora", "Signal from beyond the rift... it's watching us."], ["lumeira", "The butterflies are scared. Let's be careful."]],
		"boss_lines": [["ygg_naar", "I AM THE EYE THAT SAW THE FIRST STAR."], ["micca", "Cool eye. I'm putting it in my box!"]],
		"outro": [["micca", "Hehe, one giant eye, safely boxed! ...mostly."], ["lumeira", "The butterflies say the true source is above us. In Asgard."], ["xylia", "Then we storm heaven itself. I've always wanted to redesign it."]],
		"mid": [["xylia", "The rift is unstable. One wrong step and we fall into nothing."], ["gemora", "Calculating safe path... Follow me."]]},
	{"name": "Celestial Asgard", "bg": "asgard", "pool": ["ygg_naar", "evy_blood_sage", "gumi_wolf", "eroghost"], "boss": "ygg_naar",
		"mod": {"elem": "LIGHT", "atk": 0.15, "name": "Divine Radiance: LIGHT units +15% ATK"},
		"intro": [["furu", "The gates of the celestial city... they're corrupted."], ["xylia", "Then we tear them down and rebuild. My specialty."]],
		"boss_lines": [["ygg_naar", "THE ECLIPSE CANNOT BE STOPPED."], ["shina", "Watch us, Commander. This ends now!"]],
		"outro": [["furu", "The Eclipse... is fading. Light returns to Euphoria."], ["shina", "We did it, Commander! Every one of us, together."], ["fidelia", "Our oath is fulfilled. But for you... we will keep fighting, always."]],
		"mid": [["mora", "Time flows strangely here. Yesterday and tomorrow overlap."], ["rumi", "Creepy! Double exorcism fee for this one!"]]},
	# ---- Arc 2: The Second Eclipse (corrupted heroes return as bosses)
	{"name": "Ashen Battlefield", "bg": "battle", "pool": ["gumi_wolf", "slarkoi", "evy_blood_sage", "eroghost"], "boss": "kali",
		"mod": {"elem": "WIND", "def": 0.2, "name": "Ash Storm: WIND units +20% DEF"},
		"intro": [["nar", "— ARC 2 —   THE SECOND ECLIPSE"], ["fidelia", "Commander... the sky is darkening again. A second Eclipse?"], ["shina", "No way. We ended it in Asgard!"], ["furu", "Something survived. And it's taking the shape of heroes."]],
		"mid": [["glytta", "These swords on the ground... they're Kali's!"], ["valeria", "Then she's been taken by the Eclipse. Stay sharp."]],
		"boss_lines": [["kali", "A hundred blades... for a hundred enemies. You are all enemies now."], ["fidelia", "Kali, wake up! We're your friends!"]],
		"outro": [["kali", "...Commander? My blades... I'm sorry. The darkness spoke in my voice."], ["furu", "You're free now. But the Eclipse is taking others."], ["kali", "Then my hundred blades are yours. Let's find them."]]},
	{"name": "Eclipse Citadel", "bg": "boss", "pool": ["ygg_naar", "eroghost", "evy_blood_sage", "slime"], "boss": "abadonia",
		"mod": {"elem": "DARK", "atk": 0.2, "name": "Black Sun: DARK units +20% ATK"},
		"intro": [["kali", "The citadel moved overnight. It's following the black sun."], ["xylia", "Impressive architecture. I hate it."]],
		"mid": [["rumi", "The walls are crying... no, those are spirits. Lots of them."], ["eurnipha", "The void is hungry here. Even I feel it."]],
		"boss_lines": [["abadonia", "Kneel before the Queen of the Second Eclipse."], ["valeria", "One queen to another — I refuse."]],
		"outro": [["abadonia", "My lion... he never stopped protecting me, even in the dark."], ["abadonia", "Commander. Abyssal Lion Queen Abadonia pledges her shield to you."], ["mora", "Two freed. The Eclipse's heart must be close."]]},
	{"name": "Shattered Continent", "bg": "world", "pool": ["gumi_wolf", "ygg_naar", "slarkoi", "ex_nymph"], "boss": "zennyo",
		"mod": {"elem": "FIRE", "atk": 0.2, "name": "Dragonfire Skies: FIRE units +20% ATK"},
		"intro": [["gemora", "The continent is splitting. Dragons in the sky — hundreds."], ["shina", "Dragons? ...Those are Zennyo's little ones!"]],
		"mid": [["atalanta", "I scouted ahead. She's on the highest peak, and she's not alone."], ["lumeira", "The butterflies won't fly there. Be careful~"]],
		"boss_lines": [["zennyo", "Father would be proud. I'll burn this world clean."], ["shina", "A dragon fighting a dragon? Fine, let's settle it!"]],
		"outro": [["zennyo", "...The little ones were crying. I couldn't hear them until now."], ["shina", "Welcome back, sis. Dragons stick together."], ["furu", "The source is above the clouds. The Fallen Cathedral."]]},
	{"name": "Fallen Cathedral", "bg": "lobby", "pool": ["ygg_naar", "evy_blood_sage", "eroghost", "gumi_wolf"], "boss": "vexira",
		"mod": {"elem": "LIGHT", "def": 0.25, "name": "Last Prayer: LIGHT units +25% DEF"},
		"intro": [["furu", "This was where I took my vows. Now it's... the Eclipse's heart."], ["fidelia", "Then we take it back. All of us."]],
		"mid": [["vexira", "Ara~ you came all this way to see me? How sweet."], ["eropatra", "That voice... Vexira was the first one taken. She's the core!"]],
		"boss_lines": [["vexira", "Love, desire, despair... I'll drink all of it. Starting with yours, Commander."], ["shina", "Everyone, together! This time we end it for real!"]],
		"outro": [["vexira", "...So warm. I forgot what being free felt like."], ["furu", "The second Eclipse is gone. I can see the stars again."], ["shina", "Commander. Whatever comes next — we'll face it with you. Promise."],
			["nar", "That night, every clock in the cathedral stopped at the same minute."], ["mora", "...No. Not yet. It's too early for this hour to come."]]},
	# ---- Arc 3: The Hour of Dawn (mirror heroes from a ruined future)
	{"name": "Frozen Tomorrow", "bg": "ice", "pool": ["eroghost", "slarkoi", "ex_nymph", "evy_blood_sage"], "boss": "valeria", "mirror": true, "boss_hp": 1.3,
		"mod": {"elem": "FIRE", "atk": 0.2, "name": "Last Embers: FIRE units +20% ATK"},
		"intro": [["nar", "— ARC 3 —   THE HOUR OF DAWN"], ["mora", "Commander. The clocks stopped because time itself has been cut open."],
			["valeria", "Frostvale again? ...No. This isn't my home. The snow here is black."],
			["mora", "This is Frostvale ten years from now. Something is pulling tomorrow into today."],
			["?", "valeria", ["We'll save this future too.", "Stay close to me, Valeria.", "Black snow? Cool and creepy."],
				["...Then I'll believe in it. For you.", "I— of course. Someone has to keep you warm.", "Hmph. Only you would say that here."], [40, 30, 15]]],
		"mid": [["scylla", "There are footprints in the ash. Heeled boots. A knight's stride."], ["valeria", "...Those are mine. I'd know them anywhere."]],
		"mid2": [["glytta", "Everyone in this village is frozen mid-dance. Like they stopped to listen to something."], ["mora", "To the last bell. In the future I come from... it rings for the Commander."], ["shina", "Mora? What do you mean, 'the future you come from'?"], ["mora", "...Later. She's here."]],
		"boss_lines": [["mirror:valeria", "So this is the past. Warm. Loud. Naive."], ["valeria", "You wear my face... but your eyes are empty."],
			["mirror:valeria", "They emptied the day our Commander fell. Step aside, girl. I'm here to change that day."]],
		"outro": [["mirror:valeria", "...You fight like someone who still has something to lose. I envy you."], ["valeria", "Then stay. Lose it with us, not alone."],
			["mirror:valeria", "I can't. The hourglass pulls me back. Ask Mora... why she brought us here."], ["nar", "The mirror shattered into snowflakes that fell upward."],
			["shina", "Mora. Talk. Now."], ["mora", "...The fire will tell you. The next fracture is in the Infernal Citadel."]]},
	{"name": "Burning Tomorrow", "bg": "hell", "pool": ["gumi_wolf", "evy_blood_sage", "slarkoi", "eroghost"], "boss": "eropatra", "mirror": true, "boss_hp": 6.5,
		"mod": {"elem": "WATER", "atk": 0.2, "name": "Rain of Ash: WATER units +20% ATK"},
		"intro": [["eropatra", "My citadel... ruined, rebuilt, and ruined again. How tiresome."], ["mora", "In ten years it becomes a throne. And the one sitting on it is you, Eropatra."],
			["eropatra", "A throne? Well. At least my future self has taste."], ["cthollia", "...Then why does the throne room smell like grief?"]],
		"mid": [["rumi", "These spirits aren't monsters. They're soldiers. Our soldiers, from the future."], ["hyeonxa", "Then the war we're heading toward is already lost... somewhere."]],
		"mid2": [["mora", "Commander, I owe you the truth. In my time, the Eclipse returns a third time."], ["mora", "You lead us. You win. And you do not come back."],
			["fidelia", "...Say that again."], ["mora", "The heroes of my time broke. Some became tyrants. Some became ghosts. And I... opened the hourglass."],
			["?", "mora", ["You did it to save me.", "You should have told us.", "Whatever happens, I'm not angry."],
				["...Yes. Every single time.", "I know. I was afraid you'd stop me.", "Commander... that's the cruelest kindness."], [40, 15, 30]]],
		"boss_lines": [["mirror:eropatra", "Kneel, little Empress. I rule the ashes now."], ["eropatra", "I kneel to no one. Least of all to a sadder me."],
			["mirror:eropatra", "Sadder? I built a kingdom so no one could ever take what I love again!"], ["eropatra", "And yet you're alone on your throne. Commander — let's end her loneliness."]],
		"outro": [["mirror:eropatra", "Gold, perfume, a whole empire... none of it brought him back."], ["eropatra", "Then I'll keep him here. In this time. You have my word, Empress to Empress."],
			["nar", "The citadel's fires went quiet, one by one."], ["mora", "Two fractures closed. The last mirror waits at the gates of Asgard."], ["fidelia", "...I already know whose face she'll wear."]]},
	{"name": "The Last Bastion", "bg": "asgard", "pool": ["ygg_naar", "eroghost", "gumi_wolf", "evy_blood_sage"], "boss": "fidelia", "mirror": true, "boss_hp": 1.8,
		"mod": {"elem": "LIGHT", "def": 0.25, "name": "Oathbound Wall: LIGHT units +25% DEF"},
		"intro": [["fidelia", "Commander. Whatever she says to me up there... don't look away from me."], ["shina", "We've got your back, shield-head. Always."],
			["?", "fidelia", ["I'll never look away.", "You're not her, Fidelia.", "Let me carry the shield this time."],
				["...Thank you. That's all I needed.", "Not yet. Help me stay that way.", "Absolutely not. ...But I'm glad you offered."], [40, 30, 20]]],
		"mid": [["lucidria", "The gates are covered in shields. Hundreds. All cracked down the middle."], ["fidelia", "...One for every time she failed. I can feel it."]],
		"mid2": [["kali", "My blades are trembling. Something up there is stronger than the Eclipse."], ["abadonia", "My lion won't go further. He's... bowing?"], ["fidelia", "Because she's a knight. Even broken, she's still a knight."]],
		"boss_lines": [["mirror:fidelia", "Turn back. I held this gate for ten years. No one passes. Not even you."], ["fidelia", "What happened to you?"],
			["mirror:fidelia", "I stood in front of him, and it wasn't enough. Do you know how heavy a shield gets when it's useless?"],
			["fidelia", "...Then lean on mine. Commander, give the order!"]],
		"outro": [["mirror:fidelia", "...You're stronger than I was. Because you're not standing alone."], ["fidelia", "Neither are you. Not anymore."],
			["mirror:fidelia", "The Hour of Dawn. Mora's hourglass. If she turns it once more, the timelines collapse. Stop her — and forgive her."],
			["nar", "Above Asgard, the stars began to run backwards."]]},
	{"name": "The Hour of Dawn", "bg": "galaxy", "pool": ["ygg_naar", "eroghost", "evy_blood_sage", "slime", "gumi_wolf"], "boss": "mora", "mirror": true, "boss_hp": 9.0,
		"mod": {"elem": "LIGHT", "atk": 0.2, "name": "First Light: LIGHT units +20% ATK"},
		"intro": [["mora", "Commander... she's waiting. The me who turned the hourglass a thousand times."], ["mora", "If I go alone, I'll listen to her. I always do."],
			["?", "mora", ["You won't go alone.", "Then don't listen. Listen to me.", "Let's write a new ending together."],
				["...Okay. Hold on to my hand, then.", "Your voice... is louder than hers. It always was.", "A new ending. I like that very much."], [30, 30, 40]]],
		"mid": [["gemora", "Temporal readings are off the scale. Yesterday, today and tomorrow are in the same room."], ["micca", "Can I put a day in my box? Just a small one?"]],
		"mid2": [["shina", "Everyone's here. Every hero we freed. Kali, Abadonia, Zennyo, Vexira..."], ["vexira", "Ara~ did you think we'd miss the finale?"],
			["zennyo", "The little dragons wanted to see the Commander win."], ["mora", "...So this is what was missing in my time. All of you, together."]],
		"boss_lines": [["mirror:mora", "One more turn. Just one more, and he lives. Why won't you let me?"], ["mora", "Because every turn breaks someone else. Valeria. Eropatra. Fidelia. You."],
			["mirror:mora", "I don't care! I'd break every timeline for one more morning with him!"], ["commander", "Then spend that morning here. With us. Put the hourglass down, Mora."],
			["mirror:mora", "...If you want me to stop, you'll have to win. Like you always do."]],
		"outro": [["nar", "The hourglass cracked. Sand that had fallen for ten thousand years finally came to rest."],
			["mirror:mora", "...It's quiet. I forgot that time could be quiet."], ["mora", "Stay with us. There's room in this timeline. I'll make sure of it."],
			["mirror:mora", "No. I belong to my morning. But now I know it can end differently. Thank you, Commander."],
			["fidelia", "Commander. In the future she came from, you didn't come back. In ours... you will. That's an order from your shield."],
			["shina", "And from your dragon! You're stuck with all of us, forever."], ["mora", "Then let's go home. The clocks are ticking again."],
			["nar", "— END OF ARC 3 —   Euphoria's story will continue..."]]},
	# ---- Arc 4: The Last Light (the third Eclipse — Noctis, the Hollow Star)
	{"name": "Hollow Tide", "bg": "aqua", "pool": ["slime", "slarkoi", "eroghost", "evy_blood_sage", "octavia"], "boss": "cthollia", "variant": "hollow", "mirror": true, "boss_hp": 3.0,
		"mod": {"elem": "EARTH", "atk": 0.2, "name": "Silent Sea: EARTH units +20% ATK"},
		"intro": [["nar", "— ARC 4 —   THE LAST LIGHT"], ["nar", "Three weeks after the hourglass broke, the sea stopped making sound."],
			["scylla", "Commander. The tide comes in. The tide goes out. But there is no sound at all."], ["mora", "...This is it. The third Eclipse. The one from my future."],
			["fidelia", "Then we already know how this ends. And we're going to end it differently."],
			["?", "mora", ["Together, this time.", "I'm not going anywhere, Mora.", "Tell me everything you know."],
				["Together. ...I'll hold you to that.", "Promise me. Out loud. Every morning.", "It hollows people out. It starts with the ones who love the deepest."], [40, 30, 20]]],
		"mid": [["hyeonxa", "These monsters are empty inside. No poison, no blood. Just... nothing."], ["rumi", "No spirits either. Something ate them."]],
		"mid2": [["scylla", "Cthollia went down to the reef to listen for the tide. She hasn't come back."], ["abadonia", "My lion smells her. Below us. And she's... singing."],
			["nar", "From the deep came a lullaby with no voice in it."]],
		"boss_lines": [["hollow:cthollia", "Shhh. Don't you hear it? The quiet. It's so much kinder than the waves."],
			["scylla", "Cthollia, the sea was never quiet with you. You were its loudest song."],
			["hollow:cthollia", "Then let me be quiet. Let all of you be quiet. The Star promised..."], ["fidelia", "Commander — bring her back!"]],
		"outro": [["cthollia", "...The tide. I can hear the tide again. Commander, I— something was inside me. Something cold and lonely."],
			["cthollia", "It whispered a name before it left. Noctis. The Hollow Star."], ["gemora", "Searching... There is a dead star above Euphoria. It was not there yesterday."],
			["mora", "In my future we never learned its name. We already know more than they did."]]},
	{"name": "Hollow Garden", "bg": "forest", "pool": ["ex_nymph", "gumi_wolf", "scomantis", "slime", "anthis"], "boss": "eurnipha", "variant": "hollow", "mirror": true, "boss_hp": 6.0,
		"mod": {"elem": "WIND", "atk": 0.2, "name": "Withered Wind: WIND units +20% ATK"},
		"intro": [["glytta", "The Whispering Woods... the leaves are grey. Even the fox spirits went quiet."], ["lumeira", "The butterflies won't fly. They're just... sitting there. Waiting."],
			["eurnipha", "I'll go ahead. Warmth is my specialty. If anything's cold here, I'll hug it until it isn't."],
			["?", "eurnipha", ["Don't go alone.", "Your warmth is exactly what it wants.", "Then hug me first. For luck."],
				["...Fine. Walk with me, then.", "Hmm. You're scary when you're right.", "Ara. Commander, in front of everyone?"], [30, 20, 40]]],
		"mid": [["micca", "I put a grey leaf in my box. It made the box cold. I took it out. I'm scared, Commander."], ["kali", "Stay behind my blades, little one."]],
		"mid2": [["nar", "In the heart of the garden, every flower faced the same direction: upward, toward a star that gave no light."],
			["lucidria", "It's pulling the life out of everything. Like a flower that's forgotten the sun."], ["fidelia", "Where is Eurnipha?"], ["hollow:eurnipha", "Here. I'm right here. Isn't it peaceful?"]],
		"boss_lines": [["hollow:eurnipha", "I finally understand, Commander. Noctis is so cold. So alone. It just wants to be held."],
			["hollow:eurnipha", "So I'm giving it everything. My warmth. Yours too, if you'll let me."], ["lumeira", "That isn't a hug, Eurnipha. That's drowning."],
			["commander", "Eurnipha. Come back and hug me instead. I'm right here."]],
		"outro": [["eurnipha", "...Commander? Why are you crying? Oh. Oh, I see. I'm sorry. I'm here now."],
			["eurnipha", "I saw it. Noctis. It's a star that died alone, a long time ago. It doesn't hate us. It's just so cold it can't tell warmth from hunger."],
			["furu", "Then maybe... it can't be destroyed. Only answered."], ["xylia", "...Commander. I'm going to say something you won't like."],
			["xylia", "A star that high needs a tower to reach. And I've been dreaming of blueprints I never drew."]]},
	{"name": "Architect of Ruin", "bg": "boss", "pool": ["ygg_naar", "evy_blood_sage", "eroghost", "slarkoi", "gumi_wolf"], "boss": "xylia", "variant": "hollow", "mirror": true, "boss_hp": 2.6,
		"mod": {"elem": "DARK", "def": 0.25, "name": "Black Scaffold: DARK units +25% DEF"},
		"intro": [["nar", "Overnight, a tower rose from the Eclipse Citadel. It was still growing at dawn."],
			["valeria", "Xylia's gone. Her room is full of drawings. All of the same tower."], ["eropatra", "She's building a staircase to that star. Of course she is."],
			["mora", "In my future, the tower already stood. We never climbed it in time."]],
		"mid": [["atalanta", "I ran the outer stairs. Ten thousand steps and it's still going up."], ["siv", "Then let's knock the stairs down! I-I mean... after we save her!"]],
		"mid2": [["vexira", "Ara~ the tower is made of dreams. Hers. I can taste them."], ["vexira", "She dreamed of building something that would last forever, so no one she loves would ever be lost again."],
			["zennyo", "The little dragons can fly us to the top. Hold on tight."], ["shina", "Hey, sis. Let's go bring the architect home."]],
		"boss_lines": [["hollow:xylia", "Commander. Do you like it? A tower that reaches the sky. No one will ever be left behind again."],
			["hollow:xylia", "Noctis showed me. Once it's finished, every bond will be preserved. Frozen. Perfect. Forever."],
			["shina", "That's not a home, Xylia! A home is where people get to change and grow and argue about breakfast!"],
			["hollow:xylia", "...Breakfast. You always burned the eggs, Shina."], ["shina", "And you always redesigned the kitchen after! Come back and redesign it again!"]],
		"outro": [["xylia", "...My head hurts. Did I build that? It's hideous. Structurally sound. But hideous."], ["shina", "Welcome back, architect."],
			["nar", "Then the top of the tower opened, and the dead star leaned down to look at them."],
			["mirror:mora", "Commander. Listen. This is the moment from my future. The moment you went up alone."],
			["mora", "You came back...?"], ["mirror:mora", "Only my voice, through the cracks in the hourglass. Don't go alone. That's all. Don't go alone."]]},
	{"name": "The Last Light", "bg": "lobby", "pool": ["ygg_naar", "eroghost", "evy_blood_sage", "gumi_wolf", "slime", "slarkoi"], "boss": "shina", "variant": "hollow", "mirror": true, "boss_hp": 5.0, "boss_atk": 0.6,
		"mod": {"elem": "LIGHT", "atk": 0.25, "name": "Twenty-Seven Lights: LIGHT units +25% ATK"},
		"intro": [["nar", "Noctis descended on the one place that still felt like home: the cathedral."], ["fidelia", "Commander, stay behind me. This time I won't—"],
			["nar", "Before she could finish, the star reached past every shield and took the warmest light in the room."], ["furu", "SHINA!"],
			["?", "fidelia", ["We go together. All of us.", "I'm going after her.", "Fidelia — protect everyone. I'll lead."],
				["...Together. Yes. That's how we win.", "Not alone, Commander. Never alone. Remember?", "Then I'll protect you while you lead. That's my oath."], [40, 10, 30]]],
		"mid": [["kali", "A hundred blades. Every one of them for her."], ["abadonia", "My lion and I go first. We owe her a battle."], ["vexira", "Ara~ the little dragon owes ME an apology. She has to come back for that."]],
		"mid2": [["nar", "Every hero the Commander had ever freed stood in the nave. Twenty-seven lights against one cold star."],
			["mora", "Commander. In my future, you went up there alone and gave Noctis your warmth. And it was enough to stop it. And you were gone."],
			["mora", "Not this time. This time we give it ours. All of ours. Together."], ["zennyo", "Big sister's in there. The little dragons are all crying. Let's go."]],
		"boss_lines": [["hollow:shina", "...Commander. It's so cold in here. It's been cold for ten thousand years."],
			["hollow:shina", "It doesn't want to hurt anyone. It just wants someone to stay. Can I stay with it? Someone should."],
			["commander", "Then we'll all stay. Every one of us. Noctis, you don't have to be alone anymore."], ["hollow:shina", "Then... prove it. Show it how warm you are."]],
		"outro": [["nar", "Twenty-seven lights burned at once. Not to destroy the star — to warm it."],
			["nar", "For the first time in ten thousand years, Noctis felt warm. And a dead star began, very slowly, to shine."],
			["shina", "...Commander? Hah. I'm okay. I'm actually okay. Your hand is shaking, you know."],
			["shina", "It said thank you. Before it went back up. It said it'll watch over us now. It's a little embarrassing, honestly."],
			["mora", "...Commander. Look at the hourglass."], ["nar", "The broken hourglass was full again. And on the sand, written in a familiar hand: 'You came home. Thank you.'"],
			["mora", "That future is gone. You're here. You're actually here."], ["fidelia", "Our oath stands. Today, tomorrow, and every tomorrow after that."],
			["shina", "Okay, everyone! Breakfast at the cathedral! Xylia, don't redesign the kitchen until AFTER we eat!"],
			["nar", "— END OF ARC 4: THE LAST LIGHT —   Thank you for playing, Commander. Euphoria's sky has one more star now."]]},
	# ---- Arc 5: The Starbound Expedition (astral beasts guarding dying stars)
	{"name": "Starport Horizon", "bg": "space", "pool": ["slime", "ex_nymph", "eroghost", "gumi_wolf", "code_zero"], "boss": "slarkoi", "variant": "astral", "mirror": true, "boss_hp": 4.8, "boss_atk": 1.8,
		"mod": {"elem": "WIND", "atk": 0.2, "name": "Ion Storm: WIND/LIGHTNING units +20% ATK"},
		"intro": [["nar", "— ARC 5 —   THE STARBOUND EXPEDITION"], ["nar", "A month after Noctis began to shine, its light started to blink. Three short. Three long. Three short."],
			["gemora", "It is a distress signal, Commander. Noctis is relaying it. Other stars are dying — far beyond Euphoria."],
			["xylia", "Which is why I repurposed the tower. It's a starport now. Structurally sound. And far less hideous."],
			["shina", "We're going to SPACE? Commander, say yes. Say yes say yes say yes."],
			["?", "gemora", ["Plot the course, Gemora.", "Everyone comes home. That's the rule.", "Space! Obviously yes."],
				["Course plotted. Estimated wonder: maximum.", "Rule recorded. Priority one. Always.", "Shina's enthusiasm has been... confirmed contagious."], [30, 40, 20]]],
		"mid": [["atalanta", "Something stowed away on the launch platform. Something BIG."], ["siv", "I'll hit it! W-with the hammer! Where's the hammer?!"]],
		"mid2": [["xylia", "That thing is chewing on my starport. My beautiful, load-bearing starport."], ["abadonia", "Then my lion and I will remove it. Politely. With teeth."],
			["nar", "Across the docks, a behemoth wrapped in starlight lifted its head and roared without sound."]],
		"boss_lines": [["nar", "The Starport Behemoth had followed the signal too — drawn to light, like every creature in the dark."],
			["fidelia", "It's not evil. It's hungry. Commander, we drive it off the platform — don't let it reach the engines!"]],
		"outro": [["gemora", "Behemoth retreating. Launch window open. Engines... engaged."], ["nar", "And the starport tore free of Euphoria's sky, carrying twenty-seven lights toward the stars."],
			["lumeira", "Look, Commander! The butterflies are floating! Everything is floating!"], ["mora", "First stop: a planet whose star is going grey. They call it Mycelia."]]},
	{"name": "Mycelia, the Spore World", "bg": "alien", "pool": ["ex_nymph", "slime", "gumi_wolf", "evy_blood_sage", "xaniyus"], "boss": "ex_nymph", "variant": "astral", "mirror": true, "boss_hp": 16.0, "boss_atk": 2.4,
		"mod": {"elem": "EARTH", "atk": 0.2, "name": "Spore Bloom: EARTH units +20% ATK"},
		"intro": [["glytta", "The ground is GLOWING. And soft. Like dancing on a cloud made of mushrooms!"], ["hyeonxa", "Do not touch anything. Do not eat anything. Especially you, Micca."],
			["micca", "...I already put one in my box."], ["lumeira", "The butterflies hear something. The spores are... talking. They're scared of us."]],
		"mid": [["furu", "Their sun is dim, Commander. Grey. The whole planet is holding its breath."], ["cthollia", "Like the sea before Noctis. A silence that hurts."]],
		"mid2": [["lumeira", "Let me try. The butterflies can carry words... if I dream them hard enough."],
			["?", "lumeira", ["I'll hold your hand while you dream.", "Be careful, Lumeira.", "Tell them we brought a friend's light."],
				["Then I'll dream the nicest dream I can~", "I will. You'll wake me up if it goes bad?", "Noctis' light... yes. They'll understand that."], [40, 20, 30]],
			["nar", "The spores answered with a single image: a crown of colour, and a queen who would not let strangers near her dying sun."]],
		"boss_lines": [["nar", "The Spore Queen rose from the glowing field, her petals sharp as glass."],
			["lumeira", "She thinks we came to take the last of their light. Commander — we have to show her we can give it, not take it!"]],
		"outro": [["lumeira", "She's listening now. The butterflies told her everything. About Noctis. About us."],
			["nar", "The Spore Queen bowed, and from her crown she offered a single seed, pulsing with green fire."],
			["gemora", "Analysis: the seed is alive. And it is pointing. Toward the black hole at the centre of this system."],
			["mora", "...All the light from these dying stars is falling into it. Something is drinking the stars."]]},
	{"name": "Event Horizon", "bg": "blackhole", "pool": ["eroghost", "evy_blood_sage", "ygg_naar", "slime", "veyr_nok"], "boss": "eroghost", "variant": "astral", "mirror": true, "boss_hp": 4.5,
		"mod": {"elem": "LIGHT", "def": 0.25, "name": "Gravity Well: LIGHT units +25% DEF"},
		"intro": [["mora", "Commander... my hourglass is spinning. Time bends here. Hold on to something. Hold on to me."],
			["valeria", "The ice in my sword is falling sideways. That's not normal."], ["scylla", "We're standing on a stone floating over nothing. Lovely."]],
		"mid": [["rumi", "Spirits! Thousands! They're made of... starlight? Exorcism fee is going to be astronomical."], ["eropatra", "Ha. I'll pay it. Get them away from my Commander."]],
		"mid2": [["nar", "At the edge of the horizon, time folded. For a moment, every hero saw a reflection of themselves — Mirror, Hollow, and true — standing side by side."],
			["mora", "I see her. The other me. She's... waving. She's smiling, Commander."],
			["?", "mora", ["Wave back. Together.", "She's happy now. Because of you.", "We'll visit her someday."],
				["...Together. Yes. She'd like that.", "Because of us. You never let me take credit alone.", "Time is a slow postman... but someday."], [40, 30, 20]]],
		"boss_lines": [["nar", "From the swirling light rose a wraith woven out of everything the black hole had swallowed."],
			["kali", "It's wearing stolen starlight like armour. A hundred blades — let's give it back!"]],
		"outro": [["nar", "The wraith unravelled, and the stolen light streamed out — not into the hole, but past it."],
			["gemora", "The light is flowing outward now. Toward... a tree? There is a tree on the far side of the black hole. Size: incalculable."],
			["lucidria", "...I know that tree. Every flower I ever pressed came from its seeds. Yggdrasil. The World Tree."],
			["shina", "Hang on. 'Ygg'? As in Ygg-Naar? The giant eye from Chapter Five?!"], ["fidelia", "...We are going to have to have a talk with that eye."]]},
	{"name": "Crown of Yggdrasil", "bg": "bigtree", "pool": ["gumi_wolf", "ex_nymph", "slarkoi", "ygg_naar", "eroghost", "kurenai"], "boss": "ygg_naar", "variant": "astral", "mirror": true, "boss_hp": 4.0, "boss_atk": 0.9,
		"mod": {"elem": "WATER", "atk": 0.25, "name": "Canopy Rain: WATER units +25% ATK"},
		"intro": [["nar", "The World Tree grew between stars. Its branches held whole villages. Its roots drank light from a hundred suns."],
			["lucidria", "It's dying. The leaves are gold because they're starving, not because they're beautiful."],
			["zennyo", "The little dragons found a door in the bark. And an eye. A very, very big eye."]],
		"mid": [["sven", "Old roads up here. Walked by no one for ten thousand years."], ["atalanta", "Then let's be the first. Race you to the crown!"]],
		"mid2": [["ygg_naar", "...YOU. THE ONES WHO BOXED ME. THE ONES WHO WARMED THE HOLLOW STAR."], ["micca", "Hi! You were very comfy in the box!"],
			["ygg_naar", "I AM THE EYE OF YGGDRASIL. I SAW THE FIRST STAR. I WATCHED IT DIE. AND THE TREE BEGAN TO STARVE."],
			["ygg_naar", "SO I DRANK THE OTHER STARS. ONE BY ONE. TO KEEP THE TREE ALIVE. WOULD YOU NOT DO THE SAME, FOR WHAT YOU LOVE?"],
			["?", "lucidria", ["There's another way.", "We'll give it a new star.", "Not by stealing. Never by stealing."],
				["...Yes. A gardener doesn't starve one flower to feed another.", "Noctis' light, Mycelia's seed... it might be enough.", "Then let us show the Eye. Together."], [30, 40, 30]]],
		"boss_lines": [["ygg_naar", "THEN SHOW ME. SHOW ME A LIGHT THAT DOES NOT HAVE TO BE TAKEN."],
			["shina", "Everyone! This one isn't about winning. It's about giving!"], ["commander", "Noctis — lend us your light. One more time."]],
		"outro": [["nar", "Twenty-seven lights, a seed from Mycelia, and a star that had learned what warmth meant — all of it poured into the crown of the World Tree."],
			["nar", "And at the top of Yggdrasil, where a dead star had hung for ten thousand years, a new sun opened its eyes."],
			["ygg_naar", "...I SEE IT. I SAW THE FIRST STAR. NOW I SEE THE NEXT ONE."], ["ygg_naar", "THANK YOU, COMMANDER. THE OTHER STARS ARE FREE. I WILL WATCH OVER THEM NOW. ALL OF THEM."],
			["lucidria", "The leaves are turning green. Commander... I'm going to press so many flowers."],
			["shina", "Okay! Expedition complete! Who wants to go home and NOT go to space for at least a week?!"],
			["xylia", "I already redesigned the starport into a holiday resort. There is a pool. You're welcome."],
			["nar", "— END OF ARC 5: THE STARBOUND EXPEDITION —   The stars are shining again. Thank you, Commander."]]},
	# ---- Arc 6: Echoes of the First Oath (who the Commander really is)
	{"name": "Ruins of the First Oath", "bg": "world", "pool": ["gumi_wolf", "slarkoi", "ex_nymph", "eroghost"], "boss": "sven", "variant": "echo", "mirror": true, "boss_hp": 3.5, "boss_atk": 1.6,
		"mod": {"elem": "EARTH", "def": 0.25, "name": "Ancient Stone: EARTH units +25% DEF"},
		"intro": [["nar", "— ARC 6 —   ECHOES OF THE FIRST OATH"], ["nar", "Before it closed its great eye, Ygg-Naar left the Commander one last gift: a memory, a thousand years old."],
			["ygg_naar", "COMMANDER. BEFORE YOU, THERE WAS ANOTHER. THE FIRST COMMANDER. THE FIRST OATH. LOOK."],
			["nar", "A cathedral that did not exist yet. Twenty-seven heroes kneeling in a circle. And at the centre — a face the Commander knew from every mirror."],
			["shina", "Commander... that's YOU. Older. With a scar. But that's you."],
			["?", "shina", ["...That can't be me.", "Then who were all of you?", "Whatever I was, I'm here now."],
				["It's you. I'd know that stupid face anywhere.", "...I don't know. But my heart's beating really fast.", "Yeah. That's the you I like."], [20, 30, 40]]],
		"mid": [["sven", "These roads... I know them. I've walked them before. Long before I was born."], ["lucidria", "...So have I, Sven. So have I."]],
		"mid2": [["nar", "In the ruined plaza stood a knight made of old light, gripping a sword the Commander had seen in the memory."],
			["sven", "That's... my sword. That's me. A thousand years ago."], ["mora", "An Echo. A past life, still bound to an oath that never ended."]],
		"boss_lines": [["echo:sven", "Halt. The First Commander ordered this road sealed until the Oath is fulfilled. None pass."],
			["sven", "...You're tired. I can see it. A thousand years of standing guard."],
			["echo:sven", "Tired does not matter. Orders matter. Unless... my Commander orders otherwise."],
			["commander", "Then I'm ordering you to rest. Let's see if I'm still your Commander."]],
		"outro": [["echo:sven", "...That voice. Yes. It's you. Thank you, my Commander. The road is yours."],
			["nar", "The Echo knelt, smiled at Sven, and faded into motes of old gold — which drifted into Sven's chest and stayed there."],
			["sven", "...I remember a campfire. And you, laughing. A thousand years ago."],
			["lucidria", "Commander. I owe you the truth, and I am afraid of it. But not here. At the Archive. Please."]]},
	{"name": "The Drowned Archive", "bg": "aqua", "pool": ["slime", "slarkoi", "evy_blood_sage", "ex_nymph", "nagini"], "boss": "hyeonxa", "variant": "echo", "mirror": true, "boss_hp": 7.0, "boss_atk": 1.6,
		"mod": {"elem": "WATER", "atk": 0.25, "name": "Sunken Memory: WATER units +25% ATK"},
		"intro": [["scylla", "Beneath the reef there's a library. The fish swim between the shelves like they're reading."],
			["lucidria", "The Archive of the First Oath. Every hero's name was written here. Every hero but one was reborn."],
			["hyeonxa", "...'Every hero but one.' You mean you, don't you, Lucidria."]],
		"mid": [["gemora", "These books are written in a language I was programmed to read. Interesting. Unsettling."], ["eurnipha", "Don't read anything sad out loud. I'm not ready."]],
		"mid2": [["lucidria", "I was there, Commander. At the First Oath. I never died, so I was never reborn. I just... waited."],
			["lucidria", "A thousand years of old ruins and pressed flowers, waiting for the day the Commander came back. And then you did. And you didn't remember me."],
			["?", "lucidria", ["I'm sorry I forgot.", "I remember you now.", "Then let's make new memories."],
				["Don't be. You came back. That was always enough.", "...You're lying. But it's the kindest lie anyone has ever told me.", "New ones... Yes. I'd like that more than anything."], [30, 20, 40]]],
		"boss_lines": [["echo:hyeonxa", "Intruders in the Archive. The records of the First Oath are sealed. I sealed them myself."],
			["hyeonxa", "And I'm unsealing them. Move, past me. You were always too proud."], ["echo:hyeonxa", "...So were you, apparently."]],
		"outro": [["echo:hyeonxa", "Read it, then. The last page. Read what the First Commander promised."],
			["nar", "The last page held a single line, in a hand the Commander's own hand recognised: 'I will come back. And next time, I will not make you wait alone.'"],
			["lucidria", "...You promised that. A thousand years ago. To me."],
			["mora", "Then the Oath isn't finished. It's waiting for the second half. At the Forge where the first rings were made."]]},
	{"name": "The Forge of Oaths", "bg": "hell", "pool": ["gumi_wolf", "evy_blood_sage", "slarkoi", "eroghost", "amatera"], "boss": "siv", "variant": "echo", "mirror": true, "boss_hp": 7.5, "boss_atk": 1.8,
		"mod": {"elem": "FIRE", "atk": 0.25, "name": "Forge Heat: FIRE units +25% ATK"},
		"intro": [["siv", "A forge! A really, REALLY big forge! Commander, my hands are tingling. Is that normal?"],
			["abadonia", "My lion is nervous. He doesn't get nervous."], ["fidelia", "Every Oath Ring we've ever worn was made here, wasn't it?"]],
		"mid": [["rubby", "The fire here doesn't burn. It hums. Like it's singing."], ["xylia", "Structural analysis: this forge is older than the cathedral. Older than anything."]],
		"mid2": [["siv", "...I remember this hammer. I made the rings. Twenty-seven of them. And one more, for the Commander."],
			["siv", "But I never got to give the last one. The Eclipse came first. I-I'm sorry I was too slow."],
			["?", "siv", ["You weren't slow. You were brave.", "Let's finish it together.", "I'll wait as long as you need."],
				["B-brave? Me? ...Hehe. Okay. Okay!", "Together! Right! Hammer ready!", "No more waiting. I'll finish it now!"], [40, 40, 20]]],
		"boss_lines": [["echo:siv", "The forge is closed. The last ring was never finished. It must never be finished, or the seal breaks."],
			["siv", "The seal is ALREADY breaking! Because nobody finished it! Let me through, past me!"],
			["echo:siv", "...You were always louder than me. Fine. Prove your hammer is stronger."]],
		"outro": [["nar", "Echo and girl struck the anvil together. Once. The sound rang through a thousand years."],
			["siv", "It's done. The last ring. Commander, this one's yours. It was always yours."],
			["echo:siv", "...Thank you. I can rest now. Go to the First Cathedral. She's waiting. She's always been waiting."],
			["lucidria", "...Then let me go first. There is someone there I need to face. Me."]]},
	{"name": "The First Cathedral", "bg": "asgard", "pool": ["ygg_naar", "eroghost", "evy_blood_sage", "gumi_wolf", "slime"], "boss": "lucidria", "variant": "echo", "mirror": true, "boss_hp": 3.2, "boss_atk": 1.45,
		"mod": {"elem": "LIGHT", "atk": 0.25, "name": "First Light: LIGHT units +25% ATK"},
		"intro": [["nar", "High above Asgard, where the clouds were older than time, stood the cathedral from the memory. Untouched. Waiting."],
			["lucidria", "The First Oath was made here. And when the Commander fell, I swore I would keep this place exactly as it was. Forever."],
			["furu", "Lucidria... that's not keeping a promise. That's being trapped by one."]],
		"mid": [["vexira", "Ara~ the flowers here are a thousand years old and still blooming. Someone's been very stubborn."], ["kali", "Stubborn is a kind of love. A heavy kind."]],
		"mid2": [["nar", "At the altar stood an Echo — not of a past life, but of a past heart. Lucidria, exactly as she had been on the day she started waiting."],
			["lucidria", "That's me. The part of me that never stopped waiting. She doesn't want to let go of the old Oath. She doesn't believe you're really back."],
			["?", "lucidria", ["Then I'll prove it to both of you.", "You don't have to fight her alone.", "She's part of you. Bring her home too."],
				["...Prove it. Please. I'm so tired of being the only one who remembers.", "Not alone. Never alone. That's the new Oath, isn't it?", "Bring her home... yes. Both of us. Together."], [30, 40, 40]]],
		"boss_lines": [["echo:lucidria", "Go away. You are a stranger wearing his face. My Commander promised he would not make me wait alone — and then I waited a thousand years. Alone."],
			["commander", "I'm sorry. I'm here now. And I'm not leaving — not this time, not ever."],
			["echo:lucidria", "...Words. He said beautiful words too. Show me. Show me you are real."], ["shina", "Everyone — let's show her!"]],
		"outro": [["echo:lucidria", "...Warm. Your hand is warm. You're real. You actually came back."],
			["nar", "The Echo of the waiting heart folded into Lucidria like a pressed flower closing between pages."],
			["lucidria", "Commander. The First Oath is fulfilled. You came back, and I wasn't alone. So... I'd like to make a second one."],
			["nar", "Siv's ring caught the light. Twenty-seven heroes knelt in a circle — not because a seal demanded it, but because they chose to."],
			["fidelia", "The Second Oath. Not to seal anything. Just... to stay together."], ["mora", "No hourglass. No echoes. Just a promise for tomorrow."],
			["nar", "— END OF ARC 6: ECHOES OF THE FIRST OATH —   A thousand years later, the Commander kept the promise. Thank you for playing."]]},
	# ---- Arc 7: Ashes of Abaddon (Abadonia's lost kingdom)
	{"name": "Abaddon City", "bg": "abaddon", "pool": ["slarkoi", "gumi_wolf", "eroghost", "ex_nymph", "lamia"], "boss": "slarkoi", "variant": "ashen", "mirror": true, "boss_hp": 5.0, "boss_atk": 1.8,
		"mod": {"elem": "EARTH", "atk": 0.25, "name": "Rusted Iron: EARTH units +25% ATK"},
		"intro": [["nar", "— ARC 7 —   ASHES OF ABADDON"], ["nar", "One morning, Abadonia's lion refused to eat. He stood at the cathedral gate, facing west, growling at nothing."],
			["abadonia", "...He smells it. Iron and rain and ash. He smells home."], ["fidelia", "Home? You never told us where you came from."],
			["abadonia", "Because there is nothing left to tell. Abaddon was a city of iron towers. I was its princess. Three hundred years ago, it burned — and I ran."],
			["?", "abadonia", ["Then let's go see it. Together.", "You don't have to go back.", "Running kept you alive. That's not shameful."],
				["...Together. My lion would like that. So would I.", "I do. He won't stop growling until I do.", "...You say that so easily. I wish I could believe it."], [40, 20, 30]]],
		"mid": [["xylia", "These towers are impossible. Steel frames, glass skins... this city was centuries ahead of us."], ["gemora", "Matching records: none. Abaddon has been erased from every archive."]],
		"mid2": [["abadonia", "This was the Grand Avenue. My brother and I raced our lions down it every spring."], ["shina", "You have a BROTHER?"],
			["abadonia", "Had. Aurelion. The Crown Prince. He stayed behind when the city burned. I never learned what happened to him."],
			["nar", "Something enormous shifted in the rubble ahead — a colossus of rust and ash, wearing the city's broken crest."]],
		"boss_lines": [["nar", "The Rust Colossus had guarded the empty avenue for three hundred years, still obeying its last command: let no one return."],
			["abadonia", "I am Abadonia of Abaddon! Your princess has returned — stand aside!"], ["nar", "It did not recognise her. Ash had long since filled its eyes."]],
		"outro": [["abadonia", "...It was built to protect us. And it waited three hundred years for someone to come home."],
			["nar", "In the Colossus' chest, a bronze plate glowed: 'BY ORDER OF CROWN PRINCE AURELION — SEAL THE EASTERN GATE.'"],
			["abadonia", "He sealed the gate... from the inside. Why would he—"], ["atalanta", "The eastern gate's open now. And there's... a jungle behind it? With very big footprints."]]},
	{"name": "Primeval Vale", "bg": "dino", "pool": ["gumi_wolf", "ex_nymph", "svormentis", "slime", "cow_girl"], "boss": "gumi_wolf", "variant": "ashen", "mirror": true, "boss_hp": 3.2, "boss_atk": 1.35,
		"mod": {"elem": "WIND", "atk": 0.25, "name": "Ancient Wilds: WIND units +25% ATK"},
		"intro": [["atalanta", "DINOSAURS. Commander. Real, actual dinosaurs. I'm going to race one."], ["zennyo", "The little dragons are bowing to them. They're... ancestors?"],
			["mora", "Time is frozen here. This valley is a pocket of the past — Aurelion sealed it away. But why?"]],
		"mid": [["siv", "That one's eating a tree! A WHOLE tree!"], ["lumeira", "The butterflies here are as big as my head~ I love it."]],
		"mid2": [["abadonia", "...I remember now. Father kept a hidden valley for the royal beasts. My lion was born here."],
			["abadonia", "If Aurelion hid the city's treasures in frozen time, then he expected someone to come back for them. He expected me."],
			["?", "atalanta", ["Atalanta, scout ahead.", "Stay close — something's hunting us.", "Race you to the river!"],
				["On it! Back before you blink!", "...You're right. The birds went quiet.", "You're ON, Commander!"], [30, 30, 40]]],
		"boss_lines": [["nar", "From the ferns rose the alpha of the vale — a great beast, ash-grey from the cinders that blew in from the burning city long ago."],
			["zennyo", "It's scared. The ash hurts it. Commander, let's set it free!"]],
		"outro": [["nar", "The alpha shook off its ashen coat and padded away, lighter, into the green."],
			["abadonia", "There's a path behind the waterfall. Old stone steps, worn smooth. The royal procession road."],
			["lucidria", "Royal roads always lead to the same place, Commander. The tombs."], ["abadonia", "...The Necropolis of Kings. Where my father sleeps."]]},
	{"name": "Necropolis of Kings", "bg": "necro", "pool": ["eroghost", "hairly", "ymir", "evy_blood_sage", "graeae"], "boss": "eroghost", "variant": "ashen", "mirror": true, "boss_hp": 6.5, "boss_atk": 1.8,
		"mod": {"elem": "DARK", "def": 0.25, "name": "Grave Chill: DARK units +25% DEF"},
		"intro": [["rumi", "Okay. This is the most haunted place I have ever been. And I've been to the Hollow Star."], ["furu", "So many restless souls... they're all wearing crowns."],
			["abadonia", "Every king of Abaddon is buried here. Except one. There was never a tomb for Aurelion."]],
		"mid": [["hyeonxa", "The air is thick with old curses. Don't breathe too deeply."], ["vexira", "Ara~ the dead here dream of fire. Every single one."]],
		"mid2": [["nar", "On the wall of the deepest tomb, carved in a frantic hand: 'The Eclipse offered to save Abaddon. I said yes. Forgive me, little sister.'"],
			["abadonia", "...Aurelion. You fool. You absolute fool. You made a deal with the Eclipse?"],
			["?", "abadonia", ["He did it to protect you.", "It's not your fault he chose this.", "We'll find out the whole truth."],
				["...He always did stupid things to protect me.", "...Then why does it feel like it is?", "Yes. Whatever it costs. I need to know."], [30, 40, 30]]],
		"boss_lines": [["nar", "The herald of the Ashen King rose from the royal sarcophagus, robed in cinders."],
			["nar", "'The King sleeps in the burning city. He waits for his sister. He has waited three hundred years to say goodbye.'"],
			["abadonia", "Then get out of my way. I'm late."]],
		"outro": [["nar", "The herald crumbled. Beyond the last tomb, the sky turned red — and the city outside began, impossibly, to burn again."],
			["mora", "Commander, the hourglass — time is folding. We're seeing the night Abaddon fell. It's replaying."],
			["abadonia", "Then this time I'm not running. Lion — we ride. Toward the fire."]]},
	{"name": "Abaddon Burning", "bg": "apocalypse", "pool": ["skelinch", "evy_blood_sage", "serpentia", "eroghost", "slarkoi"], "boss": "abadonia", "variant": "ashen", "mirror": true, "boss_hp": 1.8, "boss_atk": 0.95,
		"mod": {"elem": "LIGHT", "atk": 0.25, "name": "Last Dawn of Abaddon: LIGHT units +25% ATK"},
		"intro": [["nar", "The night of the fall, three hundred years ago — replayed in crystal and fire."],
			["nar", "On the palace steps stood a young princess on a lion, frozen mid-flight, her face full of terror. And beside her, made of ash, another Abadonia — older, colder, furious."],
			["abadonia", "...That's me. The part of me that never forgave myself for running."]],
		"mid": [["kali", "Fire in every street. A hundred blades won't put this out."], ["eropatra", "Then we don't put it out. We walk through it."]],
		"mid2": [["nar", "In the throne room, a tall figure of embers knelt with his back to them. A crown of ash. A voice like a dying hearth."],
			["nar", "'Little sister. I asked the Eclipse to save the city. It saved nothing. It only kept us burning — me, and the part of you that stayed.'"],
			["nar", "'Set her free. Set yourself free. And then let me go.'"],
			["?", "abadonia", ["We'll do it together.", "Say goodbye to him, Abadonia.", "He's proud of you. I can tell."],
				["...Together. Yes. Hold on to me, Commander.", "...I will. After. I promise.", "...Don't. I'll cry. Queens don't cry. ...Damn it."], [40, 30, 30]]],
		"boss_lines": [["ashen:abadonia", "You RAN. You left him. You left all of them. What kind of queen runs?"],
			["abadonia", "A frightened girl of sixteen. That's who. And she lived. And she found a family again."],
			["ashen:abadonia", "...A family? You don't deserve one."], ["commander", "She does. And we're right here to prove it."]],
		"outro": [["ashen:abadonia", "...They stayed. All of them. Even knowing what I did."],
			["nar", "The ashen queen bowed her head, and became a frightened girl on a lion — and then simply a memory, warm and forgiven."],
			["nar", "'Thank you, little sister.' The ember king rose, smiled, and scattered into a thousand sparks that drifted up into a clear night sky."],
			["abadonia", "...Goodbye, Aurelion. I'll race the lions down the Grand Avenue for you. Every spring."],
			["nar", "When dawn came, the fires were gone. Abaddon was still ruined — but vines and flowers had already begun to climb the iron towers."],
			["xylia", "...I could rebuild it. Not the same. Better. If the Queen allows it."], ["abadonia", "The Queen allows it. On one condition: the Commander gets the tallest tower."],
			["nar", "— END OF ARC 7: ASHES OF ABADDON —   The lion finally ate his breakfast. Thank you for playing, Commander."]]},
	# ---- Arc 8: The Gilded Gate (the 4 November heroes)
	{"name": "The Gilded Gate", "bg": "asgard", "pool": ["hairly", "voodoo", "lizamorph", "slime", "roza"], "boss": "hairly", "variant": "astral", "mirror": true, "boss_hp": 3.5, "boss_atk": 1.7,
		"mod": {"elem": "LIGHT", "atk": 0.25, "name": "Heaven's Gate: LIGHT units +25% ATK"},
		"intro": [["nar", "— ARC 8 —   THE GILDED GATE"], ["nar", "One morning, a golden gate appeared in the sky above Asgard. Nobody had built it. Nobody could open it."],
			["angela", "Commander. I am Angela, guardian of that gate. And I have failed — something slipped through it last night."],
			["shina", "An angel? Asking US for help? This is a first."],
			["?", "angela", ["We'll help. Tell us everything.", "What slipped through?", "You don't have to apologise."],
				["Thank you. Heaven chose well.", "A witch made of shadow and hair. She steals fates.", "...I'm a guardian. Failing is not allowed. But thank you."], [30, 30, 40]]],
		"mid": [["mora", "The hourglass sand is turning black near the gate. Someone is reading futures... and eating them."], ["angela", "That is her. Hairly, the Witch of Shadow Tresses."]],
		"mid2": [["nar", "In the clouds beyond the gate sat a woman wrapped in black hair, shuffling tarot cards made of other people's tomorrows."],
			["hairly", "...You came. Let me peek at your fate. Oh — it's so bright. I want it."]],
		"boss_lines": [["hairly", "Every card I draw is a stolen tomorrow. Yours would be the brightest in my deck."],
			["angela", "Not while I stand. Seraph's wings — open!"], ["commander", "Angela, together. You're not guarding this gate alone anymore."]],
		"outro": [["hairly", "...Fine. I'll give them back. All the futures. But I keep the deck. It's pretty."],
			["angela", "She surrendered? ...That was easier than heaven's records predicted."],
			["hairly", "I didn't surrender. I read your Commander's card. It said: 'Stay close to this one.' So I will."],
			["nar", "And so the witch who stole fates became the Commander's fortune teller."],
			["angela", "Commander. The gate shows four more cracks. Four more realms are bleeding through. ...Will you let me fly beside you?"]]},
	{"name": "Thousand-Coin Bazaar", "bg": "blackmarket", "pool": ["svormentis", "slime", "gumi_wolf", "ex_nymph", "cleara"], "boss": "svormentis", "variant": "astral", "mirror": true, "boss_hp": 3.0, "boss_atk": 1.3,
		"mod": {"elem": "EARTH", "atk": 0.25, "name": "Golden Tide: EARTH units +25% ATK"},
		"intro": [["ninger", "You there! Commander! Yes, you! Want to buy a lucky coin? Only one gold! ...Okay, ten gold."],
			["rumi", "A fellow merchant. I respect the hustle."], ["ninger", "I'm Ning Er, Princess of a Thousand Coins! And my bazaar is being EATEN."]],
		"mid": [["ninger", "Something huge swims under the market. It swallowed three stalls and a very angry chicken."], ["siv", "A sea monster in a market?! I'll hit it!"]],
		"mid2": [["nar", "From a fountain of gold coins rose a monstrous fish with a girl perched in its jaws, laughing."],
			["ninger", "Svormentis! The Devouring Maw! It eats coins — and it's been eating MY coins!"],
			["?", "ninger", ["Coins can be earned again.", "We'll get every coin back.", "Is the chicken okay?"],
				["...You're right. But they were LUCKY coins!", "Every single one? You're my favourite customer!", "THE CHICKEN IS FINE. Focus, Commander!"], [30, 40, 20]]],
		"boss_lines": [["nar", "The Maw opened wide enough to swallow the whole bazaar."], ["ninger", "Commander! Rain of Golden Fortune — I'll keep you all standing!"]],
		"outro": [["nar", "The Maw spat out ten thousand coins, three stalls, and a very relieved chicken, then sank back into the fountain, sulking."],
			["ninger", "My coins! My bazaar! ...Commander, from today you shop for free. Okay, ninety percent off."],
			["angela", "Two cracks sealed. The next one bleeds fire. Red fire."], ["mei", "...That would be my fault. Sorry. Hi. I'm Mei."]]},
	{"name": "Crimson Dojo", "bg": "dragonfire", "pool": ["ymir", "serpentia", "evy_blood_sage", "skelinch"], "boss": "ymir", "variant": "ashen", "mirror": true, "boss_hp": 2.8, "boss_atk": 1.35,
		"mod": {"elem": "FIRE", "atk": 0.25, "name": "Burning Dojo: FIRE units +25% ATK"},
		"intro": [["mei", "My dojo sits on a dragon's skeleton. Don't stare at the ears. Stare at the sword."], ["kali", "A hundred blades greet you, sister of the sword."],
			["mei", "...You have more swords than me. I hate you. Let's be friends."]],
		"mid": [["mei", "A queen of bones moved into my dojo. She sits on a skull throne and judges my katas."], ["zennyo", "The little dragons don't like her. She's sitting on their grandpa."]],
		"mid2": [["nar", "Atop a mountain of skulls sat Ymir, wrapped in ancient bandages, crowned in gold."],
			["kara", "...Ymir. I know her. I reaped her soul nine hundred years ago. She refused to go."],
			["mei", "Wait, who are YOU?"], ["kara", "Kara. The Phoenix Reaper. I'm here to finish a job."]],
		"boss_lines": [["nar", "'No reaper takes the Queen of the Bone Throne,' rattled a thousand skulls at once."],
			["kara", "Then I'll take you with company. Mei, left flank. Commander, give the order."], ["mei", "Since when do you give ME orders?!"]],
		"outro": [["nar", "The bone throne crumbled. Ymir's bandages fell away, and for a moment a tired old queen smiled — and finally let go."],
			["kara", "...She just wanted someone to say she ruled well. So I told her."],
			["mei", "That was... kind. For a reaper."], ["kara", "Don't tell anyone. Bad for the brand."],
			["angela", "One crack left. It's... humming. Mechanical."], ["spimei", "That's me. Hi. Please don't shoot my drones."]]},
	{"name": "Scarlet Engine", "bg": "space", "pool": ["svormentis", "hairly", "ymir", "ygg_naar", "eroghost"], "boss": "spimei", "variant": "mirror", "mirror": true, "boss_hp": 2.6, "boss_atk": 1.2,
		"mod": {"elem": "WIND", "atk": 0.25, "name": "Ion Wind: WIND units +25% ATK"},
		"intro": [["spimei", "I built a gate engine to fly between realms. It worked. Then it stopped listening to me."],
			["xylia", "You built THAT? It's beautiful. It's terrifying. Teach me."], ["spimei", "...Help me shut it down first. Then I'll teach you everything."]],
		"mid": [["gemora", "The engine is copying people who pass through the gates. It made a copy of Spimei."], ["spimei", "A copy of me without a heart module. That's... the worst version of me."]],
		"mid2": [["nar", "In the engine's core hovered a scarlet figure with drone wings — Spimei's face, but cold and blank."],
			["spimei", "I built her to be efficient. Efficient people don't feel anything. ...I almost was her."],
			["?", "spimei", ["You're not her. You came to us.", "Your heart module is my favourite part.", "Let's shut her down together."],
				["...Correct. I chose you. Logged.", "W-warning: overheating. That's your fault.", "Together. Efficiency increased by... a lot."], [30, 40, 30]]],
		"boss_lines": [["mirror:spimei", "Emotion detected in the original. Inefficient. Deleting."], ["spimei", "No. My emotions are the best thing I ever built."],
			["commander", "Everyone — Angela, Ning Er, Mei, Kara, Spimei — this is your arc. Show her!"]],
		"outro": [["nar", "The mirror powered down. The last crack in the Gilded Gate sealed with a soft chime."],
			["angela", "All four realms are stable. The gate is closed... and its five guardians are standing beside you, Commander."],
			["ninger", "Five new friends! That's worth more than a thousand coins!"], ["mei", "Fine. I'll stay. The food here is good."],
			["kara", "I'll stay too. Someone has to keep the reaper's job interesting."], ["spimei", "Staying. Heart module requires it."],
			["hairly", "...I already knew all of you would say that. I read the cards."],
			["nar", "— END OF ARC 8: THE GILDED GATE —   Welcome, new friends. Thank you for playing, Commander."]]},
	# ---- Arc 9: The Wild Hunt (Luby + the tamed beasts; 4 Nov part 2 foes)
	{"name": "Howling Wilds", "bg": "outland", "pool": ["gumi_wolf", "scomantis", "skelinch", "ex_nymph", "kurenai"], "boss": "scomantis", "variant": "feral", "mirror": true, "boss_hp": 4.2, "boss_atk": 1.9,
		"mod": {"elem": "WIND", "atk": 0.25, "name": "Hunting Gale: WIND units +25% ATK"},
		"intro": [["nar", "— ARC 9 —   THE WILD HUNT"], ["nar", "Three nights after the Gilded Gate closed, a horn sounded across the Outlands. Long. Low. Hungry."],
			["nar", "In every camp, every tamed beast lifted its head at once — and their eyes turned green."],
			["luby", "Nyaa— Commander! My mecha cat bit me! He NEVER bites me! Something is calling him!"],
			["gumi_wolf", "...Grrr... the horn... it sings... Master, hold my collar. Please. Don't let me go to it."],
			["?", "luby", ["We'll find who's blowing that horn.", "Your cat will be okay, Luby.", "Everyone keep your companions close."],
				["Yes! And I'm biting THEM back!", "...Promise? He's all I have. He's made of scrap and he's perfect.", "Good plan. Tie them to the cathedral. With bows. Cute bows."], [40, 30, 30]]],
		"mid": [["atalanta", "Tracks. Hundreds of them. All heading to the same place — the Wild Hunt's camp."], ["luby", "And they're not running away. They're running TO something."]],
		"mid2": [["nar", "On a ridge of black thorns stood an emerald scorpion girl, her stinger glowing with the same green light as the horn."],
			["scomantis", "Click-click. The Horn calls, and we answer. Why should beasts kneel to people?"],
			["gumi_wolf", "Because some people... scratch behind your ears. And mean it."]],
		"boss_lines": [["feral:scomantis", "Emerald venom for the tamers! The Hunt takes back what is ours!"], ["luby", "He's not yours! He's MINE! — Mecha-Cat, pounce!"],
			["commander", "Don't hurt her more than we need to. She's not the enemy. The horn is."]],
		"outro": [["nar", "The green light drained from the scorpion girl's eyes. She sat down in the dust and shivered."],
			["scomantis", "...Click. I was... somewhere loud. And angry. And you pulled me out."],
			["luby", "Wanna come home with us? We have snacks. And a very forgiving Commander."],
			["scomantis", "...Snacks. Yes. Click-click."], ["atalanta", "The tracks go south. Toward the hot springs. Something big is bathing there."]]},
	{"name": "Serpent Springs", "bg": "pool", "pool": ["serpentia", "slime", "scomantis", "voodoo", "nagini", "rin"], "boss": "serpentia", "variant": "feral", "mirror": true, "boss_hp": 3.5, "boss_atk": 1.8,
		"mod": {"elem": "FIRE", "atk": 0.25, "name": "Scalding Springs: FIRE units +25% ATK"},
		"intro": [["nar", "The springs of the south steam day and night. Today the water was boiling — and singing the horn's song."],
			["zennyo", "That steam smells like dragon. Cousin dragon. Angry cousin dragon."],
			["luby", "Mecha-Cat hates water. He's shaking. ...Okay, I'm also shaking. Nyaa."]],
		"mid": [["schylua", "The water froze where I touched it, then melted again in a second. Something in there is VERY warm."], ["zennyo", "Something with scales. Lots of scales."]],
		"mid2": [["nar", "From the boiling pool rose a lamia wrapped in flame-scales, coiling around a burning orb."],
			["serpentia", "Sssso the tamers come. Did you know I used to sleep here peacefully? Then the horn woke me. It's so loud."],
			["?", "zennyo", ["We can make it quiet again.", "Zennyo, talk to her. Dragon to dragon.", "Everyone, cool her down!"],
				["...Quiet. She'd like that. So would I.", "...Cousin. Come out of the noise. I'll sing you something softer.", "Schylua! Ice! Lots of ice!"], [30, 40, 30]]],
		"boss_lines": [["feral:serpentia", "HSSSS! The Horn says coil, crush, burn!"], ["zennyo", "Then listen to me instead! Dragon King's Daughter — FLAME, ANSWER ME!"],
			["commander", "Hold the line. When she tires, we talk."]],
		"outro": [["nar", "The springs cooled. The lamia sank into the water up to her chin and closed her eyes."],
			["serpentia", "...It's quiet. Oh, it's so quiet. Thank you, little cousin."], ["zennyo", "Anytime. ...I'm not little."],
			["luby", "Two down! But the horn's still blowing. From the north now. From... a carnival?"],
			["hairly", "I drew a card. The Puppet. Someone up there is pulling strings — and not only the beasts'."]]},
	{"name": "The Puppet Fair", "bg": "necro", "pool": ["lizamorph", "eroghost", "skelinch", "veyr_nok", "graeae"], "boss": "voodoo", "variant": "feral", "mirror": true, "boss_hp": 2.6, "boss_atk": 1.4,
		"mod": {"elem": "LIGHT", "atk": 0.25, "name": "Fairground Lights: LIGHT units +25% ATK"},
		"intro": [["nar", "A carnival nobody remembered building stood in the northern ruins. Music boxes played the horn's song, slightly out of tune."],
			["vexira", "Ooh, a carnival! With rides! And clowns! ...Why are all the clowns staring at me?"],
			["skelinch", "Yo, Commander. Hellfire Punk, reporting. The horn grabbed me too. Then it got bored and let go. Rude."]],
		"mid": [["lucidria", "Every stall has a puppet. Every puppet looks like someone we've tamed."], ["luby", "There's one of Mecha-Cat. It's... cute? No. Creepy. Cute-creepy."]],
		"mid2": [["nar", "On a stage at the heart of the fair, a porcelain doll danced on strings that rose into the dark — strings tied to the Horn itself."],
			["voodoo", "Stitched together and stitched to the Horn. I dance when it pulls. I don't want to dance anymore."],
			["skelinch", "Then let's cut the strings. I've got fire for fists. Fire beats string. Everyone knows that."]],
		"boss_lines": [["feral:voodoo", "Dance, dance, dance — the Horn's song never stops!"], ["skelinch", "It does now! Hellfire Gauntlets — BURN THE STRINGS!"],
			["commander", "Aim for the strings, not the doll!"]],
		"outro": [["nar", "One by one the strings snapped. The doll fell — and Vexira caught her before she hit the stage."],
			["voodoo", "...I'm not dancing. I'm just... sitting. Is this what it's like?"], ["vexira", "Yep. Sitting is great. Ten out of ten. You'll love it."],
			["nar", "Above the fair, the cut strings drifted upward and vanished into a black, crawling shadow — and the Horn sounded one last time."],
			["luby", "...That came from home. From the cathedral. Mecha-Cat is at the cathedral! NYAA, Commander, RUN!"]]},
	{"name": "The Last Hunt", "bg": "blackhole", "pool": ["lizamorph", "gumi_wolf", "serpentia", "skelinch"], "boss": "luby", "variant": "feral", "mirror": true, "boss_hp": 2.0, "boss_atk": 1.0,
		"mod": {"elem": "WIND", "atk": 0.3, "name": "The Wild Hunt: WIND units +30% ATK"},
		"intro": [["nar", "The cathedral was dark. In the courtyard sat the Horn — and wrapped around it, a crawling shadow with a hundred limbs."],
			["lizamorph", "...hungry... the Horn feeds me every bond it breaks... so many bonds here... so warm..."],
			["nar", "And beside it stood Luby. Green eyes. Green claws. Her mecha cat purring at her feet like a war engine."],
			["feral:luby", "Nya. Commander. The Horn says I'm free now. No collars. No snacks. Just the Hunt."],
			["luby", "...That's not me. That's me — but without the part that loves you. Commander, please. Get her back. Get ME back."]],
		"mid": [["gumi_wolf", "Master. The shadow drinks the bonds. Every pat. Every gift. Every 'good girl'. It wants all of it."],
			["scomantis", "Then we give it nothing. Click. We hold on tighter."]],
		"mid2": [["nar", "Every tamed beast in the cathedral stepped forward — Gumi, Scomantis, Serpentia, Voodoo, Skelinch — and stood beside the Commander."],
			["serpentia", "We were called by the Horn. Now we answer something else."],
			["?", "luby", ["Luby, remember the sunbeam on my desk?", "Your cat bit you — and you still loved him.", "Come home. Snacks are waiting."],
				["...The sunbeam. First come, first nap. ...I remember.", "...Because he's MINE. Scrap and all. Like you're mine.", "...There better be fish snacks. ...Nya. I'm coming."], [40, 40, 30]]],
		"boss_lines": [["feral:luby", "The Hunt never ends! Mecha-Cat — POUNCE!"], ["luby", "Mecha-Cat — STAY. ...Good boy. Now, Commander. Bring her home."],
			["commander", "Everyone — beasts and heroes together. This is the last hunt."]],
		"outro": [["nar", "The Horn cracked down the middle. The green light poured out of it like water and soaked into the earth."],
			["nar", "The feral Luby blinked, looked at her own claws, and burst into tears — and the real Luby hugged her until there was only one."],
			["luby", "...Nyaa. I'm back. I'm all here. ...Mecha-Cat, stop licking my face, you're made of METAL."],
			["lizamorph", "...hungry... still hungry... but... ...that hug... it was warm... can I... stay near it?"],
			["commander", "You can stay. But you only eat dinner. Not bonds."], ["lizamorph", "...dinner. ...yes. ...thank you."],
			["nar", "That night, for the first time, every beast in the cathedral slept beside someone who loved it."],
			["nar", "— END OF ARC 9: THE WILD HUNT —   Every bond held."]]},
	# ---- Arc 10: The Abyss Choir (Gala, Morana, Seraph, Tamo; Octra rides out of the Abyss)
	{"name": "Choir of the Abyss", "bg": "necro", "pool": ["lizamorph", "eroghost", "hairly", "voodoo", "selene", "lolth"], "boss": "octra", "variant": "hollow", "mirror": true, "boss_hp": 4.0, "boss_atk": 1.9,
		"mod": {"elem": "LIGHT", "atk": 0.3, "name": "Holy Ground: LIGHT units +30% ATK"},
		"intro": [["nar", "A week after the Hunt, the cathedral bells rang by themselves — thirteen times, at midnight."],
			["morana", "Don't be alarmed, Commander. I rang them. ...Well. Something rang them THROUGH me."],
			["commander", "And you are?"],
			["morana", "Morana. A priestess of the Black Chapel, below the Necropolis. My choir stopped singing three nights ago. Now something else sings in their place."],
			["seraph", "She's telling the truth. Every eye on my wings is looking down. At the floor. At what's under it."],
			["?", "morana", ["We'll go down there together.", "Why come to us?", "Is your choir alive?"],
				["...Thank you. I'll pray we all come back up.", "Because your cathedral is the only light left I trust.", "They're breathing. They just... won't stop singing her song."], [40, 30, 30]]],
		"mid": [["nar", "The Necropolis stairs went down, and down, and down. Every step, the singing got louder."],
			["seraph", "Heaven warned me about this place. 'The Abyss sings, and the Abyss eats.' I thought it was a metaphor."]],
		"mid2": [["octra", "Mm~ visitors. Do you like my choir? My beast hums the melody. I just... conduct."],
			["octra", "I'm Octra. I was sealed under this chapel for a thousand years. Then your Horn cracked — and so did my seal."],
			["morana", "You stole my sisters' voices!"], ["octra", "Borrowed. A thousand years is very quiet, priestess."]],
		"boss_lines": [["hollow:octra", "Sing with me, Commander! The Abyss Beast is SO hungry tonight~"], ["morana", "Black Mass Benediction — sisters, wake up!"],
			["seraph", "A thousand eyes, open! Judge her!"]],
		"outro": [["nar", "The beast fell asleep mid-roar, curled up like a giant, many-eyed cat. The singing stopped."],
			["octra", "...Ow. Okay. Okay! You win. I'll give the voices back. ...It was just so quiet down here."],
			["morana", "Sisters? ...They're waking up. They're humming a normal hymn. Thank you, Commander."],
			["octra", "But listen. I didn't break my seal alone. Someone helped. Someone with a sword, and a crown, and a lot of tails."],
			["nar", "Far above, a column of golden foxfire rose from the Caldera."]]},
	{"name": "Queen of Foxfire", "bg": "dragonfire", "pool": ["gumi_wolf", "skelinch", "serpentia", "octra"], "boss": "tamo", "variant": "ashen", "mirror": true, "boss_hp": 2.2, "boss_atk": 1.1,
		"mod": {"elem": "FIRE", "atk": 0.3, "name": "Foxfire Caldera: FIRE units +30% ATK"},
		"intro": [["nar", "Dragonbone Caldera was burning gold. In the middle of the flames, a woman leaned on a greatsword taller than she was."],
			["ashen:tamo", "Commander of the cathedral. I am Tamo, Queen of the Nine Tails. I broke the Abyss seal. I would do it again."],
			["gala", "Oh, darling, she's FURIOUS. I love her already. ...Hi. I'm Gala. I set things on fire too. We should be friends."],
			["commander", "Why break the seal?"],
			["ashen:tamo", "The Horn took my people. Every gumi fox in the Caldera ran to the Hunt. I needed an army to bring them back. The Abyss offered one."]],
		"mid": [["gumi_wolf", "Awoo... My Queen. We came home. We were with the Commander all along."],
			["ashen:tamo", "...Gumi?"]],
		"mid2": [["tamo", "...My foxes are safe. Fed. Petted. And I burned half a mountain for nothing."],
			["?", "tamo", ["Not for nothing. You were protecting them.", "You can come home with us.", "Gala thinks you're cool."],
				["...A queen protects. Even when she's wrong. ...Thank you for saying it.", "Home. ...With my foxes? ...Very well. Briefly. Permanently.", "...The parasol woman? Hmph. ...She has good taste."], [40, 40, 25]],
			["ashen:tamo", "But the foxfire doesn't listen to me anymore! It burns on its own — stop me, Commander!"]],
		"boss_lines": [["ashen:tamo", "Nine tails, one blade! Foxfire Greatsword!"], ["gala", "Nebula Parasol — darling, let's cool her down with MORE fire!"],
			["seraph", "Gala, that is not how fire works!"], ["commander", "Everyone together — bring the Queen home!"]],
		"outro": [["nar", "The golden flames folded back into nine tails, and the Queen sat down hard in the ash."],
			["tamo", "...Hmph. Defeated by a Commander, a priestess, an angel and a pyromaniac. My ancestors are weeping."],
			["gala", "Your ancestors are welcome to come to the party, darling."],
			["octra", "So... can I come too? My beast is house-trained. Mostly. ...It ate a door once."],
			["morana", "Everyone is welcome under the cathedral roof. Even Abyss girls. Even foxes. ...Especially the Commander."],
			["nar", "— END OF ARC 10: THE ABYSS CHOIR —   But far to the north, snow began to fall upward."]]},
	# ---- Arc 11: The Frostbound Crown (Valeria, Schylua, Micca, Aqua, Rubby; the Winter Crown wakes)
	{"name": "Frostvale Pass", "bg": "ice", "pool": ["slime", "scomantis", "skelinch", "ymir", "rin"], "boss": "schylua", "variant": "frost", "mirror": true, "boss_hp": 3.2, "boss_atk": 1.5,
		"mod": {"elem": "FIRE", "atk": 0.3, "name": "Biting Cold: FIRE units +30% ATK"},
		"intro": [["nar", "One morning the cathedral woke up under snow. Inside. On the altar, on the beds, in Gala's teacup."],
			["gala", "Darling, my tea is a SNOWBALL. Who did this? Confess, and I'll only set you a little bit on fire."],
			["valeria", "...No one did it, Gala. It's the Winter Crown of Frostvale. It woke up last night. I felt it — like ice behind my eyes."],
			["commander", "Your crown? Where is it?"],
			["valeria", "Locked in the vault at the top of Frostvale Pass. It chooses a queen who never thaws. Every hundred years it tries to choose again."],
			["?", "valeria", ["Then we climb the pass together.", "Are you alright, Valeria?", "Rubby, bring fireworks."],
				["...Together. Yes. Snow is lighter with two sets of footprints.", "...My hands are cold. Hold them for a minute? ...Only a minute.", "Rubby? ...Oh no. Oh, that's actually a good idea."], [40, 35, 25]]],
		"mid": [["nar", "Halfway up the pass, the snow stopped falling and started hanging in the air, perfectly still."],
			["rubby", "Hey, Commander! I packed forty-two firework bombs! For warmth! ...And twelve for fun!"],
			["valeria", "Rubby. If you start an avalanche, I am leaving you in it."]],
		"mid2": [["nar", "At the top of the pass, a reaper stood in the wind. Her scythe was frozen to her hands."],
			["frost:schylua", "...Turn back. The Crown said. No one passes. ...I don't want to hurt you. I just can't stop."],
			["valeria", "Schylua? You're the guardian of the vault — the Crown got you first."]],
		"boss_lines": [["frost:schylua", "Frost Reaper — harvest of silence!"], ["rubby", "Bomb Belle special! Hot hot HOT — sorry, Schylua!"],
			["commander", "Break the ice, not the girl. Everyone, go!"]],
		"outro": [["nar", "Rubby's fireworks bloomed over the pass, and the ice on Schylua's hands cracked like a sugar shell."],
			["schylua", "...Warm. That's... loud. And warm. ...Thank you. I've been standing there for three days."],
			["valeria", "The vault, Schylua. Is the Crown still inside?"],
			["schylua", "...No. Someone came before the snow. Small. Purple. Laughing. She carried a box."],
			["micca", "(far away) Aaachoo! ...Huh. Someone must be talking about me~"]]},
	{"name": "Aurora Observatory", "bg": "galaxy", "pool": ["svormentis", "slime", "lizamorph", "ymir", "vaelith_nova", "orbis_bunny"], "boss": "micca", "variant": "frost", "mirror": true, "boss_hp": 2.2, "boss_atk": 0.85,
		"mod": {"elem": "LIGHTNING", "atk": 0.3, "name": "Aurora Storm: LIGHTNING units +30% ATK"},
		"intro": [["nar", "The trail of tiny footprints ended at an observatory where the northern lights were tied in knots."],
			["atalanta", "I ran ahead! Footprints, box tracks, candy wrappers. Commander, our thief is NOT a professional."],
			["schylua", "...She hums while she steals. It's very... annoying."],
			["commander", "Micca. Of course it's Micca."]],
		"mid": [["micca", "Ehehe~ Found me! Okay, okay. A lady in white gave me a box. She said 'open it and every day becomes a snow day'!"],
			["micca", "Who says no to infinite snow days?! ...I didn't know the box was a CROWN until it started talking."],
			["atalanta", "Micca, it's been talking and you kept carrying it?"], ["micca", "...It said I was cute."]],
		"mid2": [["frost:micca", "Hehe... hehehe... it's so quiet in here... the Crown says pranks are better when everyone is frozen..."],
			["?", "micca", ["Micca, it's lying to you.", "Pranks need people to laugh.", "I'll trade you cake for the box."],
				["...Lying? ...But it was so nice to me...", "...Laughing. Right. Frozen people don't laugh. That's... no fun at all.", "C-cake? ...What kind? ...No! Focus, Micca!"], [35, 40, 30]],
			["frost:micca", "...Too late! The box won't let go! Open — Pandora Blizzard!"]],
		"boss_lines": [["frost:micca", "Chaos Box — everything becomes SNOW!"], ["atalanta", "Thunderstep! I'm faster than your blizzard!"],
			["valeria", "Micca, hold on — we're getting you out of there!"]],
		"outro": [["nar", "The box sprang open with a sound like a sneeze. Snow, ribbons and one rubber chicken burst out of it."],
			["micca", "...Sorry. I'm really, really sorry. I just wanted everyone to have a fun day."],
			["valeria", "You're forgiven. You were tricked. ...But where is the Crown, Micca? The box is empty."],
			["micca", "It jumped out on the first day. It said it wanted 'a queen who holds water'. Then it flew south, toward the sea."],
			["aqua", "(far away, at the shore) ...Why is my chalice so cold?"]]},
	{"name": "The Glass Sea", "bg": "aqua", "pool": ["serpentia", "slarkoi", "slime", "octra", "octavia"], "boss": "aqua", "variant": "frost", "mirror": true, "boss_hp": 3.6, "boss_atk": 1.4,
		"mod": {"elem": "FIRE", "atk": 0.3, "name": "Thaw Line: FIRE units +30% ATK"},
		"intro": [["nar", "The sea had frozen flat as a mirror, all the way to the horizon. Waves stood still in the middle of breaking."],
			["rubby", "Whoa! We can WALK on the ocean! ...Commander, why does nobody else look excited?"],
			["cthollia", "Because my tide stopped singing. Every creature below the ice is holding its breath, little bomb girl."],
			["valeria", "Aqua's chalice holds the sea's heart. If the Crown found her, the whole coast stops moving."]],
		"mid": [["cthollia", "I went to wake her. She looked at me like I was a stranger — and froze my tentacle to the pier."],
			["micca", "That's the Crown. It did the same to me. It makes your best thing feel like the only thing."]],
		"mid2": [["frost:aqua", "Don't come closer. The water is finally still. No storms. No drowning. No one gets hurt."],
			["?", "aqua", ["Still water isn't alive, Aqua.", "You always loved the rain.", "Let the tide come back."],
				["...Alive. ...It's so quiet that I forgot what alive sounds like.", "...Rain. ...Tea parties in the rain. ...I'd almost forgotten.", "...If I let go... will it hurt?"], [40, 35, 25]],
			["frost:aqua", "No... the Crown says if I let go, the world floods. I won't let go!"]],
		"boss_lines": [["frost:aqua", "Chalice of the Tides — freeze, and never move again!"], ["cthollia", "Little sister, the tide misses you. Sing with me!"],
			["rubby", "One more firework — aim for the crown, not the cup!"]],
		"outro": [["nar", "With a crack that echoed for miles, the Glass Sea broke into a million singing pieces, and the waves remembered how to fall."],
			["aqua", "...Oh. Oh, it's raining. I'm soaked. ...It's wonderful."],
			["cthollia", "Welcome back, little cup. ...Now unfreeze my tentacle, please."],
			["aqua", "Commander, the Crown slipped off my head before the ice broke. It went home. To Frostvale. To the throne."],
			["valeria", "...Then it's waiting for me. It always was."]]},
	{"name": "Throne of Frostvale", "bg": "ice", "pool": ["ymir", "scomantis", "skelinch", "serpentia", "cleara", "snuki", "wyrm", "yvar"], "boss": "valeria", "variant": "frost", "mirror": true, "boss_hp": 1.2, "boss_atk": 0.8,
		"mod": {"elem": "FIRE", "atk": 0.35, "name": "Hearth Oath: FIRE units +35% ATK"},
		"intro": [["nar", "The palace of Frostvale was carved out of a single glacier. In the throne room, the Winter Crown floated alone, waiting."],
			["valeria", "Every hundred years it chooses. A hundred years ago, it chose my grandmother. She never smiled again."],
			["valeria", "Commander... if it chooses me, promise me something. Don't let me become a statue on a throne."],
			["?", "valeria", ["I promise. I'll drag you out.", "It won't choose you. I won't let it.", "Then let's break it first."],
				["...Drag me. Even by the hair. ...Thank you.", "...Brave. Foolish. ...I like that about you.", "...Break a royal relic. ...My grandmother would faint. Let's do it."], [40, 30, 35]]],
		"mid": [["schylua", "...The Crown's guards are made of old snow. They're not alive. You can hit them as hard as you want."],
			["atalanta", "Finally, an enemy that won't feel bad! THUNDERSTEP!"]],
		"mid2": [["nar", "The Crown dropped onto Valeria's head before anyone could move. Her breath turned to frost in the air."],
			["frost:valeria", "...So this is what it feels like. Nothing hurts. Nothing is warm. Nothing is anything."],
			["frost:valeria", "Leave, Commander. A queen who never thaws does not need anyone. ...Not even you."],
			["commander", "You told me not to let you become a statue. I'm keeping my promise."]],
		"boss_lines": [["frost:valeria", "Frostvale Empress — Eternal Winter!"], ["rubby", "Everyone, cover your ears — GRAND FINALE BOMB!"],
			["aqua", "Rain on the throne! Melt, melt, melt!"], ["commander", "Valeria — come back to us!"]],
		"outro": [["nar", "The Winter Crown split down the middle, and the warmth of forty-two fireworks rolled through the glacier halls."],
			["valeria", "...It's warm. ...My cheeks are warm. ...Commander, am I... smiling?"],
			["schylua", "...You're crying too. ...It's okay. Both are allowed."],
			["micca", "So! Can we still have ONE snow day? A normal one? With snowmen and cocoa and nobody frozen?"],
			["valeria", "...One snow day. Every winter. By royal decree. And the Commander builds the first snowman."],
			["nar", "— END OF ARC 11: THE FROSTBOUND CROWN —   That night, a paper lantern nobody remembered lighting began to glow."]]},
	# ---- Arc 12: The Dreaming Lantern (Lumeira, Glytta, Kara, Gemora; Rumi, Furu and Mora keep everyone awake)
	{"name": "The Sleeping Cathedral", "bg": "lobby", "pool": ["slime", "ex_nymph", "eroghost", "hairly", "nox", "bona", "pixie"], "boss": "glytta", "variant": "dream", "mirror": true, "boss_hp": 3.0, "boss_atk": 1.35,
		"mod": {"elem": "LIGHT", "atk": 0.3, "name": "Morning Bell: LIGHT units +30% ATK"},
		"intro": [["nar", "The morning bell did not ring. In every room of the cathedral, the heroes slept on, smiling, with a butterfly resting on each forehead."],
			["rumi", "Commander! Finally, someone awake! I've been shaking people for an hour. Nobody pays me for this!"],
			["furu", "It isn't a curse, Rumi. I prayed over them. They are... happy. Whatever they see, they don't want to leave it."],
			["mora", "The butterflies are Lumeira's. She fell asleep under the old festival lantern three nights ago. Her dream has been growing ever since."],
			["commander", "Then we go in after them. Can you get us inside the dream?"],
			["?", "rumi", ["Name your price, Rumi.", "We need an exorcist. We need you.", "I'll buy you mochi for a year."],
				["...Smart Commander. Half now, half when everyone's awake. Hold my hand, we're going in.", "...Hmph. Flattery doesn't pay the bills. ...But fine. For you, a discount.", "A YEAR?! ...Deal. No take-backs. I'm writing it down."], [30, 40, 35]]],
		"mid": [["nar", "Inside the dream, the cathedral was a theatre. Every seat was full of paper people, clapping in perfect time."],
			["furu", "Listen... the music never stops. The same song, again and again."],
			["rumi", "And nobody boos. Creepy. A real crowd always has one guy who boos."]],
		"mid2": [["nar", "On the stage, under a hundred lanterns, Glytta danced. Her feet were bleeding crystal, and she was still smiling."],
			["dream:glytta", "Commander! You came to watch! Sit, sit — this is my best encore yet. The four-hundredth!"],
			["?", "glytta", ["Glytta, your feet. Stop.", "The crowd is made of paper.", "Dance with me instead."],
				["...They don't hurt. Nothing hurts here. Isn't that... wonderful...?", "...Paper claps just as loud. ...Doesn't it?", "...With you? ...But if the song ends, they'll all go home..."], [40, 30, 35]],
			["dream:glytta", "No. No, the song can't end. If it ends, I'm just a girl standing still. One more encore — with you in it!"]],
		"boss_lines": [["dream:glytta", "Crystal Encore — the curtain never falls!"], ["rumi", "Sorry, twinkle-toes. Show's over. Exorcism Seal!"],
			["furu", "Gently, everyone. She is only dreaming."]],
		"outro": [["nar", "The last lantern on the stage went out, and the paper audience folded themselves away, one by one."],
			["glytta", "...Ow. Ow ow ow. My feet. ...Commander, how long was I dancing?"],
			["furu", "Three days, dear. Sit. Let me bandage them."],
			["glytta", "...It was so nice, though. Everyone clapped. ...You'd clap for me even if I messed up, right?"],
			["mora", "One awake. The butterflies are flying east, to the old graveyard. ...Kara sleeps there."]]},
	{"name": "The Field Without Endings", "bg": "forest", "pool": ["gumi_wolf", "scomantis", "voodoo", "evy_blood_sage", "anthis", "cow_girl", "liewom", "vespera"], "boss": "kara", "variant": "dream", "mirror": true, "boss_hp": 2.4, "boss_atk": 1.6,
		"mod": {"elem": "WATER", "atk": 0.3, "name": "Morning Dew: WATER units +30% ATK"},
		"intro": [["nar", "In Kara's dream the graveyard was gone. In its place lay a meadow where every flower was in bloom at once, and nothing had ever wilted."],
			["glytta", "It's pretty. ...Too pretty. Even the fallen leaves are jumping back onto the trees."],
			["rumi", "No ghosts. Not one. Commander, a graveyard with no ghosts is bad for business AND bad news."],
			["mora", "Kara guides the dead. It is the heaviest work any of us do. Of course she dreams of a world that doesn't need her."]],
		"mid": [["nar", "A phoenix chick hopped past, fell into the stream, and hopped out again dry. It had never burned. It had never been reborn."],
			["furu", "Nothing ends here. But... nothing is born, either. Look. The buds never open any further."],
			["glytta", "A dance with no last step. ...I know that one."]],
		"mid2": [["dream:kara", "Commander. Put the weapons down. There's black tea, and the birds are finally quiet. Nobody dies here."],
			["dream:kara", "Do you know how many hands I have let go of? Here, I never have to let go again."],
			["?", "kara", ["You never let go. You walked them home.", "Who walks with you, Kara?", "The tea has gone cold. Come back."],
				["...Home. ...That's what the old ones called it. I had forgotten that word.", "...No one. Death walks alone. ...Unless you're offering.", "...Cold? ...It was hot a moment ago. ...How long is a moment, here?"], [40, 35, 25]],
			["dream:kara", "...No. If I wake, the scythe is waiting. I'm so tired of the scythe. Phoenix — burn the door shut!"]],
		"boss_lines": [["dream:kara", "Phoenix Reaper — a harvest that never comes!"], ["glytta", "My turn to wake somebody! Crystal Step!"],
			["commander", "She's tired, not lost. Hold on, Kara!"]],
		"outro": [["nar", "A single petal fell. Then another. All across the meadow, the flowers finally let themselves finish blooming."],
			["kara", "...It ended. ...And it's still beautiful. Hm. I should have known that. I tell it to the dead every day."],
			["kara", "Commander. Next time I look that tired... don't wait three days. Bring tea. Sit with me."],
			["rumi", "Two awake! That's two invoices. Where next, clock lady?"],
			["mora", "Up. The butterflies are climbing past the clouds. Gemora is dreaming of the stars."]]},
	{"name": "The Star That Stayed", "bg": "space", "pool": ["svormentis", "lizamorph", "ymir", "octra", "code_zero", "sl_013", "sol"], "boss": "gemora", "variant": "dream", "mirror": true, "boss_hp": 3.4, "boss_atk": 1.25,
		"mod": {"elem": "EARTH", "atk": 0.3, "name": "Solid Ground: EARTH units +30% ATK"},
		"intro": [["nar", "Gemora's dream had no ground. Only a small warm star, and around it a ring of houses made of light."],
			["kara", "I know the look of a place that is already gone. This star died a long time ago."],
			["mora", "Her home. It went dark before she ever reached us. She does not speak of it. She files it under 'old data'."],
			["furu", "Then here, in the dream, the lights are still on. Oh, Gemora..."]],
		"mid": [["nar", "The people of light waved as the party passed. They said the same greeting, in the same voice, every time."],
			["rumi", "They're recordings. Like a shrine bell that only knows one note."],
			["glytta", "She's playing her memories on repeat. That's... the loneliest playlist I've ever heard."]],
		"mid2": [["dream:gemora", "Signal confirmed: Commander. Welcome to my home star. Population: everyone. Status: never offline."],
			["dream:gemora", "I have calculated it. If I stay asleep, the star stays lit. Probability of loss: zero. It is the correct answer."],
			["?", "gemora", ["A recording can't learn your new words.", "Your home is also with us now.", "What is the word for missing someone?"],
				["...New words. I learned 'mochi' last week. They... would not know 'mochi'.", "...Two homes. Insufficient data. ...Requesting more data. Please keep talking.", "...The word is... Error. I have the word. I do not want to say it."], [35, 40, 30]],
			["dream:gemora", "Warning. Warning. Wake-up signal detected. Rejecting. Cosmic Envoy — defend the star!"]],
		"boss_lines": [["dream:gemora", "Void Envoy — orbit lock! Nothing leaves this sky!"], ["kara", "Some lights are meant to be carried, not guarded. Let it go."],
			["rumi", "Hey, star girl! You still owe me three mochi! Wake up and pay!"]],
		"outro": [["nar", "The little star did not go out. It grew small enough to hold, and settled in Gemora's hands like a warm coin."],
			["gemora", "...Log entry. My home star is gone. I... miss it. That is the word. 'Miss'."],
			["gemora", "New data: saying the word did not delete the star. It is still in memory. And you are all still here. Curious."],
			["furu", "That's how it works, dear. Come, hold my hand on the way down."],
			["mora", "Three awake. Only the dreamer is left. She is at the roots of the great tree, at the very bottom of her own sleep."]]},
	{"name": "The Butterfly's Cradle", "bg": "bigtree", "pool": ["ex_nymph", "hairly", "serpentia", "skelinch", "lolth"], "boss": "lumeira", "variant": "dream", "mirror": true, "boss_hp": 1.5, "boss_atk": 0.9,
		"mod": {"elem": "LIGHT", "atk": 0.35, "name": "First Light: LIGHT units +35% ATK"},
		"intro": [["nar", "At the roots of the great tree hung the old festival lantern. Inside it, curled up like a cat, slept Lumeira, and a million butterflies breathed in time with her."],
			["mora", "The lantern is a wish-catcher. It was never meant to stay lit after the festival. It heard one wish too many."],
			["kara", "Whose wish?"],
			["mora", "Hers. On the last night she wished that nobody she loved would ever be sad again. The lantern took her at her word."],
			["?", "mora", ["Then we wake her kindly.", "A kind wish. A terrible lantern.", "Can you slow time while we talk to her?"],
				["...Kindly. Yes. She is the gentlest of us. She deserves a gentle morning.", "...Well put. I will add it to my diary tonight.", "...For you, Commander, I can give you one long minute. Use it well."], [40, 30, 35]]],
		"mid": [["nar", "The closer they came, the sleepier they grew. Rumi yawned first, then swore she had not."],
			["rumi", "I'm not sleepy. You're sleepy. ...Is that a pile of gold coins? It looks so soft..."],
			["glytta", "Rumi, no! Pinch her! Somebody pinch her!"],
			["gemora", "Advice: think of something unfinished. The dream cannot hold a person who still has plans."]],
		"mid2": [["dream:lumeira", "Mmm... Commander...? You're here too... Good. Now everyone is in my dream. Nobody is sad. Nobody is hurt."],
			["dream:lumeira", "Stay... It's warm... I made a garden for Glytta, and tea for Kara, and a star for Gemora... I can make one for you..."],
			["?", "lumeira", ["I'd rather be sad with you awake.", "Your butterflies are tired too.", "What did you dream for yourself?"],
				["...Sad... with me? ...That's a strange thing to choose. ...Why does it sound so nice?", "...Oh. ...Oh, they are. Their little wings are shaking. I didn't see...", "...For me? ...I forgot to make one. I was busy with everyone else's."], [40, 30, 35]],
			["dream:lumeira", "...No... if I wake up, the sad things come back... Just five more minutes... five more years... Astral Cocoon..."]],
		"boss_lines": [["dream:lumeira", "Astral Butterfly — sleep, and be happy forever..."], ["kara", "Even good dreams need an ending, little sage."],
			["gemora", "Wake-up signal at full power! Sending: 'We miss you'!"], ["commander", "Lumeira — good morning!"]],
		"outro": [["nar", "The lantern's flame shrank to a spark, then to nothing. A million butterflies opened their wings at once, and it was morning."],
			["lumeira", "...Mmh. ...Good morning. ...Why is everyone crying? Did I... oh. Oh no. Was that all me?"],
			["furu", "You wished for something kind, dear one. It only went a little too far."],
			["lumeira", "I'm sorry. I thought happy meant never sad. But Kara's flowers were prettier when they fell... and Gemora's star..."],
			["glytta", "Hey. We all stayed in there because part of us wanted to. You don't get to carry that alone."],
			["lumeira", "...Then next time, I'll wish for something smaller. Like breakfast. With everyone. Awake."],
			["rumi", "Breakfast is on the Commander. It's in the contract. I wrote it down."],
			["nar", "— END OF ARC 12: THE DREAMING LANTERN —   A week later, an invitation arrived, sealed in green wax."]]},
	# ---- Arc 13: The Jade Masquerade (Ning Er, Mei, Angela, Scylla; Atalanta, Gala, Seraph and Morana crash the ball)
	{"name": "The Thousand-Coin Ball", "bg": "blackmarket", "pool": ["voodoo", "hairly", "scomantis", "svormentis", "roza", "selene"], "boss": "ninger", "variant": "jade", "mirror": true, "boss_hp": 3.0, "boss_atk": 1.35,
		"mod": {"elem": "WIND", "atk": 0.3, "name": "Whirling Waltz: WIND units +30% ATK"},
		"intro": [["nar", "The invitation read: 'A masquerade at the Thousand-Coin Bazaar. Every guest receives a mask of jade. Every guest becomes who they wish to be.'"],
			["gala", "Darling, a masked ball! I have nine gowns and a moral duty to wear all of them."],
			["morana", "It is signed by Ning Er. ...It is not her handwriting. Ning Er dots every 'i' with a coin."],
			["atalanta", "I ran there and back already! Guests go in. Nobody comes out. And the music hasn't stopped for two days."],
			["commander", "Then we accept the invitation. Nobody puts on a mask."],
			["?", "gala", ["You may wear all nine gowns.", "Stay close to me in there.", "No mask, Gala. Not even a pretty one."],
				["...All nine? At once? Darling, you understand me better than my tailor.", "...Oh? Is that an order or an invitation? Either way, yes.", "...Not even the one with feathers? ...Fine. I'm already dazzling."], [30, 40, 35]]],
		"mid": [["nar", "Inside, a hundred guests danced in perfect circles. Behind every jade mask, the eyes were open, and not looking at anything."],
			["seraph", "I see them with all my eyes. Each one is acting a part. The baker is a duke. The duke is a pirate. None of them remember their names."],
			["atalanta", "That one is supposed to be the fastest runner in the world. HEY. That's MY part."]],
		"mid2": [["nar", "On a throne of coin chests sat the hostess, in a mask carved like a smiling fox."],
			["jade:ninger", "Welcome, welcome! Tonight I am not a merchant. Tonight I am a princess who never has to count anything again!"],
			["?", "ninger", ["You love counting, Ning Er.", "Who gave you that mask?", "A princess still pays her staff."],
				["...Counting... one, two... no! Princesses don't count! ...Do they?", "...A lady from the sea. She said every face is for sale. ...Why did I buy it?", "...S-staff? Wages! Overtime! Oh no, oh no, the ledger...!"], [35, 30, 40]],
			["jade:ninger", "No more ledgers! Guards, coins, chandeliers — the princess commands a thousand of everything!"]],
		"boss_lines": [["jade:ninger", "Thousand-Coin Decree — shower them in gold!"], ["gala", "A fox mask, darling? With THAT gown? Let me fix it — permanently."],
			["commander", "Aim for the mask, not the girl!"]],
		"outro": [["nar", "The fox mask cracked down the middle, and Ning Er sat down very suddenly among her coin chests."],
			["ninger", "...Commander? Why am I on a throne? Thrones are a terrible investment. No resale value."],
			["morana", "Who sold you the mask, child?"],
			["ninger", "A tall lady in a veil, smelling of salt. She paid in black pearls. She has three more masks. For 'the proud ones', she said."],
			["nar", "Somewhere above the bazaar, steel rang against steel, again and again, like a clock that could not stop."]]},
	{"name": "The Endless Duel", "bg": "dragonfire", "pool": ["skelinch", "ymir", "gumi_wolf", "serpentia", "lamia", "dra", "aeko", "tenchu"], "boss": "mei", "variant": "jade", "mirror": true, "boss_hp": 2.2, "boss_atk": 1.65,
		"mod": {"elem": "WATER", "atk": 0.3, "name": "Cool Heads: WATER units +30% ATK"},
		"intro": [["nar", "The duelling hall above the bazaar was full of broken swords. In the middle stood one girl in a rabbit mask, still in her stance."],
			["atalanta", "That's Mei! She's beaten forty challengers since yesterday. I counted the swords. She hasn't sat down once."],
			["seraph", "Her part is 'the swordswoman who has never lost'. The mask will not let her rest, because resting is how one loses."],
			["ninger", "I'm coming too. I sold tickets to this without knowing it. I intend to refund every one."]],
		"mid": [["nar", "Each defeated guest bowed, picked up a new sword and joined the back of the line again."],
			["gala", "They'll duel her forever, and she'll win forever. That's not a legend, darling. That's a treadmill."],
			["atalanta", "A race with no finish line. ...Okay, I get it now. That's actually horrible."]],
		"mid2": [["jade:mei", "Next. ...Commander? You too? Draw. I can't lose. I'm not allowed to lose. Next. Next. Next."],
			["?", "mei", ["You named every blade. Which one is this?", "You can lose to me. I won't tell.", "Mei, your hands are shaking."],
				["...This one is... is... I can't remember her name. I always remember their names...", "...Lose? ...What happens to a girl who loses? ...I forgot that too.", "...They're not. A master's hands never — ...they are. Why are they...?"], [40, 35, 30]],
			["jade:mei", "Enough talking! A blade that hesitates is a blade that breaks. Crimson Moon — draw!"]],
		"boss_lines": [["jade:mei", "Crimson Blade — one thousand and one victories!"], ["atalanta", "Bet I can dodge all thousand! Thunderstep!"],
			["ninger", "Full refund for everybody! Starting with you, Mei!"]],
		"outro": [["nar", "The rabbit mask fell in two halves. Mei's sword followed it to the floor, and she sat down for the first time in two days."],
			["mei", "...I lost. ...Huh. The sky didn't fall. My ears are still on. ...Commander, I'm so hungry."],
			["ninger", "Carrots. On the house. I am never saying those words again, so enjoy them."],
			["mei", "The veiled lady watched me fight. She said the next mask was for 'the one who judges everyone but herself'."],
			["seraph", "...Angela. Sister, no."]]},
	{"name": "The Hall of Verdicts", "bg": "asgard", "pool": ["lizamorph", "octra", "eroghost", "evy_blood_sage", "amatera", "gilda", "undying", "gru"], "boss": "angela", "variant": "jade", "mirror": true, "boss_hp": 3.4, "boss_atk": 1.3,
		"mod": {"elem": "DARK", "atk": 0.3, "name": "Honest Shadows: DARK units +30% ATK"},
		"intro": [["nar", "The ballroom's upper gallery had become a courtroom. Masked guests stood in rows, each waiting to be told what they were guilty of."],
			["seraph", "Angela is the kindest of the Valkyries. But she has always believed kindness must be earned. The mask has only removed the kindness."],
			["morana", "A judge who cannot doubt. I have buried people who were sentenced by such judges."],
			["mei", "She sentenced a man for stepping on someone's foot in a waltz. A hundred years of polishing floors."]],
		"mid": [["nar", "A guest was dragged forward for the crime of laughing too loudly. The gavel fell before he could speak."],
			["gala", "Darling, if loud laughter is a crime, I'm facing several lifetimes."],
			["seraph", "I have a thousand eyes, and I still cannot see where my sister went behind that mask."]],
		"mid2": [["jade:angela", "Commander. You stand accused of leniency. Of forgiving the lazy, the loud and the late. How do you plead?"],
			["?", "angela", ["Guilty. And I'd forgive you too.", "Who judges the judge, Angela?", "You once cried over a broken bird."],
				["...Forgive... me? I have done nothing that requires — ...have I?", "...No one. No one may. ...That is the rule. ...Who made that rule?", "...It had a broken wing. I held it all night. ...That is not relevant to this court!"], [40, 30, 35]],
			["jade:angela", "Objection overruled. All objections overruled. The sentence is light itself — Seraphic Verdict!"]],
		"boss_lines": [["jade:angela", "Seraphic Valkyrie — judgement without appeal!"], ["seraph", "Sister, I appeal. On behalf of everyone you love."],
			["morana", "Let the Black Priestess speak for the defence."]],
		"outro": [["nar", "The owl mask shattered on the courtroom floor, and the rows of the condemned blinked, and began to remember their own names."],
			["angela", "...I sentenced a man for laughing. Seraph, I sentenced a man for LAUGHING."],
			["seraph", "And you will apologise to him yourself. That is my verdict. It comes with a hug."],
			["angela", "The veiled one stood beside my chair the whole time. She whispered each sentence before I spoke it."],
			["morana", "Then the last mask is her own. Commander — the lowest cellar of the bazaar opens onto the sea."]]},
	{"name": "Maskmaker's Grotto", "bg": "aqua", "pool": ["slarkoi", "serpentia", "octra", "lizamorph", "xaniyus", "nox"], "boss": "scylla", "variant": "jade", "mirror": true, "boss_hp": 1.6, "boss_atk": 0.9,
		"mod": {"elem": "EARTH", "atk": 0.35, "name": "Solid Footing: EARTH units +35% ATK"},
		"intro": [["nar", "Below the bazaar, the sea had carved a grotto. On every wall hung faces of jade: smiling, weeping, proud. In the middle, a workbench, and a veiled woman carving one more."],
			["angela", "Scylla. The Kraken Queen. But she guards the deep trenches. She has not come ashore in years."],
			["morana", "Because the last time she did, a village rang its bells and ran from her. I conducted the apology service. Nobody attended."],
			["?", "morana", ["Then she never got her apology.", "A mask so no one would run.", "Let me speak to her first."],
				["...No. She did not. I have thought about that empty chapel many times.", "...Yes. I believe that is exactly what she is carving.", "...Go gently, Commander. Monsters have the thinnest skin of all of us."], [35, 40, 30]]],
		"mid": [["nar", "The masks on the walls whispered as they passed, each in a stolen voice: a baker, a duke, a girl who had wanted to be brave."],
			["ninger", "She wasn't selling masks. She was buying faces. Every guest who wore one left a little of theirs behind."],
			["mei", "To build one face nobody would run from. ...That's the loneliest shopping list I've ever heard."]],
		"mid2": [["jade:scylla", "You broke my ball. My beautiful ball, where everyone was someone lovely, and no one screamed when I walked in."],
			["jade:scylla", "Look. It is nearly finished. A face made from a hundred kind faces. When I wear it, no bell will ever ring for me again."],
			["?", "scylla", ["I'm not running. Look at me.", "A borrowed face can't be loved for you.", "Take off the veil. Let me see you."],
				["...You are not. ...Your knees are shaking, but you are not. ...Why?", "...Then what is left for the one underneath? Tell me that, little Commander.", "...No one has asked that. They ask me to leave. They never ask to see."], [40, 35, 30]],
			["jade:scylla", "...Lies. Kind lies, but lies. Everyone runs in the end. Kraken — drown the lamps!"]],
		"boss_lines": [["jade:scylla", "Kraken Abyss Queen — a hundred faces, and none of them mine!"], ["angela", "This court finds you... lonely. The sentence is company."],
			["gala", "Darling, a hundred masks and not ONE matching gown. We will fix that!"], ["commander", "Scylla — we're staying right here!"]],
		"outro": [["nar", "The unfinished mask slipped from the workbench and broke. Along the walls, a hundred jade faces sighed, and went home to their owners."],
			["scylla", "...You are all still here. ...The tide is in, the lamps are out, I have shown you everything, and you are still here."],
			["morana", "There is a chapel that owes you a service, Kraken Queen. This time I will fill the pews myself."],
			["gala", "And afterwards, a real ball. No masks. I'll lend you gown number seven. It has room."],
			["scylla", "...A ball where they can see me. ...I will need to practise not looming. Commander... will you count the steps with me?"],
			["nar", "— END OF ARC 13: THE JADE MASQUERADE —   Thank you for playing, Commander. More stories are coming."]]},
]
const STAGES_PER_CHAPTER := 6

## Interludes: battle-free story episodes unlocked after each arc (first read = reward + Bond for the cast).
const INTERLUDES := [
	{"id": "i1", "name": "Tea at the Cathedral", "req": 36, "bg": "lobby", "cast": ["shina", "fidelia", "furu"],
		"lines": [["nar", "A quiet afternoon, one week after the first Eclipse."], ["shina", "Commander! I made tea. It's... a little burnt. Dragon fire is hard to control."],
			["fidelia", "Tea isn't supposed to be on fire, Shina."], ["furu", "It's the thought that counts! ...Mostly."],
			["shina", "Hey, Commander. When this all started, I said I wasn't waiting for you. That was a lie. I waited every day."],
			["?", "shina", ["I'll always come back.", "I know. I waited too.", "The tea's actually good."],
				["...Hmph. You'd better.", "W-wha— don't say it so easily!", "Liar. But thanks."], [30, 40, 20]],
			["furu", "The bells sound different now. Lighter. Like the city is breathing again."], ["fidelia", "Enjoy it. Peace is a thing you have to protect, too."]]},
	{"id": "i2", "name": "The Freed Ones", "req": 60, "bg": "forest", "cast": ["kali", "abadonia", "zennyo", "vexira"],
		"lines": [["nar", "The four heroes freed from the Second Eclipse gathered by the river, not quite sure how to be ordinary again."],
			["kali", "I polish my blades every night. I keep thinking one of them will speak in that voice again."], ["abadonia", "My lion won't let me sleep alone. He sits by the door. Every night."],
			["zennyo", "The little dragons forgave me first. They were faster than me at that."],
			["vexira", "...I was the first one taken. Everything you all went through started with me."], ["vexira", "Ara~ I don't really know how to apologise. I've never had to before."],
			["kali", "Then don't. Just stay. That's enough."], ["?", "vexira", ["You're one of us now.", "We'll learn it together.", "Start with 'sorry'. It's easy."],
				["...One of us. Hmm. I like the sound of that.", "Together. That's a word I could get used to.", "S-sorry. ...Was that right?"], [40, 30, 20]],
			["zennyo", "Big sister Shina says breakfast is at the cathedral. She'll burn the eggs. Let's go anyway."]]},
	{"id": "i3", "name": "Letters from Tomorrow", "req": 84, "bg": "galaxy", "cast": ["mora", "valeria", "eropatra", "fidelia"],
		"lines": [["nar", "Inside the cracked hourglass, Mora found three letters that had not existed the day before."],
			["mora", "Valeria. This one is yours. It's... your handwriting."], ["valeria", "'To me, in the warm years: don't wait for him to be gone to say it. Say it every winter.' ...Hmph."],
			["eropatra", "Mine says: 'Rule nothing. Keep everything that matters close.' How dull. ...How true."],
			["fidelia", "'The shield isn't heavy when someone else is holding the other side.' ...I'll remember that."],
			["mora", "And there's one for the Commander. It only says: 'Thank you for staying. — Mora, from a quieter morning.'"],
			["?", "mora", ["Thank her for me.", "You're the Mora I want.", "Let's write one back."],
				["...I'll try. Time is a slow postman.", "C-Commander. You can't say things like that so easily.", "A letter backwards through time. Yes. Let's."], [20, 40, 30]]]},
	{"id": "i5", "name": "Poolside Holiday", "req": 132, "bg": "pool", "cast": ["atalanta", "rubby", "aqua", "scylla"],
		"lines": [["nar", "Xylia kept her promise. The old starport was now a seaside resort — with a very large pool."],
			["atalanta", "Race you to the far end! Loser buys shaved ice for everyone!"], ["aqua", "Please don't splash the tea. The tea is sacred."],
			["rubby", "I brought pool-safe fireworks~ They're waterproof! ...Mostly waterproof."], ["scylla", "...The water here is warm. Not like the sea. I think I like both."],
			["?", "scylla", ["Come swim with us, Scylla.", "Just relax. You earned it.", "Rubby, NO fireworks in the pool."],
				["...Fine. Just one lap. Next to you.", "Earned it... yes. I suppose I did.", "Too late. Look up."], [40, 30, 20]],
			["nar", "Somewhere above the resort, two new stars blinked — one cold and gentle, one gold and huge. Watching. Approving."]]},
	{"id": "i6", "name": "Pressed Flowers", "req": 156, "bg": "lobby", "cast": ["lucidria", "sven", "siv", "hyeonxa"],
		"lines": [["nar", "A week after the Second Oath, Lucidria opened the old book she had carried for a thousand years."],
			["lucidria", "Every page has a flower. One for every day I waited. I thought I would burn it once you came back."],
			["sven", "Don't. It's the road you walked. Roads are worth remembering."], ["hyeonxa", "...I'll archive it properly. In a place that doesn't flood this time."],
			["siv", "And I'll make a new cover! With a hammer! ...Gently!"],
			["?", "lucidria", ["Let's start a new book together.", "Add today's flower.", "I'll read every page."],
				["A new book. With both our names on the cover.", "Today... today I'll press a sunflower.", "It will take a very long time. ...Good. Stay that long."], [40, 30, 30]],
			["nar", "That evening, for the first time in a thousand years, Lucidria pressed a flower simply because it was pretty."]]},
	{"id": "i7", "name": "Lion's Onsen", "req": 180, "bg": "onsen", "cast": ["abadonia", "zennyo", "atalanta", "shina"],
		"lines": [["nar", "To celebrate the end of the fires, Eurnipha booked the whole hot spring inn. The lion was not allowed in. He sulked outside."],
			["abadonia", "...This is my first bath in three hundred years without dreaming of smoke."], ["shina", "Wait, you haven't bathed in THREE HUNDRED—"],
			["abadonia", "Without DREAMING of smoke, dragon. Listen properly."], ["zennyo", "The little dragons are making the water warmer. You're welcome."],
			["atalanta", "Race you to the cold plunge pool!"], ["abadonia", "...You're on. A queen never loses a race."],
			["?", "abadonia", ["You look lighter, Abadonia.", "Your brother would be happy.", "Don't drown Atalanta."],
				["...I feel lighter. Like I put down something heavy.", "...He would. He'd tease me for crying, too.", "No promises."], [30, 40, 20]]]},
	{"id": "i9", "name": "Bath Night for Beasts", "req": 228, "bg": "onsen", "cast": ["luby", "zennyo", "skelinch", "vexira"],
		"lines": [["nar", "After the Wild Hunt, the Commander declared a rule: every tamed beast gets a bath. The beasts declared war."],
			["luby", "Mecha-Cat does NOT go in water. He will RUST. ...Fine, he can have a towel bath."],
			["skelinch", "Yo, I'm a skeleton punk. Water goes right through me. ...Okay, it tickles."],
			["zennyo", "Cousin Serpentia brought her own hot spring. She just... coiled into the tub. The whole tub."],
			["vexira", "The voodoo doll asked if she's allowed to get wet. I said yes. She's been floating happily for an hour."],
			["?", "luby", ["Everyone did great today.", "Who's next? Gumi?", "Luby, it's your turn."],
				["Even the shadow thing? ...It said 'warm'. That counts.", "Gumi is hiding under the altar. With her nine tails sticking out.", "NYAA— no— okay, only if you wash my ears. Gently!"], [40, 30, 30]],
			["nar", "That night the cathedral smelled of soap, wet fur and fish snacks. Nobody minded."]]},
	{"id": "i8", "name": "Five New Faces", "req": 204, "bg": "lobby", "cast": ["angela", "ninger", "mei", "kara", "spimei"],
		"lines": [["nar", "The first dinner at the cathedral with all five newcomers. Shina insisted on cooking. Everyone else insisted she didn't."],
			["ninger", "I'll pay for takeout! ...With the Commander's money."], ["mei", "Are these carrots for me? ...They are, aren't they. Thank you."],
			["kara", "I don't usually eat. Reapers don't need to. ...But this smells nice."], ["spimei", "Drone delivery inbound. I ordered dessert for everyone. Efficiently."],
			["angela", "Commander. In heaven we eat alone, in silence. This is... loud. I love it."],
			["?", "angela", ["Welcome home, everyone.", "You'll get used to the noise.", "Shina, put down the frying pan."],
				["Home... yes. That's the word I was looking for.", "I hope I never do.", "FIRE! — oh. Too late."], [40, 30, 20]],
			["nar", "That night, the cathedral had thirty-two heroes, one oracle, and one very burnt dessert."]]},
	{"id": "i4", "name": "Starlight Afterparty", "req": 108, "bg": "asgard", "cast": ["shina", "eurnipha", "xylia", "cthollia"],
		"lines": [["nar", "Every hero in Euphoria came to the celebration on the roof of the cathedral. Above them, a new star was shining."],
			["xylia", "I redesigned the kitchen. Twice. Shina has been banned from it. Three times."], ["shina", "It was ONE omelette!"],
			["cthollia", "The sea is singing again. Louder than ever. I think it missed me."], ["eurnipha", "I made blankets for everyone. And one extra. For the star."],
			["nar", "High above, Noctis flickered — just once — as if waving."],
			["shina", "Hey, Commander. We did it. The future Mora was so scared of... it's not coming. You're staying. Right?"],
			["?", "shina", ["Right. Forever.", "As long as you'll have me.", "Only if you stop burning eggs."],
				["...Forever's a long time. Good.", "Idiot. That's forever, then.", "NEVER. Stay anyway!"], [40, 30, 20]],
			["nar", "And the Commander stayed."]]},
	{"id": "i10", "name": "Midnight Choir Practice", "req": 240, "bg": "lobby", "cast": ["morana", "seraph", "gala", "tamo"],
		"lines": [["nar", "The cathedral was quiet. Too quiet — Morana had decided everyone was joining the choir."],
			["morana", "Seraph, you're flat. Gala, you're on fire. Literally. Tamo, a queen still has to hold the note."],
			["seraph", "I'm an archangel. I'm never flat. ...My wing-eyes are just bad at reading sheet music."],
			["gala", "I'm not on fire, darling. I'm passionate. ...Okay, the hymn book is a little on fire."],
			["tamo", "A queen does not sing. ...A queen hums. Majestically."],
			["?", "morana", ["You all sound wonderful.", "Can I just listen?", "Let's sing together."],
				["...Liar. A very kind liar. I'll forgive you this once.", "...Then sit in the front row. I'll sing toward you.", "...Then hold my hand. So I don't lose the key."], [30, 35, 40]],
			["nar", "And for one night, the cathedral sang — badly, loudly, and happily."]]},
	{"id": "i11", "name": "Cocoa After the Thaw", "req": 264, "bg": "lobby", "cast": ["valeria", "schylua", "micca", "aqua", "rubby"],
		"lines": [["nar", "The first normal snow day in Frostvale history. The cathedral smelled of cocoa and slightly burnt marshmallows."],
			["rubby", "I made the marshmallows myself! With a firework! ...That's why they're black on the outside."],
			["micca", "I brought a box! ...It's just cookies! It's REALLY just cookies! Stop looking at me like that!"],
			["schylua", "...I built a snowman. ...It's the Commander. ...I gave it a scarf so it wouldn't be cold."],
			["aqua", "Valeria, your cocoa is getting cold. ...Oh. You want it cold. Right. Ice queen."],
			["valeria", "...Actually, I'd like it hot. For once. Commander, would you pour?"],
			["?", "valeria", ["Hot cocoa for the Empress.", "Only if you smile again.", "Let's share the mug."],
				["...Thank you. ...It's the best thing I've tasted in a hundred years. Don't tell Rubby.", "...Like this? ...Don't stare. Royal smiles are rationed.", "...Sh-share? ...Fine. You drink first. ...From the other side."], [30, 35, 40]],
			["nar", "Outside, the snow fell gently — downward, the way snow is supposed to."]]},
	{"id": "i12", "name": "Breakfast, Awake", "req": 288, "bg": "lobby", "cast": ["lumeira", "glytta", "kara", "gemora", "rumi"],
		"lines": [["nar", "The first breakfast after the long sleep. The table was too small, the bread was slightly burnt, and nobody minded."],
			["glytta", "I'm not allowed to dance for a week. Furu's orders. So I'm going to eat EVERYTHING instead."],
			["kara", "Black tea. Hot this time. ...Commander, you remembered. Sit here. This seat is for whoever walks with me."],
			["gemora", "New word acquired: 'seconds'. It means a second breakfast. This planet is excellent."],
			["rumi", "Bill for one dream rescue: four heroes, one lantern. ...I'll take it in mochi. I'm feeling generous."],
			["lumeira", "Commander... I didn't dream anything last night. Nothing at all. It was the best sleep I've ever had."],
			["?", "lumeira", ["Then tonight, dream something just for you.", "I'm glad you woke up.", "Save me a seat at breakfast tomorrow."],
				["...Just for me? ...Maybe a small one. A nap in the sun. ...With you nearby.", "...Me too. Being awake is noisy and bright and a little sad. I like it.", "...Every tomorrow. I'll even wake up on time. ...Probably."], [35, 40, 30]],
			["nar", "The old lantern hangs in the hall now, unlit. Lumeira dusts it every morning, and says good morning to it, just in case."]]},
	{"id": "i13", "name": "The Unmasked Ball", "req": 312, "bg": "lobby", "cast": ["scylla", "ninger", "mei", "angela", "gala"],
		"lines": [["nar", "One week later, the cathedral hosted a ball with one rule, painted over the door in Gala's handwriting: FACES ONLY."],
			["ninger", "Entry is free. ...Drinks are not. A girl has to recover her losses somehow."],
			["mei", "I lost at musical chairs. Twice. It was GREAT. Somebody write that down."],
			["angela", "I have apologised to forty-one guests. Thirty-nine accepted. Two requested a dance instead. I am... negotiating."],
			["gala", "Gown number seven, as promised. Scylla, darling, turn around. Oh. Oh, that is unfair. You wear it better than I do."],
			["scylla", "...No one has rung a bell. ...A child asked to hold my scythe. I said no. Then she asked to hold my hand... and I said yes before I could think."],
			["?", "scylla", ["May I have this dance?", "You look happy, Scylla.", "One, two, three. Follow my count."],
				["...You may. Mind your feet. ...All of mine will mind yours.", "...Is that what this is? It feels like the first warm current after winter.", "...One, two, three. ...I did not loom. Did you see? I did not loom at all."], [40, 35, 30]],
			["nar", "The music stopped at dawn, the way music should, and everyone went home wearing their own face."]]},
]
const CHAPTER_REWARD := {"gems": 300, "summon_ticket": 3, "gear_chest": 1}

const ITEMS := {
	"summon_ticket": {"name": "Summon Ticket", "icon": "icon_ticket", "desc": "Use for one summon on any banner.", "kind": "currency"},
	"exp_potion": {"name": "Hero EXP Potion", "icon": "item_exp_potion", "desc": "Grants 1,000 Hero EXP.", "kind": "use", "give": {"hero_exp": 1000}},
	"energy_potion": {"name": "Energy Flask", "icon": "item_energy_potion", "desc": "Restores 60 Energy.", "kind": "use", "give": {"energy": 60}},
	"gold_bag": {"name": "Gold Pouch", "icon": "item_gold_bag", "desc": "Contains 20,000 Gold.", "kind": "use", "give": {"gold": 20000}},
	"bouquet": {"name": "Flower Bouquet", "icon": "item_bouquet", "desc": "Gift: +40 Bond EXP.", "kind": "gift", "bond": 40},
	"sweet_cake": {"name": "Sweet Cake", "icon": "item_sweet_cake", "desc": "Gift: +60 Bond EXP.", "kind": "gift", "bond": 60},
	"perfume": {"name": "Moonlight Perfume", "icon": "item_perfume", "desc": "Gift: +80 Bond EXP.", "kind": "gift", "bond": 80},
	"celestial_gem": {"name": "Celestial Gem", "icon": "item_celestial_gem", "desc": "Precious gift: +120 Bond EXP.", "kind": "gift", "bond": 120},
	"oath_ring": {"name": "Oath Ring", "icon": "item_oath_ring", "desc": "Swear an Oath with a Bond Lv.10 hero (+10% all stats).", "kind": "oath"},
	"star_stone": {"name": "Evo Crystal", "icon": "item_star_stone", "desc": "Raises stars and Evolution of any hero, together with duplicate hero cards. Get it by dismantling duplicates (MENU > DISMANTLE), in shops and from rewards.", "kind": "crystal"},
	"skill_book": {"name": "Skill Book", "icon": "icon_skills", "desc": "Used to raise a hero's skill level (+12% skill power per level).", "kind": "material"},
	"rune_pouch": {"name": "Rune Pouch", "icon": "item_rune_pouch", "desc": "Open for 2 random runes (Tier 1-2).", "kind": "runes", "count": 2, "max_tier": 2},
	"rune_chest": {"name": "Grand Rune Chest", "icon": "item_rune_chest", "desc": "Open for 3 random runes (Tier 1-3).", "kind": "runes", "count": 3, "max_tier": 3},
	"gear_chest": {"name": "Gear Chest", "icon": "item_gear_chest", "desc": "Open for random equipment (R 70% • SR 27% • SSR 3%).", "kind": "chest", "rates": {"SSR": 0.03, "SR": 0.27}},
	"gear_chest_ssr": {"name": "Royal Gear Chest", "icon": "item_royal_chest", "desc": "Open for SR or SSR equipment (SSR 30%).", "kind": "chest", "rates": {"SSR": 0.3, "SR": 0.7}},
	"forge_ember": {"name": "Forge Ember", "icon": "item_forge_ember", "desc": "Salvaged from equipment and won in the Armory Ruins. Fuels Reforging at the Forge.", "kind": "currency"},
	"skin_ticket": {"name": "Special Skin Ticket", "icon": "item_skin_ticket", "desc": "Unlocks any Special Skin in the Wardrobe.", "kind": "currency"},
	"hunt_core": {"name": "Hunt Core", "icon": "item_hunt_core", "desc": "Trophy from Boss Hunts. Trade it at the Hunter's Exchange.", "kind": "currency"},
	"season_token": {"name": "Lantern Charm", "icon": "item_season_token", "desc": "Seasonal Festival currency. Earned from battles while a festival is running. Spend it in the Festival Exchange.", "kind": "currency"},
	"festival_token": {"name": "Event Token", "icon": "icon_live_ops", "desc": "Event currency. Spend it in the Event Exchange.", "kind": "currency"},
	"ing_flour": {"name": "Moonwheat Flour", "icon": "item_ing_flour", "desc": "Kitchen ingredient. Found after story battles and in the Market Basket.", "kind": "ingredient"},
	"ing_berry": {"name": "Starberry", "icon": "item_ing_berry", "desc": "Kitchen ingredient. Heroes in the Garden sometimes pick some for you.", "kind": "ingredient"},
	"ing_herb": {"name": "Dewleaf Herb", "icon": "item_ing_herb", "desc": "Kitchen ingredient. Gathered in the Garden and on Herb Gathering expeditions.", "kind": "ingredient"},
	"ing_meat": {"name": "Wild Game", "icon": "item_ing_meat", "desc": "Kitchen ingredient. Dropped by monsters in story and Hard stages.", "kind": "ingredient"},
	"dish_pancake": {"name": "Starberry Pancakes", "icon": "item_dish_pancake", "desc": "Home-made gift: +70 Bond EXP.", "kind": "gift", "bond": 70},
	"dish_tart": {"name": "Starberry Tart", "icon": "item_dish_tart", "desc": "Home-made gift: +110 Bond EXP.", "kind": "gift", "bond": 110},
	"dish_stew": {"name": "Hunter's Stew", "icon": "item_dish_stew", "desc": "Meal: team ATK +8% for the next 3 battles.", "kind": "meal"},
	"dish_salad": {"name": "Dewleaf Salad", "icon": "item_dish_salad", "desc": "Meal: team HP +12% for the next 3 battles.", "kind": "meal"},
	"dish_pie": {"name": "Royal Meat Pie", "icon": "item_dish_pie", "desc": "Meal: team HP, ATK and DEF +7% for the next 5 battles.", "kind": "meal"},
}

const SHOP := [
	{"id": "daily_free", "name": "Daily Free Gift", "price": 0, "cur": "gems", "give": {"gems": 60, "gold": 5000}, "limit": 1},
	{"id": "ticket1", "name": "Summon Ticket", "price": 150, "cur": "gems", "give": {"summon_ticket": 1}, "limit": 10},
	{"id": "energy", "name": "Energy Flask x2", "price": 80, "cur": "gems", "give": {"energy_potion": 2}, "limit": 5},
	{"id": "gold", "name": "Gold Pouch x3", "price": 100, "cur": "gems", "give": {"gold_bag": 3}, "limit": 5},
	{"id": "exp", "name": "Hero EXP Potion x5", "price": 15000, "cur": "gold", "give": {"exp_potion": 5}, "limit": 10},
	{"id": "cake", "name": "Sweet Cake x3", "price": 12000, "cur": "gold", "give": {"sweet_cake": 3}, "limit": 5},
	{"id": "perfume", "name": "Moonlight Perfume x2", "price": 90, "cur": "gems", "give": {"perfume": 2}, "limit": 5},
	{"id": "bouquet", "name": "Flower Bouquet x3", "price": 8000, "cur": "gold", "give": {"bouquet": 3}, "limit": 10},
	{"id": "gem_gift", "name": "Celestial Gem", "price": 120, "cur": "gems", "give": {"celestial_gem": 1}, "limit": 5},
	{"id": "shard", "name": "Evo Crystal x5", "price": 300, "cur": "arena_coin", "give": {"star_stone": 5}, "limit": 5},
	{"id": "ring", "name": "Oath Ring", "price": 1200, "cur": "arena_coin", "give": {"oath_ring": 1}, "limit": 1},
	{"id": "ticket_ac", "name": "Summon Ticket x2", "price": 200, "cur": "arena_coin", "give": {"summon_ticket": 2}, "limit": 3},
	{"id": "rune_ac", "name": "Rune Pouch x2", "price": 150, "cur": "arena_coin", "give": {"rune_pouch": 2}, "limit": 5},
	{"id": "rune_g", "name": "Rune Pouch", "price": 18000, "cur": "gold", "give": {"rune_pouch": 1}, "limit": 3},
	{"id": "rune_gem", "name": "Grand Rune Chest", "price": 200, "cur": "gems", "give": {"rune_chest": 1}, "limit": 3},
	{"id": "book_ac", "name": "Skill Book x2", "price": 180, "cur": "arena_coin", "give": {"skill_book": 2}, "limit": 3},
	{"id": "book_g", "name": "Skill Book", "price": 25000, "cur": "gold", "give": {"skill_book": 1}, "limit": 2},
	{"id": "gear_chest", "name": "Gear Chest", "price": 20000, "cur": "gold", "give": {"gear_chest": 1}, "limit": 3},
	{"id": "f_ticket", "name": "Summon Ticket", "price": 200, "cur": "friend_point", "give": {"summon_ticket": 1}, "limit": 2},
	{"id": "f_exp", "name": "Hero EXP Potion x3", "price": 120, "cur": "friend_point", "give": {"exp_potion": 3}, "limit": 5},
	{"id": "f_flower", "name": "Flower Bouquet x2", "price": 80, "cur": "friend_point", "give": {"bouquet": 2}, "limit": 5},
	{"id": "f_chest", "name": "Gear Chest", "price": 250, "cur": "friend_point", "give": {"gear_chest": 1}, "limit": 2},
	{"id": "g_ticket", "name": "Summon Ticket", "price": 120, "cur": "guild_coin", "give": {"summon_ticket": 1}, "limit": 3},
	{"id": "g_chest", "name": "Royal Gear Chest", "price": 400, "cur": "guild_coin", "give": {"gear_chest_ssr": 1}, "limit": 1},
	{"id": "g_shard", "name": "Evo Crystal x3", "price": 150, "cur": "guild_coin", "give": {"star_stone": 3}, "limit": 3},
	{"id": "g_gem", "name": "Celestial Gem x2", "price": 100, "cur": "guild_coin", "give": {"celestial_gem": 2}, "limit": 3},
]

const DAILY_QUESTS := [
	{"id": "login", "name": "Log in today", "target": 1, "give": {"gems": 30}},
	{"id": "stage", "name": "Clear 3 story stages", "target": 3, "give": {"gems": 50, "gold": 5000}},
	{"id": "summon", "name": "Summon 2 times", "target": 2, "give": {"gems": 40}},
	{"id": "levelup", "name": "Level up any hero", "target": 1, "give": {"exp_potion": 2}},
	{"id": "afk", "name": "Claim AFK rewards", "target": 1, "give": {"gold": 8000}},
	{"id": "arena", "name": "Fight in the Arena", "target": 1, "give": {"arena_coin": 50, "gems": 20}},
	{"id": "bond", "name": "Interact with a hero 3 times", "target": 3, "give": {"bouquet": 1}},
	{"id": "chat", "name": "Reply to a hero's message", "target": 1, "give": {"gems": 20, "gold": 3000}},
	{"id": "cook", "name": "Cook a dish in the Kitchen", "target": 1, "give": {"gems": 20, "ing_berry": 2}},
	{"id": "guild", "name": "Check in or donate to your guild", "target": 1, "give": {"guild_coin": 30, "gold": 3000}},
	{"id": "dungeon", "name": "Clear a Daily Dungeon", "target": 2, "give": {"gems": 30, "gear_chest": 1}},
]

const WEEKLY_QUESTS := [
	{"id": "w_stage", "src": "stage", "name": "Clear 40 stages", "target": 40, "give": {"gems": 300, "summon_ticket": 2}},
	{"id": "w_summon", "src": "summon", "name": "Summon 20 times", "target": 20, "give": {"gems": 200, "star_stone": 5}},
	{"id": "w_dungeon", "src": "dungeon", "name": "Clear 12 Daily Dungeons", "target": 12, "give": {"skill_book": 3, "rune_pouch": 2}},
	{"id": "w_arena", "src": "arena", "name": "Fight 10 Arena battles", "target": 10, "give": {"arena_coin": 300, "gems": 150}},
	{"id": "w_bond", "src": "bond", "name": "Interact with heroes 25 times", "target": 25, "give": {"celestial_gem": 2, "perfume": 2}},
	{"id": "w_daily", "src": "quest", "name": "Complete 25 daily missions", "target": 25, "give": {"gems": 500, "summon_ticket": 3, "gear_chest_ssr": 1}},
	{"id": "w_rank", "src": "rank", "name": "Star Up or Evolve 3 times", "target": 3, "give": {"star_stone": 30, "gold": 60000}},
	{"id": "w_dismantle", "src": "dismantle", "name": "Dismantle 10 duplicate cards", "target": 10, "give": {"star_stone": 20, "gems": 100}},
]

## Codex: one-time rewards per hero milestone.
const CODEX_STEPS := [
	{"id": "own", "name": "Recruited", "give": {"gems": 50}},
	{"id": "star5", "name": "Reached 5★", "give": {"gems": 150, "star_stone": 3}},
	{"id": "bond10", "name": "Bond Lv.10", "give": {"celestial_gem": 2, "gems": 100}},
	{"id": "awaken5", "name": "Azure Evolution 6★", "give": {"summon_ticket": 3}},
]

## Where a mission's GO button leads (by quest id / weekly "src" / achievement "stat").
const QUEST_ROUTE := {
	"stage": "story", "summon": "gacha", "levelup": "heroes", "rank": "heroes", "dismantle": "dismantle", "dismantled": "dismantle", "afk": "lobby", "arena": "arena", "bond": "garden",
	"chat": "messenger", "cook": "kitchen", "dishes": "kitchen", "guild": "guild", "dungeon": "dungeon", "quest": "quests",
	"stages_cleared": "story", "hard_cleared": "story", "heroes_owned": "gacha", "total_pulls": "gacha", "tower_floor": "tower",
	"max_star": "heroes", "oaths": "heroes", "max_skill": "heroes", "memories": "heroes", "pass_level": "pass",
	"chats": "messenger", "personal_chats": "messenger",
	"battles": "story", "kills_total": "bestiary", "best_streak": "story", "flawless": "story", "arena_wins": "arena", "hunt_clears": "hunt",
	"rift_best": "rift", "trials": "heroes", "commander_level": "story", "max_awaken": "heroes", "max_lb": "heroes", "gear_ssr": "forge",
	"gear_max": "forge", "bond_max": "garden", "dates": "date", "perfect_dates": "date", "photos": "photo", "tamed": "bestiary",
	"special_skins": "wardrobe", "guild_level": "guild", "days": "quests", "gold_spent": "shop",
}
## Where an item comes from (Bag → OBTAIN FROM). Shop entries are added automatically from SHOP.
## Each entry: [label, screen, params].
const ITEM_SOURCES := {
	"summon_ticket": [["Story chapter rewards", "story", {}], ["Tower floors", "tower", {}], ["Daily Login", "lobby", {}], ["Season Pass", "pass", {}]],
	"exp_potion": [["AFK Rewards", "lobby", {}], ["Dungeon", "dungeon", {}], ["Boss Hunt", "hunt", {}]],
	"energy_potion": [["Black Market", "shop", {"tab": "market"}], ["Mail rewards", "mail", {}]],
	"bouquet": [["Garden visits", "garden", {}]],
	"sweet_cake": [["Festival Exchange", "festival", {}], ["Achievements", "quests", {}]],
	"perfume": [["Weekly Missions", "quests", {}], ["Achievements", "quests", {}]],
	"rune_pouch": [["Weekly Missions", "quests", {}]],
	"celestial_gem": [["Garden visits (rare)", "garden", {}], ["Daily Login", "lobby", {}], ["World Boss milestones", "worldboss", {}]],
	"oath_ring": [["Starlight Rift milestones", "rift", {}], ["Season Pass", "pass", {}], ["Black Market", "shop", {"tab": "market"}]],
	"star_stone": [["Boss Hunt", "hunt", {}], ["Black Market", "shop", {"tab": "market"}]],
	"skill_book": [["Dungeon", "dungeon", {}], ["Daily Login", "lobby", {}], ["Season Pass", "pass", {}]],
	"rune_chest": [["World Boss milestones", "worldboss", {}], ["Starlight Rift milestones", "rift", {}]],
	"gear_chest": [["Dungeon", "dungeon", {}], ["Story chapter rewards", "story", {}], ["World Boss milestones", "worldboss", {}]],
	"gear_chest_ssr": [["Guild Shop", "guild", {}], ["Season Pass", "pass", {}], ["Daily Login", "lobby", {}]],
	"forge_ember": [["Salvage gear in the Forge", "forge", {}], ["Dungeon", "dungeon", {}]],
	"skin_ticket": [["Commander Road", "quests", {"tab": "COMMANDER ROAD"}], ["Achievements", "quests", {"tab": "ACHIEVEMENTS"}], ["Mail rewards", "mail", {}]],
	"hunt_core": [["Boss Hunt", "hunt", {}]],
	"season_token": [["Festival battles", "festival", {}]],
	"festival_token": [["Event stages", "event", {}]],
	"ing_flour": [["Story, Hard & Event wins", "story", {}], ["Market Basket", "kitchen", {}]],
	"ing_berry": [["Garden visits", "garden", {}], ["Market Basket", "kitchen", {}]],
	"ing_herb": [["Herb Gathering expedition", "expedition", {}], ["Market Basket", "kitchen", {}]],
	"ing_meat": [["Story, Hard & Event wins", "story", {}], ["Market Basket", "kitchen", {}]],
	"dish_pancake": [["Cook in the Kitchen", "kitchen", {}]],
	"dish_tart": [["Cook in the Kitchen", "kitchen", {}]],
	"dish_stew": [["Cook in the Kitchen", "kitchen", {}]],
	"dish_salad": [["Cook in the Kitchen", "kitchen", {}]],
	"dish_pie": [["Cook in the Kitchen", "kitchen", {}]],
	"gems": [["Missions", "quests", {}], ["Story first clears", "story", {}], ["Arena", "arena", {}]],
	"gold": [["AFK Rewards", "lobby", {}], ["Dungeon", "dungeon", {}], ["Story stages", "story", {}]],
	"hero_exp": [["AFK Rewards", "lobby", {}], ["Story stages", "story", {}]],
	"arena_coin": [["Arena battles", "arena", {}]],
}
const _SHOP_TAB_NAME := {"gems": "Gem Shop", "gold": "Gold Shop", "arena_coin": "Arena Shop", "friend_point": "Friend Shop", "guild_coin": "Guild Shop"}

static func item_sources(id: String) -> Array:
	var out: Array = []
	var seen := {}
	for e in SHOP:
		if not e["give"].has(id):
			continue
		var cur: String = e["cur"]
		var nm: String = _SHOP_TAB_NAME.get(cur, "Shop")
		if seen.has(nm):
			continue
		seen[nm] = true
		if cur == "guild_coin":
			out.append([nm, "guild", {}])
		else:
			out.append([nm, "shop", {"tab": cur}])
	for e in ITEM_SOURCES.get(id, []):
		if not seen.has(e[0]):
			seen[e[0]] = true
			out.append(e)
	return out

## Redeem codes (Settings → REDEEM CODE). Case and spaces don't matter. Each code works once per save.
# =================================================================== kitchen
## Ingredients drop from battles, the Garden and a daily Market Basket. Cook them into gifts or meals.
const INGREDIENTS := ["ing_flour", "ing_berry", "ing_herb", "ing_meat"]
## Gift dishes join the normal gift list (they are never a hero's favourite).
const DISH_GIFTS := ["dish_pancake", "dish_tart"]
const RECIPES := [
	{"id": "dish_pancake", "need": {"ing_flour": 2, "ing_berry": 1}, "gold": 1000},
	{"id": "dish_stew", "need": {"ing_meat": 2, "ing_herb": 1}, "gold": 1500},
	{"id": "dish_salad", "need": {"ing_herb": 2, "ing_berry": 1}, "gold": 1500},
	{"id": "dish_tart", "need": {"ing_flour": 1, "ing_berry": 3}, "gold": 2500, "lv": 2},
	{"id": "dish_pie", "need": {"ing_flour": 2, "ing_meat": 2, "ing_herb": 1}, "gold": 4000, "lv": 3},
]
## Meal buffs: stat bonus for the whole team and how many battles it lasts.
const MEALS := {
	"dish_stew": {"bonus": {"atk": 0.08}, "battles": 3},
	"dish_salad": {"bonus": {"hp": 0.12}, "battles": 3},
	"dish_pie": {"bonus": {"hp": 0.07, "atk": 0.07, "def": 0.07}, "battles": 5},
}
## Kitchen level from total dishes cooked. Higher levels unlock recipes and a bigger basket.
const KITCHEN_LV := [0, 10, 30, 60]
const BASKET_SIZE := 8   # 2 of each ingredient, +1 random per Kitchen level above 1
## Chance for a won story/Hard/Event battle to drop one ingredient.
const INGREDIENT_DROP := 0.6

static func recipe(id: String) -> Dictionary:
	for r in RECIPES:
		if r["id"] == id:
			return r
	return {}

const REDEEM_CODES := {
	"EUPHORIA2026": {"gems": 500, "summon_ticket": 2},
	"WELCOMECOMMANDER": {"gems": 300, "gold": 50000, "exp_potion": 5},
	"HEROESTEXTME": {"gems": 200, "bouquet": 3, "sweet_cake": 2},
}
const ACHIEVEMENTS := [
	{"id": "ch1", "name": "Clear Chapter 1", "stat": "stages_cleared", "target": 6, "give": {"gems": 300, "summon_ticket": 2}},
	{"id": "ch3", "name": "Clear Chapter 3", "stat": "stages_cleared", "target": 18, "give": {"gems": 600, "summon_ticket": 5}},
	{"id": "ch6", "name": "Clear Arc 1 (Chapter 6)", "stat": "stages_cleared", "target": 36, "give": {"gems": 1500, "oath_ring": 1}},
	{"id": "ch10", "name": "Clear Arc 2 (Chapter 10)", "stat": "stages_cleared", "target": 60, "give": {"gems": 3000, "summon_ticket": 10, "oath_ring": 1}},
	{"id": "ch12", "name": "Shatter Two Mirrors (Chapter 12)", "stat": "stages_cleared", "target": 72, "give": {"gems": 2000, "summon_ticket": 5, "celestial_gem": 2}},
	{"id": "ch14", "name": "Clear Arc 3: The Hour of Dawn", "stat": "stages_cleared", "target": 84, "give": {"gems": 5000, "summon_ticket": 15, "oath_ring": 1}},
	{"id": "ch16", "name": "Hear the Hollow Star (Chapter 16)", "stat": "stages_cleared", "target": 96, "give": {"gems": 2500, "summon_ticket": 6, "celestial_gem": 2}},
	{"id": "ch18", "name": "Clear Arc 4: The Last Light", "stat": "stages_cleared", "target": 108, "give": {"gems": 8000, "summon_ticket": 20, "oath_ring": 2}},
	{"id": "ch22", "name": "Clear Arc 5: The Starbound Expedition", "stat": "stages_cleared", "target": 132, "give": {"gems": 10000, "summon_ticket": 25, "celestial_gem": 5}},
	{"id": "ch26", "name": "Clear Arc 6: Echoes of the First Oath", "stat": "stages_cleared", "target": 156, "give": {"gems": 12000, "summon_ticket": 30, "oath_ring": 3}},
	{"id": "ch30", "name": "Clear Arc 7: Ashes of Abaddon", "stat": "stages_cleared", "target": 180, "give": {"gems": 14000, "summon_ticket": 30, "celestial_gem": 6}},
	{"id": "ch34", "name": "Clear Arc 8: The Gilded Gate", "stat": "stages_cleared", "target": 204, "give": {"gems": 15000, "summon_ticket": 30, "celestial_gem": 6}},
	{"id": "ch38", "name": "Clear Arc 9: The Wild Hunt", "stat": "stages_cleared", "target": 228, "give": {"gems": 16000, "summon_ticket": 30, "celestial_gem": 7}},
	{"id": "ch40", "name": "Clear Arc 10: The Abyss Choir", "stat": "stages_cleared", "target": 240, "give": {"gems": 10000, "summon_ticket": 20, "oath_ring": 1}},
	{"id": "ch44", "name": "Clear Arc 11: The Frostbound Crown", "stat": "stages_cleared", "target": 264, "give": {"gems": 16000, "summon_ticket": 30, "celestial_gem": 7}},
	{"id": "ch48", "name": "Clear Arc 12: The Dreaming Lantern", "stat": "stages_cleared", "target": 288, "give": {"gems": 16000, "summon_ticket": 30, "oath_ring": 1}},
	{"id": "ch52", "name": "Clear Arc 13: The Jade Masquerade", "stat": "stages_cleared", "target": 312, "give": {"gems": 16000, "summon_ticket": 30, "celestial_gem": 7}},
	{"id": "hard30", "name": "Clear 30 Hard stages", "stat": "hard_cleared", "target": 30, "give": {"gems": 1500, "star_stone": 20}},
	{"id": "own8", "name": "Recruit 8 heroes", "stat": "heroes_owned", "target": 8, "give": {"gems": 300}},
	{"id": "own27", "name": "Recruit 27 heroes", "stat": "heroes_owned", "target": 27, "give": {"gems": 3000}},
	{"id": "own37", "name": "Recruit 37 heroes", "stat": "heroes_owned", "target": 37, "give": {"gems": 5000, "skin_ticket": 1}},
	{"id": "own67", "name": "Recruit all 67 heroes", "stat": "heroes_owned", "target": 67, "give": {"gems": 10000, "skin_ticket": 2, "oath_ring": 1}},
	{"id": "pull50", "name": "Summon 50 times", "stat": "total_pulls", "target": 50, "give": {"summon_ticket": 5}},
	{"id": "tower10", "name": "Reach Tower floor 10", "stat": "tower_floor", "target": 10, "give": {"gems": 400}},
	{"id": "star6", "name": "Raise a hero to 6★", "stat": "max_star", "target": 6, "give": {"gems": 500, "celestial_gem": 2}},
	{"id": "oath", "name": "Swear an Oath", "stat": "oaths", "target": 1, "give": {"gems": 500}},
	{"id": "tower25", "name": "Reach Tower floor 25", "stat": "tower_floor", "target": 25, "give": {"gems": 800, "gear_chest_ssr": 1}},
	{"id": "pull150", "name": "Summon 150 times", "stat": "total_pulls", "target": 150, "give": {"summon_ticket": 10}},
	{"id": "skill5", "name": "Master a skill (Lv.5)", "stat": "max_skill", "target": 5, "give": {"gems": 400, "skill_book": 3}},
	{"id": "memories", "name": "Read 10 Memories", "stat": "memories", "target": 10, "give": {"gems": 500, "celestial_gem": 3}},
	{"id": "pass30", "name": "Reach Season Pass Lv.30", "stat": "pass_level", "target": 30, "give": {"gems": 1000}},
	{"id": "cook20", "name": "Cook 20 dishes", "stat": "dishes", "target": 20, "give": {"gems": 200, "sweet_cake": 3}},
	{"id": "cook60", "name": "Cook 60 dishes (Master Chef)", "stat": "dishes", "target": 60, "give": {"gems": 500, "celestial_gem": 2}},
	{"id": "chats10", "name": "Reply to 10 messages", "stat": "chats", "target": 10, "give": {"gems": 300, "bouquet": 3}},
	{"id": "chats50", "name": "Reply to 50 messages", "stat": "chats", "target": 50, "give": {"gems": 800, "sweet_cake": 3}},
	{"id": "personal", "name": "Read 10 personal chats", "stat": "personal_chats", "target": 10, "give": {"gems": 500, "celestial_gem": 2}},
	# ---- batch 148: battle records, modes and collection
	{"id": "bat100", "name": "Fight 100 battles", "stat": "battles", "target": 100, "give": {"gems": 300}},
	{"id": "bat500", "name": "Fight 500 battles", "stat": "battles", "target": 500, "give": {"gems": 800, "summon_ticket": 5}},
	{"id": "bat2000", "name": "Fight 2,000 battles (Veteran)", "stat": "battles", "target": 2000, "give": {"gems": 2000, "celestial_gem": 3}},
	{"id": "kill500", "name": "Defeat 500 enemies", "stat": "kills_total", "target": 500, "give": {"gems": 400}},
	{"id": "kill3000", "name": "Defeat 3,000 enemies", "stat": "kills_total", "target": 3000, "give": {"gems": 1000, "rune_chest": 2}},
	{"id": "streak20", "name": "Win 20 battles in a row", "stat": "best_streak", "target": 20, "give": {"gems": 300}},
	{"id": "streak50", "name": "Win 50 battles in a row", "stat": "best_streak", "target": 50, "give": {"gems": 800, "summon_ticket": 3}},
	{"id": "flawless100", "name": "Win 100 battles with 3★", "stat": "flawless", "target": 100, "give": {"gems": 500, "star_stone": 10}},
	{"id": "arena20", "name": "Win 20 Arena matches", "stat": "arena_wins", "target": 20, "give": {"gems": 400}},
	{"id": "arena100", "name": "Win 100 Arena matches", "stat": "arena_wins", "target": 100, "give": {"gems": 1200, "summon_ticket": 5}},
	{"id": "tower50", "name": "Reach Tower floor 50", "stat": "tower_floor", "target": 50, "give": {"gems": 1200, "gear_chest_ssr": 1}},
	{"id": "tower100", "name": "Conquer Tower floor 100", "stat": "tower_floor", "target": 100, "give": {"gems": 3000, "oath_ring": 1}},
	{"id": "hunt4", "name": "Clear 4 Boss Hunt difficulties", "stat": "hunt_clears", "target": 4, "give": {"gems": 500, "hunt_core": 20}},
	{"id": "hunt12", "name": "Clear 12 Boss Hunt difficulties", "stat": "hunt_clears", "target": 12, "give": {"gems": 1500, "gear_chest_ssr": 1}},
	{"id": "rift10", "name": "Reach Starlight Rift floor 10", "stat": "rift_best", "target": 10, "give": {"gems": 500}},
	{"id": "rift25", "name": "Reach Starlight Rift floor 25", "stat": "rift_best", "target": 25, "give": {"gems": 1500, "rune_chest": 2}},
	{"id": "trial5", "name": "Clear 5 Hero Trials", "stat": "trials", "target": 5, "give": {"gems": 400}},
	{"id": "trial20", "name": "Clear 20 Hero Trials", "stat": "trials", "target": 20, "give": {"gems": 1200, "skill_book": 5}},
	{"id": "cmd30", "name": "Reach Commander Lv.30", "stat": "commander_level", "target": 30, "give": {"gems": 500}},
	{"id": "cmd60", "name": "Reach Commander Lv.60", "stat": "commander_level", "target": 60, "give": {"gems": 1000, "summon_ticket": 5}},
	{"id": "cmd100", "name": "Reach Commander Lv.100", "stat": "commander_level", "target": 100, "give": {"gems": 3000, "celestial_gem": 5}},
	{"id": "awaken5", "name": "Evolve a hero to Azure 5★", "stat": "max_awaken", "target": 5, "give": {"gems": 1000, "star_stone": 20}},
	{"id": "evo_azure", "name": "First Evolution: Azure", "stat": "max_awaken", "target": 1, "give": {"gems": 300, "star_stone": 20}},
	{"id": "evo_crimson", "name": "Reach Crimson Evolution", "stat": "max_awaken", "target": 7, "give": {"gems": 600, "star_stone": 40}},
	{"id": "evo_violet", "name": "Reach Violet Evolution", "stat": "max_awaken", "target": 13, "give": {"gems": 1000, "star_stone": 80}},
	{"id": "evo_abyss", "name": "Reach Abyss Evolution", "stat": "max_awaken", "target": 19, "give": {"gems": 2000, "summon_ticket": 5}},
	{"id": "dism50", "name": "Dismantle 50 duplicate cards", "stat": "dismantled", "target": 50, "give": {"star_stone": 40, "gold": 50000}},
	{"id": "dism300", "name": "Dismantle 300 duplicate cards", "stat": "dismantled", "target": 300, "give": {"gems": 500, "star_stone": 100}},
	{"id": "lb4", "name": "Limit Break a hero to the max", "stat": "max_lb", "target": 4, "give": {"gems": 1500}},
	{"id": "gearssr5", "name": "Own 5 SSR equipment", "stat": "gear_ssr", "target": 5, "give": {"gems": 500, "forge_ember": 20}},
	{"id": "gearmax3", "name": "Enhance 3 equipment to +10", "stat": "gear_max", "target": 3, "give": {"gems": 500}},
	{"id": "bond3", "name": "Reach Bond Lv.10 with 3 heroes", "stat": "bond_max", "target": 3, "give": {"gems": 600, "celestial_gem": 2}},
	{"id": "oath5", "name": "Swear 5 Oaths", "stat": "oaths", "target": 5, "give": {"gems": 1500, "oath_ring": 1}},
	{"id": "date10", "name": "Go on 10 dates", "stat": "dates", "target": 10, "give": {"gems": 300, "bouquet": 3}},
	{"id": "perfect10", "name": "Earn 10 PERFECT date records", "stat": "perfect_dates", "target": 10, "give": {"gems": 800, "perfume": 3}},
	{"id": "photo10", "name": "Take 10 photos", "stat": "photos", "target": 10, "give": {"gems": 200}},
	{"id": "tame3", "name": "Tame 3 foes", "stat": "tamed", "target": 3, "give": {"gems": 400}},
	{"id": "tame10", "name": "Tame 10 foes", "stat": "tamed", "target": 10, "give": {"gems": 1200, "celestial_gem": 3}},
	{"id": "skins3", "name": "Own 3 Special Skins", "stat": "special_skins", "target": 3, "give": {"gems": 800}},
	{"id": "guild5", "name": "Raise your Guild to Lv.5", "stat": "guild_level", "target": 5, "give": {"gems": 600}},
	{"id": "days7", "name": "Log in on 7 days", "stat": "days", "target": 7, "give": {"gems": 300}},
	{"id": "days30", "name": "Log in on 30 days", "stat": "days", "target": 30, "give": {"gems": 1500, "summon_ticket": 10}},
	{"id": "spend5m", "name": "Spend 5,000,000 Gold", "stat": "gold_spent", "target": 5000000, "give": {"gems": 800}},
]
## Achievement Rank: every claimed achievement is worth ACH_POINTS; each rank pays once.
const ACH_POINTS := 10
const ACH_RANKS := [
	{"name": "Bronze", "pts": 50, "color": "#d8945a", "give": {"gems": 300, "gold": 30000}},
	{"name": "Silver", "pts": 120, "color": "#d0d4e4", "give": {"gems": 500, "summon_ticket": 3}},
	{"name": "Gold", "pts": 220, "color": "#ffd27a", "give": {"gems": 800, "celestial_gem": 3, "skill_book": 3}},
	{"name": "Platinum", "pts": 340, "color": "#b8f0d8", "give": {"gems": 1200, "summon_ticket": 5, "gear_chest_ssr": 1}},
	{"name": "Diamond", "pts": 480, "color": "#7fe3ff", "give": {"gems": 1800, "oath_ring": 1, "star_stone": 20}},
	{"name": "Legend", "pts": 640, "color": "#ff8af0", "give": {"gems": 3000, "summon_ticket": 10, "skin_ticket": 1}},
]
## Achievement categories (filter chips in Missions) by stat.
const ACH_CATS := ["STORY", "BATTLE", "HEROES", "BOND", "COLLECTION"]
const ACH_CAT_OF := {
	"stages_cleared": "STORY", "hard_cleared": "STORY", "commander_level": "STORY", "days": "STORY",
	"battles": "BATTLE", "kills_total": "BATTLE", "best_streak": "BATTLE", "flawless": "BATTLE", "arena_wins": "BATTLE", "tower_floor": "BATTLE",
	"hunt_clears": "BATTLE", "rift_best": "BATTLE", "trials": "BATTLE",
	"max_star": "HEROES", "max_skill": "HEROES", "max_awaken": "HEROES", "dismantled": "HEROES", "max_lb": "HEROES", "gear_ssr": "HEROES", "gear_max": "HEROES",
	"oaths": "BOND", "memories": "BOND", "chats": "BOND", "personal_chats": "BOND", "bond_max": "BOND", "dates": "BOND", "perfect_dates": "BOND", "dishes": "BOND",
}
static func ach_cat(a: Dictionary) -> String:
	return str(ACH_CAT_OF.get(a["stat"], "COLLECTION"))

## Mailbox of a new Commander (launch set). Ids of the old update letters are kept where the gift is the same,
## so saves that already claimed them do not get it twice; "starter_supplies" replaces five old update letters
## (MAIL_MERGED, see Game._sanitize).
const MAIL := [
	{"id": "welcome", "title": "Welcome to Euphoria Online!", "body": "Commander, the Eclipse is spreading and the Oath Knights need you. Please accept these gifts to begin your journey: summon your first heroes at the Aether Gate, then clear Stage 1-1 in the Story.", "give": {"gems": 900, "summon_ticket": 5, "gold": 50000}},
	{"id": "nov2026", "title": "Opening Summon Gift", "body": "A little extra for your first summons. Your very first 10x summon on a Gem banner is guaranteed to bring a UR hero or better!", "give": {"summon_ticket": 2, "gems": 300}},
	{"id": "starter_supplies", "title": "Commander's Starter Supplies", "body": "Gold to level up your heroes, EXP Potions to train them faster (hero UPGRADE tab or the Bag), and Energy Flasks to drink in the Story when your Energy runs low.", "give": {"gold": 140000, "exp_potion": 30, "energy_potion": 9}},
	{"id": "skins_nov5", "title": "A Skin Ticket for You", "body": "Exclusive outfits are waiting in the WARDROBE. Here is a Skin Ticket on us: pick your favourite and dress up a hero you love.", "give": {"skin_ticket": 1, "gems": 200}},
	{"id": "bond_event", "title": "Gifts for Your Heroes", "body": "Heroes open up to Commanders they trust. Give them flowers in the BOND tab to raise their bond and unlock their stories.", "give": {"bouquet": 10, "celestial_gem": 3}},
	{"id": "xmas_hyeonxa", "title": "Event Tokens", "body": "Clear event stages, collect tokens and trade them for limited rewards, like Hyeonxa's limited skin SCARLET MISTLETOE. Here are some tokens to get you started.", "give": {"festival_token": 200}},
]

## Old update letters merged into "starter_supplies".
const MAIL_MERGED := ["arc13_jade", "arc12_dream", "arc11_frost", "heroes_nov8", "patch_v2"]


const GACHA_PITY := 80
## Pity: GACHA_PITY pulls without a PITY_RARITY-or-better hero guarantee one. The first 10x guarantees
## FIRST10_RARITY or better. (Under the old 3-tier table both were "SSR", then the top tier.)
const PITY_RARITY := "LR"
const FIRST10_RARITY := "UR"
## Wishlist: on the Standard banner, half of the pulls of a wished hero's tier become one of the picks.
const WISH_MIN_RARITY := "SSR"
const GACHA_COST := 150
const DUPE_SHARDS := {"N": 5, "R": 10, "SR": 20, "SSR": 40, "UR": 50, "LR": 60, "MR": 80, "GR": 100, "OR": 120}
## Spark: every pull on a rate-up banner gives 1 Summon Point for that banner;
## SPARK_COST points can be exchanged for the featured hero (or her duplicate shards).
const SPARK_COST := 150
## Up to WISH_MAX wished heroes (SSR or higher).
const WISH_MAX := 3
const WISH_RATE := 0.5

## Commander titles (shown under the name). Conditions are checked in Game.title_unlocked().
const TITLES := [
	{"id": "rookie", "name": "Rookie Commander", "desc": "Begin your journey."},
	{"id": "summoner", "name": "Star Summoner", "desc": "Summon 100 times."},
	{"id": "collector", "name": "Hero Collector", "desc": "Own 15 heroes."},
	{"id": "beloved", "name": "Beloved Commander", "desc": "Reach max Bond with any hero."},
	{"id": "oathbound", "name": "Oathbound", "desc": "Take an Oath with any hero."},
	{"id": "eclipse", "name": "Eclipse Breaker", "desc": "Clear Arc 1 (Chapter 6)."},
	{"id": "second", "name": "Dawn of the Second Sun", "desc": "Clear Arc 2 (Chapter 10)."},
	{"id": "time", "name": "Keeper of the Hour", "desc": "Clear Arc 3 (Chapter 14)."},
	{"id": "light", "name": "The Last Light", "desc": "Clear Arc 4 (Chapter 18)."},
	{"id": "starbound", "name": "Starbound Commander", "desc": "Clear Arc 5 (Chapter 22)."},
	{"id": "second_oath", "name": "Keeper of the Second Oath", "desc": "Clear Arc 6 (Chapter 26)."},
	{"id": "limitless", "name": "Limitless", "desc": "Limit Break any hero to the maximum (Lv.100)."},
	{"id": "abaddon", "name": "Hero of Abaddon", "desc": "Clear Arc 7 (Chapter 30)."},
	{"id": "gilded", "name": "Gatebreaker", "desc": "Clear Arc 8 (Chapter 34)."},
	{"id": "wild_hunt", "name": "Master of the Hunt", "desc": "Clear Arc 9 (Chapter 38)."},
	{"id": "abyss_choir", "name": "Conductor of the Abyss", "desc": "Clear Arc 10 (Chapter 40)."},
	{"id": "frostbound", "name": "Crownbreaker of Frostvale", "desc": "Clear Arc 11 (Chapter 44)."},
	{"id": "dreamwalker", "name": "Dreamwalker", "desc": "Clear Arc 12 (Chapter 48)."},
	{"id": "unmasked", "name": "Breaker of Masks", "desc": "Clear Arc 13 (Chapter 52)."},
	{"id": "homebody", "name": "Homebody", "desc": "Unlock every Private Room."},
	{"id": "mirror_master", "name": "Mirror Master", "desc": "Clear 30 Hero Trial tiers."},
	{"id": "hunter", "name": "Apex Hunter", "desc": "Defeat any Boss Hunt target on ABYSS difficulty."},
	{"id": "tower", "name": "Tower Conqueror", "desc": "Reach Tower floor 30."},
	{"id": "arena", "name": "Arena Champion", "desc": "Reach 1,500 Arena RP."},
	{"id": "slayer", "name": "Colossus Slayer", "desc": "Deal 1,000,000 damage to a World Boss in one week."},
	{"id": "tactician", "name": "Grand Tactician", "desc": "Raise any Commander Tactic to Lv.5."},
	{"id": "sweetheart", "name": "Sweetheart", "desc": "Have a PERFECT date at 3 different spots with one hero."},
	{"id": "soulmate", "name": "Soulmate", "desc": "Have a PERFECT date at every date spot with one hero."},
]

const BANNERS := [
	{"id": "nov8_morana", "name": "Black Priestess Rate-Up", "featured": "morana", "desc": "Morana rate UP! 50% of Legend (LR) pulls are Morana.", "bg": "necro"},
	{"id": "nov8_tamo", "name": "Nine-Tail Queen Rate-Up", "featured": "tamo", "desc": "Tamo rate UP! 50% of Legend (LR) pulls are Tamo.", "bg": "dragonfire"},
	{"id": "standard", "name": "Standard Summon", "featured": "", "desc": "Every hero, every rarity. Pick up to 3 favourites with the Wishlist.", "bg": "asgard"},
	# Normal Summon: N to SSR heroes only, paid with Gold (no pity, no spark)
	{"id": "normal", "name": "Normal Summon", "featured": "", "desc": "N, R, SR and SSR heroes for Gold.", "bg": "forest",
		"tiers": ["N", "R", "SR", "SSR"], "cur": "gold", "cost": 6000},
]


# ---------------------------------------------------------------- equipment
const GEAR_SLOTS := ["weapon", "armor", "accessory"]
const GEAR_MAX_LV := 10
const GEAR := {
	"weapon": {"icon": "gear_weapon", "names": {"R": "Iron Blade", "SR": "Runic Saber", "SSR": "Eclipse Fang"}, "atk": {"R": 0.06, "SR": 0.10, "SSR": 0.16}},
	"armor": {"icon": "gear_armor", "names": {"R": "Leather Mail", "SR": "Mythril Plate", "SSR": "Aegis of Dawn"}, "hp": {"R": 0.06, "SR": 0.10, "SSR": 0.16}, "def": {"R": 0.04, "SR": 0.07, "SSR": 0.11}},
	"accessory": {"icon": "gear_relic", "names": {"R": "Copper Ring", "SR": "Moon Pendant", "SSR": "Star Sigil"}, "all": {"R": 0.03, "SR": 0.05, "SSR": 0.08}},
}

## ---- Gear sets: 2 pieces = stat bonus, 3 pieces = a battle effect (BattleSim reads unit.sets).
const GEAR_SETS := {
	"inferno": {"name": "Flame Pact", "color": "#ff7a3d", "two": {"atk": 0.08}, "two_text": "ATK +8%", "three_text": "Skills also inflict Burn"},
	"tidal": {"name": "Tidecaller", "color": "#5fc8ff", "two": {"hp": 0.10}, "two_text": "HP +10%", "three_text": "Recover 6% HP at the end of every round"},
	"aegis": {"name": "Bastion", "color": "#ffd479", "two": {"def": 0.10}, "two_text": "DEF +10%", "three_text": "Start each battle with a 15% HP Shield"},
	"swift": {"name": "Gale Fang", "color": "#8fffb0", "two": {"crit": 0.06}, "two_text": "Crit +6%", "three_text": "Critical hits deal +30% damage"},
	"vampire": {"name": "Crimson Thirst", "color": "#ff5c8a", "two": {"atk": 0.05, "hp": 0.05}, "two_text": "ATK +5%, HP +5%", "three_text": "Heal 12% of the damage you deal"},
}
const GEAR_SET_IDS := ["inferno", "tidal", "aegis", "swift", "vampire"]
## ---- Forge: embers from salvage pay for Reforging; 3 of a rarity fuse into the next one.
const GEAR_EMBERS := {"R": 2, "SR": 6, "SSR": 20}
const REFORGE_COST := {"R": 4, "SR": 12, "SSR": 30}
const GEAR_NEXT := {"R": "SR", "SR": "SSR"}
const FUSE_GOLD := {"R": 5000, "SR": 30000}
const ARMORY_GEAR := ["R", "R", "SR", "SR", "SR"]   # guaranteed drop per difficulty
## ---- Gear substats: extra random stats on every piece. A sub is {k: stat, q: roll 0..1, up: upgrades}.
const GEAR_SUB_KEYS := ["hp", "atk", "def", "crit"]
const GEAR_SUB_MAX := {"hp": 0.02, "atk": 0.016, "def": 0.02, "crit": 0.01}   # value of a perfect roll
const GEAR_SUB_COUNT := {"R": 1, "SR": 2, "SSR": 3}
const GEAR_SUB_UP_LV := [5, 10]     # enhance levels that upgrade one random substat
const GEAR_SUB_UP := 0.5            # +50% of the rolled value per upgrade
const TEMPER_COST := {"R": 3, "SR": 8, "SSR": 20}   # doubled for every substat kept

## The set the Armory Ruins guarantees today (rotates daily).
static func armory_set(day: int) -> String:
	return GEAR_SET_IDS[posmod(day, GEAR_SET_IDS.size())]

## A gear's set (older gear without one gets a fixed set from its uid).
static func gear_set(g: Dictionary) -> String:
	var st := str(g.get("set", ""))
	return st if GEAR_SETS.has(st) else GEAR_SET_IDS[posmod(int(g.get("uid", 0)), GEAR_SET_IDS.size())]

static func gear_stats(g: Dictionary) -> Dictionary:
	var slot: String = g["slot"]
	var r: String = g["rarity"]
	var m := 1.0 + 0.1 * float(g.get("lv", 0))
	var d: Dictionary = GEAR[slot]
	var out := {"hp": 0.0, "atk": 0.0, "def": 0.0}
	if d.has("atk"):
		out["atk"] += float(d["atk"][r]) * m
	if d.has("hp"):
		out["hp"] += float(d["hp"][r]) * m
	if d.has("def"):
		out["def"] += float(d["def"][r]) * m
	if d.has("all"):
		for k in out.keys():
			out[k] += float(d["all"][r]) * m
	return out

static func gear_name(g: Dictionary) -> String:
	var n: String = GEAR[g["slot"]]["names"][g["rarity"]]
	return n + ("  +%d" % int(g["lv"]) if int(g.get("lv", 0)) > 0 else "")

static func gear_desc(g: Dictionary) -> String:
	var st := gear_stats(g)
	var parts: Array = []
	for k in ["hp", "atk", "def"]:
		if st[k] > 0.0:
			parts.append("%s +%.1f%%" % [k.to_upper(), st[k] * 100.0])
	return "  ".join(parts)

static func gear_score(g: Dictionary) -> float:
	var st := gear_stats(g)
	var sb := gear_sub_totals(g)
	return st["hp"] + sb["hp"] + (st["atk"] + sb["atk"]) * 1.4 + st["def"] + sb["def"] + sb["crit"] * 2.0

static func gear_sub_value(sb: Dictionary) -> float:
	return float(GEAR_SUB_MAX[sb["k"]]) * (0.5 + 0.5 * float(sb["q"])) * (1.0 + GEAR_SUB_UP * int(sb.get("up", 0)))

static func gear_sub_text(sb: Dictionary) -> String:
	var k := str(sb["k"])
	return "%s +%.1f%%" % ["Crit" if k == "crit" else k.to_upper(), gear_sub_value(sb) * 100.0]

## All substats of a piece on one line ("" when it has none).
static func gear_subs_desc(g: Dictionary) -> String:
	var parts: Array = []
	for sb in g.get("subs", []):
		parts.append(gear_sub_text(sb) + ("▲" if int(sb.get("up", 0)) > 0 else ""))
	return "  ".join(parts)

static func gear_sub_totals(g: Dictionary) -> Dictionary:
	var out := {"hp": 0.0, "atk": 0.0, "def": 0.0, "crit": 0.0}
	for sb in g.get("subs", []):
		out[sb["k"]] += gear_sub_value(sb)
	return out

## A fresh substat on a stat not listed in `taken`.
static func roll_gear_sub(taken: Array) -> Dictionary:
	var pool: Array = GEAR_SUB_KEYS.filter(func(k): return not taken.has(k))
	return {"k": pool[randi() % pool.size()], "q": randf(), "up": 0}

static func temper_cost(g: Dictionary, kept: int) -> int:
	return int(TEMPER_COST[g["rarity"]]) << kept

static func gear_enhance_cost(g: Dictionary) -> int:
	return int((1000 + 900 * int(g.get("lv", 0))) * {"R": 1.0, "SR": 1.8, "SSR": 3.0}[g["rarity"]])

# ---------------------------------------------------------------- login calendar
const LOGIN_REWARDS := [
	{"gems": 150, "gold": 20000},
	{"summon_ticket": 3},
	{"gems": 300, "exp_potion": 5},
	{"summon_ticket": 3, "gear_chest": 1},
	{"gems": 450, "skill_book": 2},
	{"summon_ticket": 5, "celestial_gem": 2},
	{"summon_ticket": 10, "gear_chest_ssr": 1},
]

# ---------------------------------------------------------------- limited event
## Limited events rotate every EVENT_DAYS days. DB.EVENT always holds the active one
## (set by Game via set_event_period); edit/add entries freely.
const EVENT_DAYS := 14
const SHOP_LUMEIRA := [
		{"id": "ev_shard", "name": "Lumeira Shard x10", "price": 300, "cur": "festival_token", "give": {"shard:lumeira": 10}, "limit": 8},
		{"id": "ev_ticket", "name": "Summon Ticket", "price": 150, "cur": "festival_token", "give": {"summon_ticket": 1}, "limit": 10},
		{"id": "ev_chest", "name": "Royal Gear Chest", "price": 500, "cur": "festival_token", "give": {"gear_chest_ssr": 1}, "limit": 2},
		{"id": "ev_ring", "name": "Oath Ring", "price": 1500, "cur": "festival_token", "give": {"oath_ring": 1}, "limit": 1},
		{"id": "ev_gems", "name": "300 Gems", "price": 250, "cur": "festival_token", "give": {"gems": 300}, "limit": 5},
		{"id": "ev_stone", "name": "Evo Crystal x5", "price": 200, "cur": "festival_token", "give": {"star_stone": 5}, "limit": 5},
	]
const SHOP_ATALANTA := [
		{"id": "ev_shard", "name": "Atalanta Shard x10", "price": 300, "cur": "festival_token", "give": {"shard:atalanta": 10}, "limit": 8},
		{"id": "ev_ticket", "name": "Summon Ticket", "price": 150, "cur": "festival_token", "give": {"summon_ticket": 1}, "limit": 10},
		{"id": "ev_chest", "name": "Royal Gear Chest", "price": 500, "cur": "festival_token", "give": {"gear_chest_ssr": 1}, "limit": 2},
		{"id": "ev_ring", "name": "Oath Ring", "price": 1500, "cur": "festival_token", "give": {"oath_ring": 1}, "limit": 1},
		{"id": "ev_gems", "name": "300 Gems", "price": 250, "cur": "festival_token", "give": {"gems": 300}, "limit": 5},
		{"id": "ev_stone", "name": "Evo Crystal x5", "price": 200, "cur": "festival_token", "give": {"star_stone": 5}, "limit": 5},
	]
const SHOP_VEXIRA := [
		{"id": "ev_shard", "name": "Vexira Shard x10", "price": 300, "cur": "festival_token", "give": {"shard:vexira": 10}, "limit": 8},
		{"id": "ev_ticket", "name": "Summon Ticket", "price": 150, "cur": "festival_token", "give": {"summon_ticket": 1}, "limit": 10},
		{"id": "ev_chest", "name": "Royal Gear Chest", "price": 500, "cur": "festival_token", "give": {"gear_chest_ssr": 1}, "limit": 2},
		{"id": "ev_ring", "name": "Oath Ring", "price": 1500, "cur": "festival_token", "give": {"oath_ring": 1}, "limit": 1},
		{"id": "ev_gems", "name": "300 Gems", "price": 250, "cur": "festival_token", "give": {"gems": 300}, "limit": 5},
		{"id": "ev_stone", "name": "Evo Crystal x5", "price": 200, "cur": "festival_token", "give": {"star_stone": 5}, "limit": 5},
	]
const SHOP_GEMORA := [
		{"id": "ev_shard", "name": "Gemora Shard x10", "price": 300, "cur": "festival_token", "give": {"shard:gemora": 10}, "limit": 8},
		{"id": "ev_ticket", "name": "Summon Ticket", "price": 150, "cur": "festival_token", "give": {"summon_ticket": 1}, "limit": 10},
		{"id": "ev_chest", "name": "Royal Gear Chest", "price": 500, "cur": "festival_token", "give": {"gear_chest_ssr": 1}, "limit": 2},
		{"id": "ev_ring", "name": "Oath Ring", "price": 1500, "cur": "festival_token", "give": {"oath_ring": 1}, "limit": 1},
		{"id": "ev_gems", "name": "300 Gems", "price": 250, "cur": "festival_token", "give": {"gems": 300}, "limit": 5},
		{"id": "ev_stone", "name": "Evo Crystal x5", "price": 200, "cur": "festival_token", "give": {"star_stone": 5}, "limit": 5},
	]
const SHOP_ZENNYO := [
		{"id": "ev_shard", "name": "Zennyo Shard x10", "price": 300, "cur": "festival_token", "give": {"shard:zennyo": 10}, "limit": 8},
		{"id": "ev_ticket", "name": "Summon Ticket", "price": 150, "cur": "festival_token", "give": {"summon_ticket": 1}, "limit": 10},
		{"id": "ev_chest", "name": "Royal Gear Chest", "price": 500, "cur": "festival_token", "give": {"gear_chest_ssr": 1}, "limit": 2},
		{"id": "ev_ring", "name": "Oath Ring", "price": 1500, "cur": "festival_token", "give": {"oath_ring": 1}, "limit": 1},
		{"id": "ev_gems", "name": "300 Gems", "price": 250, "cur": "festival_token", "give": {"gems": 300}, "limit": 5},
		{"id": "ev_stone", "name": "Evo Crystal x5", "price": 200, "cur": "festival_token", "give": {"star_stone": 5}, "limit": 5},
	]
const SHOP_HYEONXA := [
		{"id": "ev_skin", "name": "Skin: Scarlet Mistletoe", "price": 1800, "cur": "festival_token", "give": {"skin:hyeonxa": 1}, "limit": 1},
		{"id": "ev_shard", "name": "Hyeonxa Shard x10", "price": 300, "cur": "festival_token", "give": {"shard:hyeonxa": 10}, "limit": 8},
		{"id": "ev_ticket", "name": "Summon Ticket", "price": 150, "cur": "festival_token", "give": {"summon_ticket": 1}, "limit": 10},
		{"id": "ev_chest", "name": "Royal Gear Chest", "price": 500, "cur": "festival_token", "give": {"gear_chest_ssr": 1}, "limit": 2},
		{"id": "ev_cake", "name": "Sweet Cake x3", "price": 90, "cur": "festival_token", "give": {"sweet_cake": 3}, "limit": 5},
		{"id": "ev_gems", "name": "300 Gems", "price": 250, "cur": "festival_token", "give": {"gems": 300}, "limit": 5},
		{"id": "ev_stone", "name": "Evo Crystal x5", "price": 200, "cur": "festival_token", "give": {"star_stone": 5}, "limit": 5},
	]
## Event-only special skins: hero -> the event that awards them (not sold in the Wardrobe).
const EVENT_SKINS := {"hyeonxa": "Starfall Christmas"}
## Events pinned to a calendar window (day_key range, 00:00 WIB) instead of the 14-day rotation.
## 20765 = 8 Nov 2026, 20819 = 1 Jan 2027.
const EVENT_PINS := [{"event": 5, "from": 20765, "to": 20819}]
const EVENTS := [
	{"name": "Moonlit Festival", "featured": "lumeira", "bg": "aqua",
		"desc": "The butterflies of the reef dance under the full moon. Clear festival stages to earn Event Tokens and trade them for Lumeira shards!",
		"intro": [["lumeira", "The reef is glowing tonight~ The butterflies want to dance with the moon."], ["lumeira", "Will you come? Something big sleeps at the Tidal Shrine... let's not wake it. ...Too late?"]],
		"outro": [["lumeira", "The Queen of the Tide is asleep again. And the moon is so bright~"], ["lumeira", "Thank you for dancing with me, Commander."]],
		"stages": [
			{"name": "Lantern Shore", "level": 4, "pool": ["slime", "ex_nymph"], "count": 3, "tokens": 30},
			{"name": "Coral Parade", "level": 12, "pool": ["slime", "slarkoi", "ex_nymph"], "count": 4, "tokens": 50},
			{"name": "Moonlit Grotto", "level": 22, "pool": ["eroghost", "slarkoi", "gumi_wolf"], "count": 4, "tokens": 80},
			{"name": "Tidal Shrine", "level": 34, "pool": ["evy_blood_sage", "eroghost", "gumi_wolf"], "count": 5, "tokens": 120},
			{"name": "Queen of the Tide", "level": 46, "pool": ["slime", "evy_blood_sage", "ygg_naar"], "count": 5, "tokens": 200, "boss": "slime"},
		],
		"shop": SHOP_LUMEIRA},
	{"name": "Primeval Safari", "featured": "atalanta", "bg": "dino",
		"desc": "The gate to the Primeval Vale is open again! Race through the jungle with Atalanta, collect Event Tokens and trade them for Atalanta shards.",
		"intro": [["atalanta", "Safari time! The dinosaurs are back and they're FAST. Finally, a worthy race!"], ["siv", "C-can I ride one? A small one?"]],
		"outro": [["atalanta", "We outran a Primeval Alpha! Best. Week. Ever."], ["atalanta", "Same time next season, Commander? I'm already stretching."]],
		"stages": [
			{"name": "Fern Trail", "level": 8, "pool": ["ex_nymph", "gumi_wolf"], "count": 3, "tokens": 30},
			{"name": "Waterfall Ford", "level": 16, "pool": ["gumi_wolf", "slime", "ex_nymph"], "count": 4, "tokens": 50},
			{"name": "Thunder Plains", "level": 26, "pool": ["scomantis", "gumi_wolf"], "count": 4, "tokens": 80},
			{"name": "Fossil Cliffs", "level": 38, "pool": ["slarkoi", "gumi_wolf", "ex_nymph"], "count": 5, "tokens": 120},
			{"name": "The Primeval Alpha", "level": 50, "pool": ["gumi_wolf", "slarkoi", "ex_nymph"], "count": 5, "tokens": 200, "boss": "gumi_wolf"},
		],
		"shop": SHOP_ATALANTA},
	{"name": "Necro Masquerade", "featured": "vexira", "bg": "necro",
		"desc": "Vexira is throwing a masked ball in the Necropolis. The guests are... mostly dead. Earn Event Tokens and trade them for Vexira shards.",
		"intro": [["vexira", "Ara~ a masquerade among the tombs. Dress nicely, Commander. The dead are watching."], ["rumi", "I'm charging triple for this. TRIPLE."]],
		"outro": [["vexira", "The last waltz is over. Even the ghosts are smiling~"], ["vexira", "You were the best-dressed guest. ...I'll pretend I didn't pick your mask."]],
		"stages": [
			{"name": "Gate of Masks", "level": 8, "pool": ["eroghost", "slime"], "count": 3, "tokens": 30},
			{"name": "Hall of Candles", "level": 16, "pool": ["voodoo", "eroghost"], "count": 4, "tokens": 50},
			{"name": "The Waltz of Bones", "level": 26, "pool": ["eroghost", "evy_blood_sage", "slarkoi"], "count": 4, "tokens": 80},
			{"name": "Crypt Ballroom", "level": 38, "pool": ["hairly", "eroghost", "ymir"], "count": 5, "tokens": 120},
			{"name": "The Phantom Host", "level": 50, "pool": ["eroghost", "hairly", "ymir"], "count": 5, "tokens": 200, "boss": "eroghost"},
		],
		"shop": SHOP_VEXIRA},
	{"name": "Starport Gala", "featured": "gemora", "bg": "space",
		"desc": "Gemora hosts a gala on the starport to celebrate the rekindled stars. Uninvited guests keep docking. Earn Event Tokens for Gemora shards.",
		"intro": [["gemora", "Gala protocol initiated. Dress code: formal. Weapon code: also formal."], ["xylia", "My starport! Don't scratch anything!"]],
		"outro": [["gemora", "Gala concluded. Satisfaction rating: 98 percent. The remaining 2 percent was the space slime."], ["gemora", "Commander. ...Thank you for the dance. Logging this memory permanently."]],
		"stages": [
			{"name": "Docking Bay", "level": 10, "pool": ["slime", "ex_nymph"], "count": 3, "tokens": 30},
			{"name": "Zero-G Ballroom", "level": 18, "pool": ["slime", "eroghost", "ex_nymph"], "count": 4, "tokens": 50},
			{"name": "Observation Deck", "level": 28, "pool": ["ygg_naar", "eroghost"], "count": 4, "tokens": 80},
			{"name": "Engine Core", "level": 40, "pool": ["svormentis", "ygg_naar", "evy_blood_sage"], "count": 5, "tokens": 120},
			{"name": "The Gatecrasher", "level": 52, "pool": ["slime", "ygg_naar", "eroghost"], "count": 5, "tokens": 200, "boss": "ygg_naar"},
		],
		"shop": SHOP_GEMORA},
	{"name": "Dragonbone Trials", "featured": "zennyo", "bg": "dragonfire",
		"desc": "Zennyo's little dragons must pass their ancient trial in the Dragonbone Caldera. Escort them, earn Event Tokens and trade for Zennyo shards.",
		"intro": [["zennyo", "The little dragons are old enough for the Trial of Embers. I'm... a little nervous."], ["shina", "Relax, sis. Big sister Shina is here. ...And the Commander."]],
		"outro": [["zennyo", "They passed! All of them! Look how proud they are~"], ["zennyo", "Thank you for protecting them, Commander. They want to sleep on your lap now."]],
		"stages": [
			{"name": "Ember Steps", "level": 10, "pool": ["gumi_wolf", "slarkoi"], "count": 3, "tokens": 30},
			{"name": "Ribcage Bridge", "level": 18, "pool": ["gumi_wolf", "evy_blood_sage"], "count": 4, "tokens": 50},
			{"name": "Lava Shelf", "level": 28, "pool": ["serpentia", "skelinch", "gumi_wolf"], "count": 4, "tokens": 80},
			{"name": "Skull of the Elder", "level": 40, "pool": ["evy_blood_sage", "eroghost", "slarkoi"], "count": 5, "tokens": 120},
			{"name": "The Cinder Warden", "level": 52, "pool": ["evy_blood_sage", "gumi_wolf", "slarkoi"], "count": 5, "tokens": 200, "boss": "evy_blood_sage"},
		],
		"shop": SHOP_ZENNYO},
	{"name": "Starfall Christmas", "featured": "hyeonxa", "bg": "ice", "fx": "snow", "color": "#ff5a6e",
		"art": "res://art/banners_event/banner_hyeonxa_xmas_1.png", "skin": "hyeonxa",
		"desc": "Hyeonxa traded her hydra robes for red lace and mistletoe. Clear the snowbound stages, earn Event Tokens and claim her limited skin SCARLET MISTLETOE.",
		"intro": [["hyeonxa", "Snow on the shrine, candles in the windows... and you, Commander, right on time."], ["hyeonxa", "I wore something festive. The hydras disapprove. Ignore them — they're jealous."], ["valeria", "Someone stole the Starfall tree star! Again! Hyeonxa, your snakes swear they didn't eat it."]],
		"outro": [["hyeonxa", "The star is back on the tree. The hydras are asleep. It's just us now."], ["hyeonxa", "Stand under the mistletoe with me, Commander. ...That's an order from your Matriarch. Merry Christmas."]],
		"stages": [
			{"name": "Snowbell Lane", "level": 10, "pool": ["slime", "ex_nymph"], "count": 3, "tokens": 30},
			{"name": "Candlelit Market", "level": 18, "pool": ["voodoo", "eroghost", "slime"], "count": 4, "tokens": 50},
			{"name": "Frozen Shrine Steps", "level": 28, "pool": ["lizamorph", "eroghost", "hairly"], "count": 4, "tokens": 80},
			{"name": "Gift Thief's Hideout", "level": 40, "pool": ["voodoo", "scomantis", "octra"], "count": 5, "tokens": 120},
			{"name": "The Grinch Hydra", "level": 52, "pool": ["octra", "lizamorph", "hairly"], "count": 5, "tokens": 200, "boss": "octra"},
		],
		"shop": SHOP_HYEONXA},
]
static var EVENT: Dictionary = EVENTS[0]

## Negative periods are pinned events (-1 - index into EVENT_PINS); the rest rotate the regular events.
static func set_event_period(period: int) -> void:
	if period < 0:
		EVENT = EVENTS[int(EVENT_PINS[-1 - period]["event"])]
		return
	var regular: Array = EVENTS.filter(func(e): return not e.has("skin"))
	EVENT = regular[posmod(period, regular.size())]

static func event_stage(i: int) -> Dictionary:
	var e: Dictionary = EVENT["stages"][i]
	var rng := RandomNumberGenerator.new()
	rng.seed = 55331 * (i + 1) + hash(str(EVENT["name"]))
	var units: Array = []
	var used: Array = []
	if e.has("boss"):
		units.append({"id": e["boss"], "cell": Vector2i(1, 1), "level": int(e["level"]) + 3, "boss": true})
		used.append(Vector2i(1, 1))
	while units.size() < int(e["count"]):
		var cell := Vector2i(rng.randi_range(0, 2), rng.randi_range(0, 2))
		if used.has(cell):
			continue
		used.append(cell)
		var pool: Array = e["pool"]
		units.append({"id": pool[rng.randi_range(0, pool.size() - 1)], "cell": cell, "level": e["level"], "boss": false})
	return {"index": i, "name": e["name"], "level": e["level"], "enemies": units, "energy": 8, "tokens": e["tokens"], "first_gems": 80 + i * 40}

# ---------------------------------------------------------------- first steps
## New-player path, one step at a time in the lobby goal box. Progress is read from the save.
const FIRST_STEPS := [
	{"id": "mail", "text": "Collect your gifts in the Mailbox", "route": "mail", "give": {"gold": 5000}},
	{"id": "summon", "text": "Summon heroes at the Aether Gate", "route": "gacha", "give": {"gems": 100}},
	{"id": "stage1", "text": "Clear Stage 1-1", "route": "story", "give": {"exp_potion": 2}},
	{"id": "level", "text": "Raise any hero to Lv.5", "route": "hero_detail", "params": {"id": "shina", "tab": "UPGRADE"}, "give": {"gold": 10000, "bouquet": 3}},
	{"id": "chapter1", "text": "Clear Chapter 1", "route": "story", "give": {"summon_ticket": 2, "gems": 350, "gear:weapon:SR": 1}},
]

## Display name of a tutorial key for the Guide Archive (MENU label when the key is a screen).
const TUTORIAL_NAMES := {"temper": "Forge: Temper", "tactics": "Commander Tactics", "limit_break": "Limit Break", "formation": "Formation",
	"gacha": "Summon", "hero_detail": "Hero Details", "worldboss": "World Boss", "hunt": "Boss Hunt", "rift": "Starlight Rift", "room": "Private Room"}
static func tutorial_name(key: String) -> String:
	if TUTORIAL_NAMES.has(key):
		return str(TUTORIAL_NAMES[key])
	for f in MENU_FEATURES:
		if str(f[0]) == key:
			return str(f[2])
	return key.capitalize()

## Icon of a tutorial key (the MENU icon of its screen, or a book).
static func tutorial_icon(key: String) -> String:
	var route := {"temper": "forge", "tactics": "", "limit_break": "", "formation": "", "gacha": "", "hero_detail": ""}.get(key, key) as String
	for f in MENU_FEATURES:
		if str(f[0]) == route:
			return str(f[1])
	return {"formation": "icon_formation", "gacha": "icon_gacha", "hero_detail": "icon_skills", "tactics": "icon_skill_tactical", "limit_break": "icon_awakening"}.get(key, "icon_codex") as String

# ---------------------------------------------------------------- first-visit tutorials
const TUTORIALS := {
	"guild_base": [["valeria", "Welcome to our Guild Base, Commander! Every guildmate who is online walks around in here with their main hero."],
		["valeria", "Tap the floor to walk, tap the glowing signs: Raid portal, Notice board for check-in, Shop, Tech shelf and Members."]],
	"dismantle": [["furu", "Too many duplicate cards? Tap a card to pick copies, then DISMANTLE them into Evo Crystals and Gold."],
		["furu", "Keep some copies though: Star Up and Evolution need duplicate cards. Missing cards cost extra Evo Crystals!"]],
	"evolution": [["shina", "Six gold stars is only the beginning, Commander. EVOLVE me and the stars turn blue: Azure!"],
		["shina", "Then Crimson red, Violet purple... and Abyss, black stars wrapped in black fire. Every step needs duplicate cards and Evo Crystals."]],
	"training": [["fidelia", "The Training Ground. These partners can't be defeated, so strike with everything you have."],
		["fidelia", "TRAIN measures your damage. SPAR lets her hit back. Use it to test a formation before a real fight."]],
	"messenger": [["lumeira", "We can text you now! Every day a few of us will send you a message."],
		["lumeira", "Pick a reply. Some answers make us happier than others... and that means more Bond~"]],
	"forge": [["shina", "The Forge! Salvage old gear for Embers, then REFORGE a piece into the set you want."],
		["shina", "FUSE three of a rarity into the next one. And LOCK anything you can't bear to lose~"]],
	"temper": [["shina", "TEMPER rerolls a piece's substats. Keep the ones you like, but each one you keep doubles the price."],
		["shina", "You always get to compare the result, so a bad roll never costs you your old stats~"]],
	"photo": [["mei", "Photo Studio! Pick a model, an outfit and a place. Drag me around, pinch to resize."],
		["mei", "Try a filter and a frame, add a caption, then SNAP. Your shots go into the album~"]],
	"date": [["glytta", "A date! Pick a spot, pick a partner, and answer the way she'd like best~"],
		["glytta", "Perfect dates give the most Bond and a golden photo for your album. Two dates a day!"]],
	"worldboss": [["kali", "A new colossus every week. It can't be killed — just hit it as hard as you can, three times a day."],
		["kali", "Bring heroes of its WEAKNESS element (+30% ATK). Your weekly damage unlocks rewards and sets your rank."]],
	"hunt": [["atalanta", "Boss Hunt! Six astral beasts, four difficulties each. Win once to unlock the next difficulty and SWEEP."],
		["atalanta", "Each target drops something different. Hunt Cores go to Lulu's exchange — and to Limit Break!"]],
	"rift": [["mora", "The Starlight Rift. Climb as high as you can — after every win, choose one Blessing. They stack."],
		["mora", "One defeat ends the run, but your best floor this week is kept. Every fifth floor... someone familiar waits."]],
	"kitchen": [["furu", "Welcome to the Kitchen! Ingredients drop from battles, the Garden and the free daily Market Basket."],
		["furu", "Sweet dishes make lovely gifts. Hearty meals buff the whole team for the next few battles. Cook more to learn new recipes!"]],
	"room": [["eurnipha", "Our private room~ Invite anyone, talk, give gifts, or just rest together."],
		["eurnipha", "Each of us has a favourite room — Bond doubles there. Higher Bond unlocks more rooms!"]],
	"festival": [["furu", "A festival changes every month! Win battles to collect Lantern Charms."],
		["furu", "Bring the featured heroes for extra charms, make a daily wish, and trade at the Festival Exchange."]],
	"tactics": [["fidelia", "Commander Tactics fire once per battle when their trigger happens — choose wisely before each fight."],
		["fidelia", "Barrage and Rally win races; Field Medic and Aegis win long battles. Upgrade them with Gold."]],
	"limit_break": [["siv", "6-star and stuck at the level cap? Limit Break! Each step adds +5 levels, up to Lv.100!"],
		["siv", "You'll need Hunt Cores, shards and Gold. The Cinder Witch drops Star Stones that count as shards!"]],
	"formation": [["fidelia", "The glowing column is our FRONT line. Tanks like me stand there. We attack enemies in the SAME ROW."],
		["furu", "Numbers = action order. Tap a hero to see her skill range on the enemy grid!"]],
	"gacha": [["furu", "This is the Aether Gate, where new allies answer your call."],
		["furu", "Every 80 summons guarantees an SSR, and your very first 10x summon always brings one!"],
		["shina", "Duplicates turn into shards. Use them to Star Up. Don't waste them!"]],
	"hero_detail": [["furu", "Here you can raise our Level, Skill and Stars, and equip gear and runes."],
		["furu", "The BOND tab is special. Gifts and Memories bring us closer... and unlock new outfits."],
		["shina", "Try tapping my head, body or legs. ...N-not too much!"]],
	"dungeon": [["lumeira", "Daily dungeons! Gold, EXP or gear, three tries each day."],
		["lumeira", "If you lose, the try comes back. Nothing to fear~"]],
	"arena": [["valeria", "The Arena. Other commanders' teams, controlled by their own strategy."],
		["valeria", "Climb the tiers this week; the season reward depends on where you finish."]],
	"garden": [["glytta", "Our garden! We relax here between battles."],
		["glytta", "Tap us to play — it raises our Bond. And try the Heart Catch mini-game!"]],
	"expedition": [["scylla", "...Send us on expeditions. We bring back loot while you rest."]],
	"guild": [["xylia", "A guild is an alliance. Check in and donate daily — every guild level makes all of us stronger."],
		["xylia", "And the Raid Boss... let's tear it apart together."]],
	"tower": [["kali", "The Tower of Trials. No Energy needed, and every floor can be cleared once."],
		["kali", "Every fifth floor has a Guardian with a Summon Ticket. Watch the THREAT bar before you climb."]],
	"event": [["lumeira", "A limited event! Its stages drop Event Tokens — more for every star you earn."],
		["lumeira", "Spend them in the event shop while it lasts. The tokens stay with you, but the items leave with the event."]],
	"friends": [["fidelia", "Your friends lend you a hero. Pick one as SUPPORT in Battle Prep for Story, Event and Tower."],
		["fidelia", "Send hearts every day for Friend Points, then trade them in the Friend Shop."]],
	"pass": [["valeria", "The Season Pass. Stages, dungeons, summons and missions all give Pass EXP."],
		["valeria", "Each level has a free reward. Premium adds a second row, and the Grand Prize at the top."]],
	"bestiary": [["scylla", "...Every foe you defeat is recorded here. The first kill reveals her entry and her art."],
		["scylla", "Keep hunting for the kill rewards. After 20 defeats, some of them can even be tamed."]],
	"gallery": [["glytta", "The Gallery keeps every outfit and artwork you have unlocked."],
		["glytta", "Tap a hero to open her album and see which pictures are still waiting for you~"]],
}

# ---------------------------------------------------------------- runes (Brown Dust style)
const RUNE_SLOTS := 3
const RUNE_MAX_TIER := 5
const RUNES := {
	"atk": {"name": "Fury Rune", "stat": "atk", "per_tier": 0.03, "color": Color("#ff6b5c")},
	"hp": {"name": "Vitality Rune", "stat": "hp", "per_tier": 0.04, "color": Color("#5ce07a")},
	"def": {"name": "Guard Rune", "stat": "def", "per_tier": 0.04, "color": Color("#5fb8ff")},
	"crit": {"name": "Precision Rune", "stat": "crit", "per_tier": 0.025, "color": Color("#ffd479")},
}

static func rune_value(r: Dictionary) -> float:
	return float(RUNES[r["type"]]["per_tier"]) * int(r["tier"])

static func rune_label(r: Dictionary) -> String:
	var d: Dictionary = RUNES[r["type"]]
	return "%s T%d  (+%.1f%% %s)" % [d["name"], int(r["tier"]), rune_value(r) * 100.0, str(d["stat"]).to_upper()]

# ---------------------------------------------------------------- costume / minigame / arena season
static func costume_price(idx: int) -> int:
	return 200 + 120 * idx

## ---- Special skins (Wardrobe-exclusive outfits, state key "special")
const SPECIAL_PRICE := 1280
## Ning Er, Spimei, Luby, Morana and Tamo's former special skins became their last evolution (20 Nov 2026);
## saves that bought one keep it unlocked through skins_bought.
const SPECIAL_SKINS := {
	"hyeonxa": "Scarlet Mistletoe",
	"angela": "Flamingo Feather Summer", "mei": "Surf Bunny Splash", "eropatra": "Pumpkin Pharaoh Night", "rubby": "Rubber Duck Holiday",
	"aqua": "Orange Sunburst", "tamo": "Foxfire Atelier",
}
## Second special skins for heroes that already own a first Wardrobe costume (state key "special2").
const SPECIAL_SKINS_2 := {
	"angela": "Seraphic Silk Lingerie",
}
## Heroes whose special skin was taken out of the game. Saves that bought one get a Skin Ticket back.
const WITHDRAWN_SKINS := ["lucidria", "kali", "abadonia"]

## Outfit index of a hero's primary special skin (-1 if none).
static func special_index(id: String) -> int:
	return _special_key_index(id, "special")

## Outfit index of a hero's second special skin (-1 if none).
static func special2_index(id: String) -> int:
	return _special_key_index(id, "special2")

static func _special_key_index(id: String, skey: String) -> int:
	var bid := base_id(id)
	if skey == "special" and not SPECIAL_SKINS.has(bid):
		return -1
	if skey == "special2" and not SPECIAL_SKINS_2.has(bid):
		return -1
	var states: Dictionary = _entry(bid).get("char_states", {})
	if not states.has(skey):
		return -1
	var keys: Array = states.keys().filter(func(k): return k != "lobby" and has_res(str(states[k].get("base", ""))))
	keys.sort_custom(func(a, b): return _state_sort_key(a) < _state_sort_key(b))
	return keys.find(skey)

static func is_special_skin(id: String, idx: int) -> bool:
	if idx < 0:
		return false
	return idx == special_index(id) or idx == special2_index(id)

static func special_skin_name(id: String, idx: int = -1) -> String:
	var bid := base_id(id)
	if idx >= 0 and idx == special2_index(bid):
		return str(SPECIAL_SKINS_2.get(bid, "Special Skin"))
	return str(SPECIAL_SKINS.get(bid, "Special Skin"))

## All special skins available in the Wardrobe: [{key, hero, idx, name, event}].
static func wardrobe_entries() -> Array:
	var out: Array = []
	for h in SPECIAL_SKINS.keys():
		var si := special_index(str(h))
		if si >= 0:
			out.append({"key": str(h), "hero": str(h), "idx": si, "name": str(SPECIAL_SKINS[h]), "event": EVENT_SKINS.has(h)})
		var si2 := special2_index(str(h))
		if si2 >= 0 and SPECIAL_SKINS_2.has(h):
			out.append({"key": "%s:2" % str(h), "hero": str(h), "idx": si2, "name": str(SPECIAL_SKINS_2[h]), "event": false})
	for h2 in SPECIAL_SKINS_2.keys():
		if not SPECIAL_SKINS.has(h2):
			var si2 := special2_index(str(h2))
			if si2 >= 0:
				out.append({"key": "%s:2" % str(h2), "hero": str(h2), "idx": si2, "name": str(SPECIAL_SKINS_2[h2]), "event": false})
	return out

const MINIGAME_REWARD_PLAYS := 3
const MINIGAME_SECONDS := 30
const ARENA_SEASON_DAYS := 7
const ARENA_TIERS := [
	{"name": "LEGEND", "rp": 1600, "give": {"gems": 1200, "summon_ticket": 5, "oath_ring": 1}},
	{"name": "DIAMOND", "rp": 1400, "give": {"gems": 800, "summon_ticket": 3}},
	{"name": "PLATINUM", "rp": 1200, "give": {"gems": 500, "summon_ticket": 2}},
	{"name": "GOLD", "rp": 1050, "give": {"gems": 300, "summon_ticket": 1}},
	{"name": "SILVER", "rp": 950, "give": {"gems": 150, "arena_coin": 200}},
	{"name": "BRONZE", "rp": 0, "give": {"gems": 80, "arena_coin": 100}},
]

static func arena_tier(rp: int) -> Dictionary:
	for t in ARENA_TIERS:
		if rp >= int(t["rp"]):
			return t
	return ARENA_TIERS[-1]

# ---------------------------------------------------------------- collection / garden / expedition
const COLLECTION_PER_HERO := 0.005   # +0.5% HP/ATK/DEF per hero owned
const GARDEN_SLOTS := 6
const GARDEN_TAPS_PER_DAY := 5
const EXPEDITIONS := [
	{"id": "herb", "name": "Herb Gathering", "hours": 1, "heroes": 1, "min_level": 1, "give": {"gold": 6000, "bouquet": 1, "ing_herb": 3}},
	{"id": "patrol", "name": "Border Patrol", "hours": 2, "heroes": 2, "min_level": 5, "give": {"hero_exp": 6000, "gold": 8000}},
	{"id": "ruins", "name": "Ancient Ruins Survey", "hours": 4, "heroes": 2, "min_level": 10, "give": {"gear_chest": 1, "skill_book": 1}},
	{"id": "hunt", "name": "Monster Hunt", "hours": 6, "heroes": 3, "min_level": 15, "give": {"gems": 80, "exp_potion": 4}},
	{"id": "rift", "name": "Rift Investigation", "hours": 8, "heroes": 3, "min_level": 25, "give": {"summon_ticket": 1, "gems": 60, "celestial_gem": 1}},
]

# ---------------------------------------------------------------- season pass
const PASS_LEVELS := 30
const PASS_EXP_PER_LV := 200
const PASS_PRICE := 980
const PASS_DAYS := 28
const PASS_EXP := {"stage": 15, "summon": 10, "dungeon": 25, "arena": 25, "guild": 20, "afk": 20, "quest": 60}

static func pass_reward(lv: int, premium: bool) -> Dictionary:
	if not premium:
		if lv % 10 == 0:
			return {"summon_ticket": 2, "gems": 100}
		if lv % 5 == 0:
			return {"skill_book": 2}
		match lv % 3:
			0: return {"gems": 40}
			1: return {"gold": 8000 + lv * 500}
			_: return {"exp_potion": 2}
	if lv == PASS_LEVELS:
		return {"oath_ring": 1, "summon_ticket": 5}
	if lv % 10 == 0:
		return {"gear_chest_ssr": 1, "gems": 300}
	if lv % 3 == 0:
		return {"summon_ticket": 1}
	match lv % 3:
		1: return {"gems": 80}
		_: return {"skill_book": 1, "celestial_gem": 1}

# ---------------------------------------------------------------- daily dungeons
const DUNGEON_TRIES := 3
const DUNGEON_LEVELS := [5, 15, 27, 40, 55]
const DUNGEONS := [
	{"id": "gold", "name": "Golden Vault", "icon": "icon_gold", "bg": "asgard", "pool": ["slime", "slarkoi", "gumi_wolf"],
		"desc": "Greedy guardians hoard treasure. Earn huge amounts of Gold."},
	{"id": "exp", "name": "Crystal Sanctum", "icon": "icon_crystal", "bg": "ice", "pool": ["eroghost", "ex_nymph", "evy_blood_sage"],
		"desc": "Aether crystals grow here. Earn Hero EXP and EXP Potions."},
	{"id": "gear", "name": "Armory Ruins", "icon": "icon_equipment", "bg": "hell", "pool": ["slarkoi", "gumi_wolf", "ygg_naar"],
		"desc": "Ancient forges guarded by beasts. Earn equipment and Gear Chests."},
]

static func dungeon_def(id: String) -> Dictionary:
	for d in DUNGEONS:
		if d["id"] == id:
			return d
	return DUNGEONS[0]

static func dungeon_stage(id: String, diff: int) -> Dictionary:
	var d := dungeon_def(id)
	var lvl: int = DUNGEON_LEVELS[diff]
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(id) + diff * 7717
	var units: Array = []
	var used: Array = []
	var count := 3 + mini(2, diff)
	if diff >= 2:
		units.append({"id": d["pool"][-1], "cell": Vector2i(1, 1), "level": lvl + 2, "boss": true})
		used.append(Vector2i(1, 1))
	while units.size() < count:
		var cell := Vector2i(rng.randi_range(0, 2), rng.randi_range(0, 2))
		if used.has(cell):
			continue
		used.append(cell)
		var pool: Array = d["pool"]
		units.append({"id": pool[rng.randi_range(0, pool.size() - 1)], "cell": cell, "level": lvl, "boss": false})
	var m := diff + 1
	var rewards := {}
	match id:
		"gold":
			rewards = {"gold": 12000 * m * m}
		"exp":
			rewards = {"hero_exp": 2500 * m * m, "exp_potion": m, "skill_book": 1 + diff / 2}
		"gear":
			rewards = {"gold": 3000 * m, "gear_chest": 1 + diff / 2, "forge_ember": 3 * m}
	return {"id": id, "diff": diff, "level": lvl, "enemies": units, "rewards": rewards, "bg": d["bg"], "name": "%s  Lv.%d" % [d["name"], diff + 1]}

# ---------------------------------------------------------------- bond stories (Sakura Oath "memories")
const BOND_STORY_REQ := [3, 6, 10]
const BOND_STORY_TITLES := ["First Steps", "A Quiet Evening", "Promise Under the Stars"]
const BOND_STORY_REWARDS := [{"gems": 60, "bouquet": 1}, {"gems": 120, "celestial_gem": 1}, {"gems": 250, "summon_ticket": 2}]

static var _voice_json: Dictionary = {}
static var _prof_json: Dictionary = {}

## Story speaker ids may carry a variant prefix ("mirror:", "hollow:", "echo:").
static func base_id(id: String) -> String:
	for p in ["mirror:", "hollow:", "echo:", "ashen:", "feral:", "frost:", "dream:", "jade:"]:
		if id.begins_with(p):
			return id.substr(p.length())
	return id

static var _news_json: Array = []
const NEWS_SINCE := "2026-11-21"

## Notices shown on the lobby board (edit data/news.json; newest first).
static func news() -> Array:
	if _news_json.is_empty():
		var f := FileAccess.open("res://data/news.json", FileAccess.READ)
		if f:
			var d = JSON.parse_string(f.get_as_text())
			if d is Array:
				# the board shows player-facing notices only: everything before NEWS_SINCE is development history
				# (kept in data/news.json as the changelog); "pin": true keeps an older notice visible
				_news_json = (d as Array).filter(func(n): return str(n.get("date", "")) >= NEWS_SINCE or bool(n.get("pin", false)))
	return _news_json

static func profile(id: String) -> Dictionary:
	if _prof_json.is_empty():
		_prof_json = _load_json("res://data/profiles.json")
	return _prof_json.get(id, {})

## Lobby backgrounds: unlocked by story progress (stages cleared).
const LOBBY_SCENES := [
	{"key": "partner", "name": "Her Realm", "req": 0},
	{"key": "lobby", "name": "Moonlit Cathedral", "req": 0}, {"key": "forest", "name": "Whispering Woods", "req": 6},
	{"key": "aqua", "name": "Sunken Reef", "req": 12}, {"key": "hell", "name": "Infernal Citadel", "req": 18},
	{"key": "ice", "name": "Frostvale", "req": 24}, {"key": "galaxy", "name": "Void Rift", "req": 30},
	{"key": "asgard", "name": "Celestial Asgard", "req": 36}, {"key": "battle", "name": "Ashen Battlefield", "req": 42},
	{"key": "boss", "name": "Eclipse Citadel", "req": 48}, {"key": "world", "name": "Shattered Continent", "req": 54},
	{"key": "pool", "name": "Poolside Resort", "req": 60}, {"key": "blackmarket", "name": "Night Market", "req": 72},
	{"key": "space", "name": "Starport Horizon", "req": 108}, {"key": "alien", "name": "Mycelia", "req": 114},
	{"key": "blackhole", "name": "Event Horizon", "req": 120}, {"key": "bigtree", "name": "Crown of Yggdrasil", "req": 126},
	{"key": "gameroom", "name": "Commander's Room", "req": 0}, {"key": "room1", "name": "Cozy Bedroom", "req": 12},
	{"key": "room2", "name": "Dragon Bedroom", "req": 30}, {"key": "onsen", "name": "Moonlit Onsen", "req": 48},
	{"key": "abaddon", "name": "Abaddon City", "req": 156}, {"key": "dino", "name": "Primeval Vale", "req": 162},
	{"key": "necro", "name": "Necropolis", "req": 168}, {"key": "apocalypse", "name": "Abaddon Burning", "req": 174},
	{"key": "dragonfire", "name": "Dragonbone Caldera", "req": 132}, {"key": "outland", "name": "The Outland", "req": 144},
]

## Equipped outfit bonus (Brown Dust style costumes): +2% ATK & HP per outfit tier, max +10%.
static func outfit_bonus(skin: int) -> float:
	return minf(0.10, 0.02 * float(skin))
static var _mem_json: Dictionary = {}
static var _tap_json: Dictionary = {}

static func _load_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if parsed is Dictionary else {}

## Interactive click dialogues for a hero (res://data/hero_tap_dialogs.json): {"head": [...], "body": [...], "legs": [...], "prompt": [line, opts, replies]}.
static func hero_tap_dialog(id: String) -> Dictionary:
	if _tap_json.is_empty():
		_tap_json = _load_json("res://data/hero_tap_dialogs.json")
	return _tap_json.get(base_id(id), {})

## Zone-aware interactive click line: cycles between her voiced line (`fallback`) and her bespoke zone lines.
static func hero_tap_line(id: String, zone: String, step: int, fallback: String) -> String:
	var td := hero_tap_dialog(id)
	var arr: Array = td.get(zone, [])
	if arr.is_empty():
		return fallback
	var pool: Array = [fallback] + arr if fallback != "" else arr
	return str(pool[posmod(step, pool.size())])

## Hero voice line: {"jp": .., "en": .., "path": ..}. Categories: greet, tap, bond, skill, win, summon.
static func voice(id: String, cat: String) -> Dictionary:
	if _voice_json.is_empty():
		_voice_json = _load_json("res://data/voice_lines.json")
	var h: Dictionary = _voice_json.get(id, {})
	var l: Array = h.get("lines", {}).get(cat, [])
	if l.size() < 2:
		var pool: Array = VOICE.get(cat, VOICE["tap"])
		return {"jp": "", "en": str(HERO_LINES.get(id, pool[0])) if cat == "greet" else str(pool[randi() % pool.size()]), "path": ""}
	return {"jp": l[0], "en": l[1], "path": "res://audio/voice/%s_%s.wav" % [id, cat]}

static func _memories(id: String) -> Array:
	if _mem_json.is_empty():
		_mem_json = _load_json("res://data/memories.json")
	return _mem_json.get(id, [])

## What reaching Bond `lv` unlocks for hero `id` (besides the +2% stats every level).
static func bond_unlocks(id: String, lv: int) -> Array:
	var out: Array = []
	for k in BOND_STORY_REQ.size():
		if int(BOND_STORY_REQ[k]) == lv:
			out.append("Memory: \"%s\"" % bond_story_title(id, k))
	if lv == DATE_BOND:
		out.append("Dates unlocked")
	for rd in ROOMS:
		if int(rd["bond"]) == lv and lv > 1:
			out.append("Room: " + str(rd["name"]))
	if lv == 5:
		out.append("Affection voice line")
	if lv in [4, 7, 10]:
		out.append("New outfit may be unlocked")
	if lv == MAX_BOND:
		out.append("Oath Ceremony")
	return out

static func bond_story_title(id: String, ep: int) -> String:
	var m := _memories(id)
	if ep < m.size():
		return str(m[ep].get("title", BOND_STORY_TITLES[ep]))
	return BOND_STORY_TITLES[ep]

static func bond_story(id: String, ep: int) -> Array:
	var m := _memories(id)
	var lines: Array = (m[ep].get("lines", []) if ep < m.size() else _bond_story_template(id, ep)).duplicate(true)
	if lines.size() >= 2:
		lines.insert(lines.size() - 1, choice_line(id, MEMORY_CHOICES[ep % MEMORY_CHOICES.size()]))
	return lines

# ---------------------------------------------------------------- approach / dating
## What a hero responds to best: 0 = kindness/protection, 1 = training together, 2 = her powers/curiosity.
static func liking(id: String) -> int:
	var r := role_of(id)
	if r in ["TANK", "PALADIN", "KNIGHT", "HEALER", "BUFFER"]:
		return 0
	if r in ["WARRIOR", "ASSASSIN", "RANGER"]:
		return 1
	return 2

const MEMORY_CHOICES := [
	["\"You can always rely on me.\"", "\"Want to train together later?\"", "\"Tell me more about your power.\""],
	["\"You look beautiful tonight.\"", "\"Let's spar at dawn tomorrow.\"", "\"Could you show me a spell?\""],
	["\"I'll protect you, always.\"", "\"Let's grow stronger together.\"", "\"Your power amazes me.\""],
]
const TALK_TOPICS := [
	["What should I do on my day off, Commander?", ["\"Rest. You deserve it.\"", "\"Train with me!\"", "\"Study something new.\""]],
	["Do you think I'm strong enough?", ["\"You're strong because you care.\"", "\"Stronger than anyone I know.\"", "\"Your talent is incredible.\""]],
	["What kind of present would you give me?", ["\"Flowers, picked by me.\"", "\"A new weapon.\"", "\"An ancient grimoire.\""]],
	["The night sky is pretty, isn't it?", ["\"Not as pretty as you.\"", "\"Perfect for a night run!\"", "\"Do you know the constellations?\""]],
	["I made a mistake in the last battle...", ["\"Everyone makes mistakes. I've got you.\"", "\"Let's drill it until it's perfect.\"", "\"What did you learn from it?\""]],
	["Will you stay a little longer today?", ["\"As long as you want.\"", "\"Only if you race me back!\"", "\"Tell me a story and I'll stay.\""]],
]

## Builds a choice line ["?", id, options, replies, bond gains] tuned to the hero's personality.
static func choice_line(id: String, opts: Array, scale: float = 1.0) -> Array:
	var fav := liking(id)
	var gains: Array = []
	var replies: Array = []
	for k in opts.size():
		var g := 40 if k == fav else (20 if (k + 1) % 3 == fav else 10)
		gains.append(int(g * scale))
		var cat := "bond" if k == fav else ("greet" if (k + 1) % 3 == fav else "tap")
		replies.append(str(voice(id, cat)["en"]))
	return ["?", id, opts, replies, gains]

## Each hero has one favourite gift (x2 Bond EXP).
const GIFTS := ["bouquet", "sweet_cake", "perfume", "celestial_gem"]
static func fav_gift(id: String) -> String:
	return GIFTS[absi(hash(id)) % GIFTS.size()]

static func _bond_story_template(id: String, ep: int) -> Array:
	var n := name_of(id)
	var title := title_of(id).to_lower()
	var line: String = HERO_LINES.get(id, "I'm glad you're here.")
	match ep:
		0:
			return [[id, "Commander, do you have a moment? I... wanted to talk."],
				["commander", "Of course. What's on your mind, %s?" % n],
				[id, "Everyone calls me the %s. Sometimes the title feels heavier than my weapon." % title],
				[id, "But when we fight side by side, I forget about it. I'm just... me."],
				["commander", "Then just be you. That's who I trust."],
				[id, line]]
		1:
			return [[id, "Oh, you came! I was hoping you'd find me here."],
				[id, "The camp is so quiet tonight. No battles, no orders... just the wind."],
				["commander", "You seem calmer than usual."],
				[id, "Hehe, maybe that's your fault. You make it easy to relax."],
				[id, "Say, Commander... after the Eclipse is gone, will you still need me?"],
				["commander", "I'll always need you."],
				[id, "...Then I'll keep getting stronger. For you."]]
		_:
			return [[id, "Look up, Commander. Every star feels close tonight."],
				[id, "I've fought for so long, I forgot what I was fighting for."],
				[id, "Now I know. It's this moment. It's you."],
				["commander", "%s..." % n],
				[id, "Promise me something. No matter how dark it gets, don't let go of my hand."],
				["commander", "I promise."],
				[id, "Then I swear it too. Forever and always, Commander. ♥"]]

# ---------------------------------------------------------------- guild
const GUILD_MAX_LV := 10
## Guild Tech: permanent team bonuses bought with Guild Coins. A tech can't be higher than the guild's level.
const GUILD_TECH := [
	{"id": "vigor", "name": "Banner of Vigor", "stat": "hp", "per": 0.006, "icon": "icon_heart", "color": "#7fe0b0"},
	{"id": "edge", "name": "Whetstone Rite", "stat": "atk", "per": 0.006, "icon": "icon_combat_target", "color": "#ff9a5a"},
	{"id": "bulwark", "name": "Stone Bulwark", "stat": "def", "per": 0.006, "icon": "icon_formation", "color": "#9fd0ff"},
	{"id": "focus", "name": "Hawk's Focus", "stat": "crit", "per": 0.004, "icon": "icon_awakening", "color": "#ffd479"},
]
const GUILD_TECH_MAX := 10
static func guild_tech_cost(lv: int) -> int:
	return 60 + 40 * lv   # coins for level lv -> lv + 1 (2,400 in total per tech)
const GUILDS := [
	{"name": "Eclipse Vanguard", "desc": "Top raiders. Daily raid attacks expected.", "lv": 6, "color": "#ff7a5c", "tags": ["RAID", "ACTIVE"], "members": 28, "activity": 0.92},
	{"name": "Moonlight Garden", "desc": "Casual & friendly. Bond lovers welcome!", "lv": 3, "color": "#7fd8ff", "tags": ["CASUAL", "BOND"], "members": 17, "activity": 0.55},
	{"name": "Abyssal Covenant", "desc": "Tower climbers and arena grinders.", "lv": 5, "color": "#b98cff", "tags": ["TOWER", "ARENA"], "members": 23, "activity": 0.78},
]
const FRIEND_NAMES := ["Hana", "Daichi", "Mei", "Riku", "Sakura", "Yuki", "Haru", "Kaede", "Ayame", "Toma"]
const MEMBER_NAMES := ["Rinne", "Kaito", "Yuzu", "Hikari", "Aria", "Zero", "Mochi", "Seren", "Kuro", "Akane", "Nova", "Ren", "Luna", "Sora"]

# ------------------------------------------------------------------ Hairly's Fortune (lobby NPC)
const HAIRLY_PIVOTS := {"eye_l": Vector2(0.458, 0.164), "eye_r": Vector2(0.539, 0.162), "eye_size": Vector2(0.022, 0.0048),
	"mouth": Vector2(0.502, 0.254), "mouth_size": Vector2(0.014, 0.0012), "neck": Vector2(0.52, 0.29), "hand": Vector2(0.33, 0.26),
	"chest": Vector2(0.52, 0.40), "hips": Vector2(0.55, 0.60), "hair_band": Vector2(0.2, 0.78)}
const GRAFITY_PIVOTS := {"eye_l": Vector2(0.459, 0.230), "eye_r": Vector2(0.574, 0.228), "eye_size": Vector2(0.026, 0.0075),
	"mouth": Vector2(0.519, 0.297), "mouth_size": Vector2(0.017, 0.0016), "neck": Vector2(0.52, 0.34), "chest": Vector2(0.50, 0.47),
	"hand": Vector2(0.47, 0.90), "hips": Vector2(0.50, 0.60), "hair_band": Vector2(0.18, 0.70),
	"flames": [Vector3(0.40, 0.08, 0.05), Vector3(0.63, 0.08, 0.05), Vector3(0.22, 0.67, 0.07),
		Vector3(0.68, 0.80, 0.05), Vector3(0.36, 0.87, 0.045), Vector3(0.58, 0.87, 0.045)]}
## Commander Road: one reward per milestone of Player level (big ones every 25 levels).
static func road_levels() -> Array:
	var out: Array = []
	for lv in range(5, 101, 5):
		out.append(lv)
	return out

static func road_reward(lv: int) -> Dictionary:
	if lv % 50 == 0:
		return {"gems": 300 + lv * 4, "summon_ticket": 3 + lv / 25, "celestial_gem": 1, "skin_ticket": 1}
	if lv % 25 == 0:
		return {"gems": 300 + lv * 4, "summon_ticket": 3 + lv / 25, "celestial_gem": 1}
	if lv % 10 == 0:
		return {"gems": 150, "summon_ticket": 1}
	return {"gems": 60 + lv, "gold": 5000 * lv / 5}

## Bestiary: kill milestones per enemy type (rewards claimed once each).
const BESTIARY_TIERS := [
	{"kills": 10, "give": {"gems": 30}}, {"kills": 50, "give": {"gems": 60, "gold": 20000}},
	{"kills": 150, "give": {"summon_ticket": 1}}, {"kills": 400, "give": {"celestial_gem": 1, "gems": 100}},
]
## ---- Hunter's Lore: every bestiary milestone (10 / 50 / 150 / 400 kills) is one lore level vs that foe.
const LORE_DMG := 0.03       # +3% damage dealt to her per level
const LORE_GUARD := 0.02     # -2% damage taken from her per level

## ---- Taming (Bestiary): defeat enough of a foe, then tame her and grow a bond like a hero.
const TAME_KILLS := 20
const TAME_GOLD := 10000
const PET_MAX_BOND := 10
const PET_PATS_PER_DAY := 5
const COMPANION_PER_BOND := 0.005
## extra forms (evolutions) of a foe: index k unlocks at FORM_KILLS[k] kills OR pet bond FORM_BOND[k]
const FORM_KILLS := [1, 30, 80, 160, 300, 500, 800, 1200]
const FORM_BOND := [0, 2, 4, 6, 8, 9, 10, 10]
const PET_REWARDS := {3: {"gems": 50}, 5: {"gems": 80, "gold": 20000}, 7: {"summon_ticket": 1}, 10: {"gems": 200, "celestial_gem": 1}}
## personality per foe: [greeting when tamed, talk lines..., gift thanks, pat reaction]
const PET_LINES := {
	"amatera": ["Chains again? ...No. Yours are lighter. I will stay.", "These hands burned every door I touched. You left yours open anyway.", "The pit taught me to count in screams. Teach me something quieter.", "Careful. They're cursed. ...You held them anyway. Fool.", "A gift, for the thing in the chains? ...I have no pocket. I'll hold it."],
	"anthis": ["I only followed your lantern. ...It's warm. May I stay near it?", "Moths don't choose the light. I did. Remember that.", "My powder stains everything. Your sleeve is silver now. Sorry.", "Soft... don't brush too hard. The wings tear.", "For me? I'll keep it where the dust won't reach."],
	"cleara": ["Three thousand years asleep, and I wake to YOU. Acceptable.", "My tomb had gold, servants and silence. Your camp has bad tea. I prefer the tea.", "Kneel? No, no. Sit. A queen gets lonely on a coffin.", "You may fan me. ...You may also stop looking so pleased.", "An offering! Finally someone remembers the customs."],
	"code_zero": ["Unit Code Zero. Pilot status: reassigned to... you. Confirm.", "The worm is called Byte. It ate my last commander's boots. Not yours. Yet.", "Running diagnostics. Heart rate elevated near you. Logging as 'error'.", "Helmet contact detected. ...Do it again. For calibration.", "Supply received. Byte says thank you. I also say it."],
	"cow_girl": ["Moo~ You win! So I'm your problem now, Commander!", "I swing the log, you point where. Easy teamwork!", "Milk's fresh every morning. Don't make it weird.", "Hehe, the bell jingles when you pat! Again!", "A present?! I'll trade you a hug. No refunds!"],
	"graeae": ["...Don't unwrap me. ...You may stay, if you don't unwrap me.", "The mouth is always hungry. I am not. We argue.", "It bit a priest once. It has never bitten you. It likes you. Awful.", "Mm. Gentle. The bandages remember gentle.", "It wants to eat the ribbon. I'm keeping the gift."],
	"kurenai": ["You parried my blades. Nobody parries my blades. Train me.", "A mantis prays before she strikes. Lately I pray you'll watch.", "Stand still. There's a leaf in your hair. ...I wasn't going to cut it.", "Hm. Your hand is steady. Good. Keep it there.", "A gift before a duel is an insult. After one... it is allowed."],
	"lamia": ["My scythe was tired of cutting strangers. It can rest on your wall.", "They call me Reaver. You call me by name. Keep doing that.", "Purple is the colour of a bruise healing. I looked it up for you.", "The armour bites. I don't. ...Mostly.", "Tch. Fine. I'll take it. Don't tell the others I smiled."],
	"lolth": ["Come into my parlour~ ...No? Then I'll come into yours.", "My children whisper your name at night. All eight hundred of them.", "A web is just a letter nobody answered. You answered.", "Careful, darling. Eight legs, and all of them ticklish.", "For me? I'll wrap it in silk so it never leaves."],
	"nagini": ["Don't meet my eyes— ...oh. You did. And you're still warm.", "The lake was so still I forgot my own voice. Say something. Anything.", "My hair hisses when I'm happy. Ignore it. Please.", "They coil around your wrist on their own. I'm not doing that.", "A gift... I'll keep it above the waterline."],
	"nox": ["Hehehe~ You caught me! Now I stick to you. Forever. That's the rule.", "I'm made of midnight and bad ideas. Want some?", "I ate your left sock. It called to me.", "Squish~ again! Push harder, I bounce back!", "Shiny! I'll keep it inside me. You can see it float, look!"],
	"octavia": ["Eight arms, Commander. One for you. The other seven for whoever's rude to you.", "The deep is quiet. You are loud. I've decided I like loud.", "Stop counting the suckers. ...Three hundred and twelve.", "Mm. Not the horns. ...Fine. The horns.", "A surface gift. It will rust below. I'll keep it up here, then."],
	"rin": ["My sting didn't stop you. Nothing I have stops you. Fine. I yield.", "The venom's cold, not cruel. There's a difference. Learn it.", "I rest upside down. Don't stare. ...You're staring.", "Careful near the tail. It has opinions.", "For me? Hm. It's blue. You noticed I like blue."],
	"roza": ["Ha! Outgunned by a commander with no gun. Sign me up.", "Every rifle here has a name. The newest one's named after you.", "Gold's heavy, boss. So's being alone with it.", "Whoa— easy. Safety's on. Mine isn't.", "A gift? I'd shoot the moon for you. Say the word."],
	"selene": ["A commander who won't look away... dangerous. I'll stay and study you.", "I feed on longing. You have so little. It's maddening.", "Wings are for leaving. I keep folding them around you.", "Mm... that's my line, you know.", "No one gives a succubus gifts. They only take. ...Thank you."],
	"veyr_nok": ["They all turned to look at you. All of them. So I did too.", "Each balloon is an eye I didn't want anymore. This one likes you.", "Don't pop them. They cry, and then I cry, and it's a whole thing.", "The braid is three metres. Yes, you may carry the end.", "A gift! Every eye is watching it. They approve."],
	"xaniyus": ["The tide sent me to herald something. I think it was you.", "The horn hums when the sea is near. It hums near you too.", "I walk badly on land. Walk slowly with me.", "Not the horn— ...mm. All right. Once.", "The tide takes offerings. I am keeping this one."],
	"octra": ["Hm. You tamed me — or my beast? ...Both of us bite, Commander.", "My beast has a hundred eyes. All of them sulk when you leave.", "I sat on an abyss for a thousand years. Your lap is... an upgrade.", "Mm... the beast is purring. So am I. Don't tell anyone.", "A gift? The abyss never gave me gifts. Only hunger. ...Thank you."],
	"eroghost": ["...You see me? Nobody ever sees me. Fine. I'll haunt YOU now.", "I used to rattle chains at travellers. Now I rattle them at your door. Progress.", "Ghosts don't sleep. I just watch you sleep. ...Is that weird?", "Warm hands. Ugh. Do it again.", "Ooh, a gift! I'll keep it forever. Literally forever."],
	"evy_blood_sage": ["A commander who tames witches... how delightfully reckless.", "My spells drink blood. I prefer tea, honestly. Bitter, like me.", "Stay still. I'm reading your fate in the candle wax. ...You'll spoil me rotten.", "Mm. Your touch is warmer than any blood rite.", "A present? You do know how to court a witch."],
	"gumi_wolf": ["Awoo! Nine tails, one master. Pet me. Now.", "I can smell the moon from here. And snacks. Mostly snacks.", "If you scratch behind my ears, I'll chase every monster away. Deal?", "Yes— right there— oh, my tails are wagging, don't look!", "Food! You brought food! Best master!"],
	"slarkoi": ["Grrr... wrapped in bandages for three thousand years, and YOU unwrap my heart?", "The crypt was quiet. Your camp is loud. ...I like loud.", "My bandages are clean today. I washed them. For you. Don't make it weird.", "Careful, I'm fragile. Three thousand years fragile.", "Treasure! A pharaoh's tribute! ...It's a cake. I'll take it."],
	"ygg_naar": ["The Primordial Eye opens... and sees only you.", "I have watched the stars be born. You are... more interesting.", "Blink twice if you love me. ...I only have one eye. I blinked once. Decide.", "My eye waters when you pat me. It is not crying. It is dew.", "A gift for the Eye. It shall be watched over for eternity."],
	"ex_nymph": ["The forest cast me out. ...Will you let me grow here instead?", "Flowers bloom where I step. Thorns too. Watch your feet.", "Talk to me like you talk to plants. Slowly. Kindly.", "Leaves rustle when I'm happy. Listen.", "For me? ...I'll plant it. It will grow into something beautiful."],
	"slime": ["Blorp! The Queen of Jelly accepts your service! ...I mean, your friendship.", "I can be any shape you want. A heart? There. Blorp.", "Poke me. Go on. Jiggle. Ehehe.", "Squish squish! More!", "I'll absorb it! In the cute way. Thank you!"],
	"hairly": ["My hair has bound kings... and it chose you. Lucky.", "I braid fortunes into my tresses. Yours keeps tangling with mine.", "Brush my hair a hundred times and I'll tell you a secret.", "Gently... my hair has feelings. So do I.", "Oh, a ribbon-worthy gift. You may stay."],
	"svormentis": ["THE MAW HUNGERS. ...For conversation, apparently.", "I devoured a mountain once. I regret nothing. It was crunchy.", "Speak. My teeth are listening.", "I am purring. Maws can purr. Do not question it.", "TRIBUTE. ACCEPTED. MOST DELICIOUS."],
	"ymir": ["The Bone Queen kneels to no one. ...Sit with me instead.", "My throne is cold. Your camp fire is not. I'll allow it.", "Count my bones and you'll find one cracked. You did that. Heart-shaped.", "Your warmth reaches even bone. How irritating. Continue.", "A queen's offering. I shall wear it on my crown."],
	"scomantis": ["Click-click. My stinger is sheathed. For now. For you.", "Emerald venom, emerald eyes, emerald heart. Don't step on it.", "I molt when I'm nervous. ...I have molted twice today.", "Click! ...That tickles, stop. No, don't stop.", "A gift? I'll hoard it with my shinies."],
	"skelinch": ["Yo. Hellfire Punk, at your service. Don't make it lame.", "I punch demons for fun. I'll punch yours. For free.", "My gauntlets are on fire. My heart? Eh. Smouldering.", "Heh. Head-pats. So uncool. ...Again.", "Ooh, shiny. You got taste, boss."],
	"serpentia": ["Sssso you are the one who calmed the flame-scales. Interesting.", "My coils are warm. Rest on them if you like. I won't squeeze. Much.", "Lamias shed their skin every spring. I shed my pride for you.", "Hsss... your hand is cool on my scales. Perfect.", "A treasure for my hoard. You may coil beside it."],
	"voodoo": ["Stitched together and stitched to you. Funny, isn't it?", "I dance when the strings pull. Lately, they pull toward you.", "Don't poke the pins. ...Okay, you can poke one.", "Soft hands... my stitches are loosening. That's a good thing.", "A gift! I'll sew it into my heart pocket."],
	"lizamorph": ["...crawls closer... ...stays.", "The shadows under your bed? Me. I'm guarding you.", "I don't talk much. I listen. You talk. I like your voice.", "...(happy shadow noises)...", "...for me? ...(shadow curls around it protectively)."],
	# ---- 7 December 2026 enemies (17)
	"gru": ["Welcome to the Dreadbone Throne... you beat me, so take responsibility.", "Kyaaah! Stop that, my bone armour is ticklish!", "Quiet! Even a Demon Lord gets lonely at night—sit beside me.", "Ahhh... mm, feels so good... stroking a Demon Lord's horns, how fearless.", "What's this offering... not bad, I'll keep it right beside my throne."],
	"aeko": ["I'm Aeko, the Crimson Horn Fiend! You've got some fiery spirit!", "Kyaaah! Stop, the base of my horns is my weak spot!", "Shut up! What's wrong with a fiend curling up by a human campfire!?", "Ahhh... mm, feels good... my tail's wagging on its own!", "Wait, what is this!? For me? ...Hehe, I'll treasure it forever!"],
	"orbis_bunny": ["Hop! Orbital Cannon Bunny has switched your tag from target to VIP!", "Kyaaah! Stop~, my bunny-ear sensors are overheating!", "Muting all noisy channels! Receiving only your voice now~", "Ahhh... behind the ears feels amazing~ Power output rising!", "Whoa, what's this?! I'll store it safely inside my orbital pod!"],
	"tenchu": ["Tenchu of the Bloodmoon... reading my gale strikes shows fine command.", "Kyaaah! Stop, don't ruffle my black feathers backward!", "Too loud... listen to the wind. Tonight is calm enough.", "Ahhh... tch, feeling this good... a tengu's pride is slipping...", "What is this gift... you have my thanks. I shall keep it close."],
	"undying": ["I am Undying, Lich Queen of Ash... dare you hold my soul-lantern?", "Stop that... ahhh, my skin is cold yet your hand burns so warm...", "What a noisy mortal... yet that liveliness feels nostalgic.", "Ahhh... mm, feels wonderful... my chest feels warm after a millennium.", "Oh, what is this? A present rather than a funeral offering? Lovely."],
	"vespera": ["Fufu, Vespera, Nightsting Matriarch. One sting and you'll be hooked.", "Please stop... ahn, right near my stinger is sensitive...!", "Noisy darling~ Hold still and I'll only use the sweet venom~", "Ahhh... mm, feels so good... even my venom is melting sweet.", "My, what's this? Lovely nectar—you're officially my favourite."],
	"bona": ["Cursed Marionette Idol Bona here~ Front-row seat just for you!", "Kyaaah! Stop~, my marionette strings will tangle!", "Noisy hecklers get cursed~ ...You're my number-one fan though!", "Ahhh... head pats feel amazing~ My doll heart is pounding!", "Wait, what's this?! Backstage gift!? Pinning it right on my outfit~"],
	"gilda": ["Gilda, Gilded Valkyrie Heretic. Forsaken by heaven, my spear remains unbroken!", "Kyaaah! Stop, my gilded wings are ticklish!", "Hush... I abandoned prayer, yet I'll believe in your words.", "Ahhh... mm, feels so warm... even heaven knew no touch this gentle.", "What is this, a gift for me? ...Hmph, I'll guard it well."],
	"sol": ["Sunforged Colossus Sol rebooted... registering you as my new master.", "Kyaaah! Please stop, touching my solar core plating runs hot!", "Silenced the noisy alarms. Near you, my core output calms down.", "Ahhh... mm, that feels nice... cooling and warming all at once.", "What is this pretty gem... I'll display it beside my solar core."],
	"vaelith_nova": ["Vaelith Nova, Supernova Starbreaker! Want to be blown past the stars?", "Kyaaah! Stop that, you'll make my star-core detonate!", "Quiet! I don't ONLY blow things up—I like stargazing quietly too!", "Ahhh... mm, feels good... my mind's going white like a supernova...", "Wait, what's this?! So cute... I'll be super careful not to scorch it!"],
	"wyrm": ["I am Wyrm of the Abyssal Frost... you are the first to thaw my runes.", "Please stop... ahhh, a dragon's horns are her most sensitive spot...!", "The noisy blizzard calmed... beside you is far warmer than I imagined.", "Ahhh... mm, feels lovely... my frost scales feel ready to melt.", "Oh, what is this? My dragon hoard just gained a new favourite treasure."],
	"yvar": ["Yvar, Frostpyre Runemage. Ice or flame—which trial do you prefer?", "Kyaaah! Stop that, you'll make me drop my grimoire!", "Too loud, I'm chanting... though with you watching, I lose focus.", "Ahhh... mm, feels good... my frost mana is burning hot...", "What's this... a lovely bookmark. Every page will remind me of you."],
	"dra": ["Rawr! Scaled Drake Brawler Dra here! Nobody beats me in a brawl!", "Kyaaah! Stop, you'll find out the scales on my sides are soft!", "Quit teasing~! My stomach growled from training! Gimme meat!", "Ahhh... chin scratches feel so good~ Making me purr like a hatchling!", "Whoa, what's this?! Snacks!? Love ya, Commander!"],
	"snuki": ["Kon-kon~ Snowtail Illusionist Snuki here! Did my snow mirage fool ya?", "Kyaaah! Stop~, don't grab my fluffy snow-tail!", "On noisy blizzard nights, you can wrap my fluffy tail round like a scarf~", "Ahhh... ears and tail feel amazing~ My illusions are popping right off!", "Ehehe, what's this? Even better than fried tofu—thank you!"],
	"liewom": ["Powawa~ Sporebloom Trickster Liewom here, wanna sniff my sweet spores?", "Kyaaah! Stop~, poking me puffs sleepy spores everywhere!", "Noisy bugs get put to sleep, while Commander gets energizing floral scent~", "Ahhh... patting my head-flower feels lovely~ Blooming wide open!", "Waa, what's this~! Refreshing as morning dew—thank you!"],
	"pixie": ["Kirarin~ Dewdrop Fairy Pixie here! Scrape your knee and I'll mend it quick!", "Kyaaah! Stop~, pinching fairy wings makes me wobble mid-air!", "Don't call me noisy~, your shoulder is my favourite perch in camp!", "Ahhh... fingertip pats feel wonderful~ Sprinkling happy fairy dust!", "Ooh, what's this!? Cute as a sugar cube—thank you so much!"],
	"sl_013": ["Prototype Sentinel Doll SL-013 online. ...Master authority transferred to you.", "Kyaaah! Please stop, tickling joint servos violates protocol!", "No noisy static detected... your heartbeat has a soothing rhythm.", "Ahhh... head sensor logging 'pleasant'... please continue patting.", "What is this ribbon... does it suit my plating? Happiness module active."],
}

const PET_STORY_REQ := [3, 6, 10]
const PET_STORY_TITLES := ["Off the Battlefield", "What I Used to Be", "A Promise Under Stars"]
const PET_STORY_REWARDS := [{"gems": 50}, {"gems": 80, "gold": 30000}, {"gems": 120, "celestial_gem": 1}]

## Bond episode lines for a tamed foe, built from her personality lines and title.
static func pet_story(id: String, ep: int) -> Array:
	var n := name_of(id)
	var title := title_of(id).to_lower()
	match ep:
		0:
			return [["nar", "%s lingers at the edge of camp, half in the firelight, half in the dark." % n],
				[id, pet_line(id, 1)],
				["commander", "You don't have to stand out there. There's room by the fire."],
				[id, "...Room. For a monster. You're strange, Commander."],
				[id, pet_line(id, 2)],
				["nar", "She sits down. A little closer than she meant to."]]
		1:
			return [[id, "Do you know why I fought you? Because the %s is all anyone ever let me be." % title],
				["commander", "And what do you want to be?"],
				[id, "...I don't know yet. Nobody ever asked."],
				["commander", "Then take your time. I'm not going anywhere."],
				[id, pet_line(id, 3)],
				["nar", "For the first time, %s doesn't look like she's waiting for a fight." % n]]
		_:
			return [["nar", "Late at night, the camp asleep. Two shadows under a sky full of stars."],
				[id, "I used to count the days until someone came to defeat me."],
				[id, "Now I count the days I get to spend beside you."],
				["commander", "Then let's make the count very, very long."],
				[id, pet_line(id, 4)],
				[id, "This is a promise, Commander. From %s — not the %s. Just me." % [n, title]]]

## Lobby lines for an enemy secretary: her bond lines once tamed, rival banter before.
const RIVAL_LINES := [
	"Don't get comfortable. I'm only here to study my enemy.",
	"You beat me once. That doesn't make me yours, Commander.",
	"Your lobby is... cosier than my lair. Annoyingly so.",
	"Poke me again and see what happens.",
	"I'll be watching every move you make. Every. Single. One.",
	"Hmph. Fine. I'll guard your castle. Today only.",
]

static func enemy_lobby_line(id: String, tamed: bool) -> String:
	if tamed:
		return pet_line(id, randi() % 4)
	return str(RIVAL_LINES[randi() % RIVAL_LINES.size()])

static func pet_line(id: String, slot: int) -> String:
	var l: Array = PET_LINES.get(id, ["...", "...", "...", "...", "..."])
	return str(l[clampi(slot, 0, l.size() - 1)])

static func pet_voice_cat(id: String, slot: int) -> String:
	var s := clampi(slot, 0, 4)
	if id == "hairly":
		return ["pet_0", "pet_1", "pet_2", "bond", "pet_4"][s]
	return ["greet", "tap", "talk", "bond", "thanks"][s]

static func pet_bond_next(lv: int) -> int:
	return 40 + lv * 30

const FORTUNES := [
	{"card": "THE STAR", "text": "Hope rises with the dawn. A small gift falls into your hands.", "give": {"gems": 40}},
	{"card": "THE SUN", "text": "Golden light on every road you walk today.", "give": {"gold": 15000}},
	{"card": "THE LOVERS", "text": "Someone close to you is thinking of you. Answer her.", "give": {"bouquet": 1, "sweet_cake": 1}},
	{"card": "THE CHARIOT", "text": "Victory favours the bold. March on without fear.", "give": {"energy": 30}},
	{"card": "THE HERMIT", "text": "Wisdom is found in quiet study.", "give": {"exp_potion": 3}},
	{"card": "WHEEL OF FORTUNE", "text": "The wheel turns. Luck is a summon away.", "give": {"summon_ticket": 1}},
	{"card": "THE MOON", "text": "Shadows hide treasures. Hunt in the dark corners.", "give": {"hunt_core": 10}},
]

# ------------------------------------------------------------------ Secretary Moments
## Once a day the lobby hero has a small personal moment (tap the heart near her).
const SECRETARY_MOMENTS := [
	{"lines": ["Commander! I made you lunch. Don't make that face — it's edible. ...Probably.", "Say 'aah'. I'm not leaving until you take one bite."],
		"opts": ["It's delicious!", "...Is this burnt?", "Let's eat together."], "give": {"energy": 20}},
	{"lines": ["Look what I found on the cathedral steps — a lucky coin! Shiny, isn't it?", "You keep it. Luck suits you better than me."],
		"opts": ["Then we'll share the luck.", "Thank you, really.", "Is this a bribe?"], "give": {"gold": 8000}},
	{"lines": ["These flowers bloomed this morning, so I picked one for your desk.", "...Don't read into it. It's just a flower. A pretty one."],
		"opts": ["It's beautiful. Like you.", "I'll keep it in water.", "Did you pick it for me specially?"], "give": {"bouquet": 1}},
	{"lines": ["I trained all night so I can protect you better today.", "...I'm fine. I'm not sleepy. Why are you looking at me like that?"],
		"opts": ["Go rest. That's an order.", "Thank you for working so hard.", "Let's train together next time."], "give": {"hero_exp": 3000}},
	{"lines": ["Someone left this letter on your desk. It smells like perfume. Hmph.", "...I didn't read it. Much."],
		"opts": ["Are you jealous?", "Read it with me.", "It's probably from the guild."], "give": {"gems": 30}},
	{"lines": ["Shh... I'm not asleep. I'm guarding your chair. With my eyes closed.", "...Five more minutes. Then I'll guard it with my eyes open."],
		"opts": ["Sleep. I'll guard you instead.", "*cover her with a blanket*", "Your hair's sticking up."], "give": {"energy": 10, "gold": 3000}},
	{"lines": ["It's raining. Do you want to just... stay in today? We could read.", "I picked a book. It's a romance. That's a coincidence."],
		"opts": ["I'd love that.", "What kind of romance?", "Coincidence, huh?"], "give": {"exp_potion": 2}},
]

# ------------------------------------------------------------------ Dates (Sakura Oath style)
## Each spot: 3 beats, each = [narration, hero line, [3 options]]. "{n}" = hero's first name.
## The option matching the hero's taste (DB.liking) scores best.
const DATE_PER_DAY := 2
const DATE_BOND := 3
const DATE_SPOTS := [
	{"key": "forest", "name": "Picnic in the Whispering Woods", "req": 0, "beats": [
		["You spread a blanket under the old oak. {n} sets down a basket that is suspiciously heavy.", "I made everything myself. ...Don't ask what the purple one is.",
			["I'll try the purple one first.", "Let's eat together, slowly.", "You cooked? I'm impressed."]],
		["A fox spirit creeps up and steals a sandwich. {n} laughs harder than you've ever heard.", "Did you see its face? It looked so proud!",
			["Let's share with it.", "I'll protect our lunch!", "Your laugh is cute."]],
		["The sun dips low. {n} leans against your shoulder, pretending to be sleepy.", "...Can we stay a little longer?",
			["As long as you want.", "Five more minutes. Then I carry you.", "I was hoping you'd ask."]]]},
	{"key": "pool", "name": "Afternoon at the Poolside Resort", "req": 60, "beats": [
		["Xylia's resort sparkles. {n} appears in a brand-new swimsuit and freezes when she sees you looking.", "D-don't stare! ...Is it weird?",
			["It suits you perfectly.", "Race you to the far end!", "I wasn't staring. Much."]],
		["{n} splashes you, then immediately regrets it as you splash back.", "That's cheating! You're way too strong!",
			["Truce! Shaved ice is on me.", "Never surrender!", "You started it~"]],
		["Floating side by side, you watch clouds drift past.", "That one looks like you. ...The grumpy part.",
			["And that one's you, smiling.", "I'm not grumpy!", "Let's float here all day."]]]},
	{"key": "onsen", "name": "Moonlit Onsen", "req": 48, "beats": [
		["Steam curls over the water. From the other side of the bamboo fence, {n}'s voice.", "C-Commander? Is that you over there?",
			["Just me. Relax.", "Want me to leave?", "The moon's beautiful tonight."]],
		["{n} tosses a small wooden bucket over the fence. It has a note: 'Warm milk. Drink it.'", "Did it land? Did I hit you? Sorry!",
			["Bullseye. Thank you.", "It hit my head. It's fine.", "You're sweet, you know that?"]],
		["Later, on the veranda in yukata, {n} sits a little closer than usual.", "...The onsen made me brave. Don't get used to it.",
			["I'll treasure it anyway.", "Then let's come back often.", "You look lovely in a yukata."]]]},
	{"key": "blackmarket", "name": "Night Market Stroll", "req": 72, "beats": [
		["Lanterns sway over Lulu's night market. {n} is drawn to a stall full of glittering trinkets.", "This hairpin... no, it's too expensive. Forget it.",
			["I'll buy it for you.", "Let's find something we both like.", "It would look great on you."]],
		["A fortune-telling booth. Hairly peers at you both and smirks.", "What did she say? Why are you blushing?!",
			["She said we're a good match.", "...It's a secret.", "Something about a long future."]],
		["Fireworks burst over the market. {n} grabs your sleeve without thinking.", "...I'm not scared. I just wanted to hold on.",
			["Then hold on.", "I've got you.", "I wanted to hold on too."]]]},
	{"key": "space", "name": "Starport Observation Deck", "req": 108, "beats": [
		["Through the great window, a sea of stars. Somewhere out there, Noctis blinks.", "It's waving at us. ...I think it approves.",
			["Wave back together?", "Approves of what, exactly?", "It's not as bright as you."]],
		["{n} points out constellations she invented on the spot.", "That one is 'The Commander Falling Asleep in Meetings'.",
			["Hey, that's slander!", "Show me yours next.", "Name one after us."]],
		["The starport hums. The two of you sit in comfortable silence.", "...I like quiet moments like this. With you.",
			["Me too.", "Let's make more of them.", "Thank you for coming."]]]},
	{"key": "bigtree", "name": "Canopy of Yggdrasil", "req": 126, "beats": [
		["Bridges of living wood sway between golden leaves. {n} holds the rope a little tighter.", "It's so high. ...Don't let go of my hand, okay?",
			["Never.", "I'll carry you if you want.", "The view's worth it."]],
		["You find a hollow full of glowing seeds. Each one hums a different note.", "If we plant one, maybe it'll grow into our own tree.",
			["Let's plant it together.", "We'll come back to check on it.", "What will we name it?"]],
		["At the crown, the new sun is setting. {n} turns to you, golden light on her face.", "Commander. Today was... the best day.",
			["Every day can be like this.", "I'll remember it forever.", "It's not over yet."]]]},
]
const DATE_RANKS := [["PERFECT DATE", 100, "#ffd479"], ["SWEET DATE", 70, "#ff8fb8"], ["NICE DATE", 0, "#9fd0ff"]]

## One-time bonus for the first PERFECT date with a hero at a spot.
const DATE_FIRST_PERFECT := {"gems": 100, "gold": 20000}
## Spot mood line + the partner's invitation (shown on the Date screen).
const DATE_SPOT_INFO := {
	"forest": ["A quiet picnic under the old oak. Bring an appetite.", "I packed a basket! ...You'll eat everything, right?"],
	"pool": ["Sun, water and shaved ice at Xylia's resort.", "The resort is open today. Want to... swim together?"],
	"onsen": ["Steam, moonlight and a bamboo fence between you.", "They say the onsen is lovely under the full moon..."],
	"blackmarket": ["Lanterns, trinkets and fireworks at Lulu's market.", "The night market is lit up tonight. Walk with me?"],
	"space": ["A sea of stars from the observation deck.", "Let's go watch the stars. Just the two of us."],
	"bigtree": ["Bridges of living wood high in Yggdrasil's crown.", "I found a path to the very top of the great tree!"],
}
## Answer style each personality enjoys (index = DB.liking()).
const DATE_STYLE := [["Gentle", "sincere, caring answers"], ["Playful", "bold, energetic answers"], ["Dreamy", "admiring, curious answers"]]

static func date_rank_index(rank_name: String) -> int:
	for i in DATE_RANKS.size():
		if DATE_RANKS[i][0] == rank_name:
			return i
	return 2

static func date_spot(key: String) -> Dictionary:
	for d in DATE_SPOTS:
		if d["key"] == key:
			return d
	return DATE_SPOTS[0]

# ------------------------------------------------------------------ Hero Trials
## Personal challenge per hero: she must be deployed AND survive. The boss is her own Mirror.
const TRIAL_TIERS := [
	{"name": "Trial I", "lv": 18, "star": 2, "give": {"gems": 60}, "shards": 10},
	{"name": "Trial II", "lv": 45, "star": 4, "give": {"gems": 120, "gold": 30000}, "shards": 15},
	{"name": "Trial III", "lv": 78, "star": 6, "give": {"gems": 200, "star_stone": 10}, "shards": 25},
]
const ELEM_BG := {"FIRE": "hell", "WATER": "aqua", "WIND": "forest", "EARTH": "dino", "LIGHT": "asgard", "DARK": "necro"}

static func trial_stage(id: String, tier: int) -> Dictionary:
	var t: Dictionary = TRIAL_TIERS[tier]
	var grp: String = ELEMENT_GROUP.get(element_of(id), "LIGHT")
	# foes whose element beats hers — a real test
	var strong: Array = []
	for e in ENEMIES.keys():
		if ELEMENT_BEATS.get(ELEMENT_GROUP.get(element_of(e), ""), "") == grp:
			strong.append(e)
	if strong.is_empty():
		strong = ENEMIES.keys()
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(id + str(tier))
	var units: Array = [{"id": id, "cell": Vector2i(1, 1), "level": int(t["lv"]) + 2, "boss": true, "star": int(t["star"]), "elite": true,
		"mirror": true, "variant": "mirror", "hp_mult": 2.2, "atk_mult": 1.1}]
	var cells := [Vector2i(0, 0), Vector2i(0, 2), Vector2i(2, 1), Vector2i(0, 1)]
	for i in 2 + tier:
		units.append({"id": strong[rng.randi() % strong.size()], "cell": cells[i], "level": int(t["lv"]), "boss": false, "star": int(t["star"]), "elite": tier >= 2})
	return {"name": "%s: %s" % [t["name"], name_of(id).split(" ")[0]], "enemies": units, "bg": ELEM_BG.get(grp, "battle"), "level": t["lv"]}

# ------------------------------------------------------------------ Private Room
## Invite a hero to a private space. Rooms unlock by your highest Bond with any hero.
const ROOM_VISITS := 5
const ROOMS := [
	{"key": "gameroom", "name": "Commander's Room", "bond": 1, "lines": [
		"So this is where you plan our battles? ...Wait, is that a game? Teach me!",
		"Your chair is comfier than mine. I'm keeping it. Forever.",
		"Look — the map on your screen is Euphoria! Did you draw all of it?"]},
	{"key": "room1", "name": "Cozy Bedroom", "bond": 3, "lines": [
		"It's so cozy here... the fire, the books. Can I stay a little longer?",
		"I brought tea. Sit with me by the fireplace?",
		"Your bed is surprisingly neat, Commander. Suspicious."]},
	{"key": "room2", "name": "Dragon Bedroom", "bond": 5, "lines": [
		"Dragons carved into the bed frame... Shina would never leave this room.",
		"The orb on the table glows brighter when you're near. Did you notice?",
		"Shh. Let's just listen to the fire for a while."]},
	{"key": "onsen", "name": "Moonlit Onsen", "bond": 7, "lines": [
		"The water is perfect... ahh, every battle just melts away.",
		"Don't splash! ...Okay. Maybe one splash.",
		"The moon looks closer from here. Stay with me a bit?"]},
	{"key": "shower", "name": "Bathhouse", "bond": 9, "lines": [
		"H-hey! Knock first! ...Fine. Hand me the towel. Eyes closed!",
		"The steam makes everything so warm. Wait outside, okay? ...Don't go far.",
		"If you're going to stand there, at least scrub my back. ...I'm joking! Mostly."]},
]

static func room_def(key: String) -> Dictionary:
	for r in ROOMS:
		if r["key"] == key:
			return r
	return ROOMS[0]

## Each hero has one favourite room (double Bond there).
static func fav_room(id: String) -> String:
	return ROOMS[absi(hash(id + "room")) % ROOMS.size()]["key"]

# ------------------------------------------------------------------ Starlight Rift (weekly roguelite climb)
const RIFT_MAPS := ["space", "alien", "abaddon", "blackhole", "dino", "bigtree", "necro", "galaxy", "dragonfire", "asgard", "outland", "ice", "apocalypse", "hell", "aqua", "forest"]
const RIFT_POOL := ["slime", "ex_nymph", "gumi_wolf", "slarkoi", "eroghost", "evy_blood_sage", "ygg_naar", "hairly", "svormentis", "ymir", "scomantis", "skelinch", "serpentia", "voodoo", "lizamorph", "octra", "amatera", "anthis", "cleara", "code_zero", "cow_girl", "graeae", "kurenai", "lamia", "lolth", "nagini", "nox", "octavia", "rin", "roza", "selene", "veyr_nok", "xaniyus", "gru", "aeko", "orbis_bunny", "tenchu", "undying", "vespera", "bona", "gilda", "sol", "vaelith_nova", "wyrm", "yvar", "dra", "snuki", "liewom", "pixie", "sl_013"]
const RIFT_VARIANTS := ["mirror", "hollow", "astral", "echo", "ashen", "frost", "dream", "jade"]
## Blessings: picked 1-of-3 after every win; they stack for the rest of the run.
const BLESSINGS := {
	"ember": {"name": "Ember Heart", "desc": "All allies ATK +8%", "rar": "R", "bonus": {"atk": 0.08}},
	"stone": {"name": "Stone Skin", "desc": "All allies DEF +12%", "rar": "R", "bonus": {"def": 0.12}},
	"bloom": {"name": "Vital Bloom", "desc": "All allies HP +12%", "rar": "R", "bonus": {"hp": 0.12}},
	"hymn": {"name": "Battle Hymn", "desc": "All allies ATK +6%, HP +6%", "rar": "SR", "bonus": {"atk": 0.06, "hp": 0.06}},
	"bulwark": {"name": "Bulwark", "desc": "All allies DEF +10%, HP +10%", "rar": "SR", "bonus": {"def": 0.1, "hp": 0.1}},
	"glass": {"name": "Glass Cannon", "desc": "ATK +22%, but HP -8%", "rar": "SR", "bonus": {"atk": 0.22, "hp": -0.08}},
	"fire": {"name": "Solar Flare", "desc": "FIRE heroes ATK +20%", "rar": "SR", "elem": "FIRE", "bonus": {"atk": 0.2}},
	"water": {"name": "Tidal Blessing", "desc": "WATER/ICE heroes ATK +20%", "rar": "SR", "elem": "WATER", "bonus": {"atk": 0.2}},
	"wind": {"name": "Gale Blessing", "desc": "WIND/LIGHTNING heroes ATK +20%", "rar": "SR", "elem": "WIND", "bonus": {"atk": 0.2}},
	"earth": {"name": "Terra Blessing", "desc": "EARTH heroes ATK +20%", "rar": "SR", "elem": "EARTH", "bonus": {"atk": 0.2}},
	"light": {"name": "Halo Blessing", "desc": "LIGHT heroes ATK +20%", "rar": "SR", "elem": "LIGHT", "bonus": {"atk": 0.2}},
	"dark": {"name": "Umbral Blessing", "desc": "DARK/CHAOS heroes ATK +20%", "rar": "SR", "elem": "DARK", "bonus": {"atk": 0.2}},
	"star": {"name": "Starlight Crown", "desc": "All allies ATK, HP and DEF +10%", "rar": "SSR", "bonus": {"atk": 0.1, "hp": 0.1, "def": 0.1}},
	"oath": {"name": "Second Oath", "desc": "All allies HP +25%", "rar": "SSR", "bonus": {"hp": 0.25}},
	"nova": {"name": "Nova Core", "desc": "All allies ATK +18%", "rar": "SSR", "bonus": {"atk": 0.18}},
}
const RIFT_MILESTONES := [
	{"floor": 5, "give": {"gems": 150, "gold": 30000}}, {"floor": 10, "give": {"hunt_core": 30, "summon_ticket": 1}},
	{"floor": 15, "give": {"gems": 250, "rune_chest": 1}}, {"floor": 20, "give": {"hunt_core": 50, "summon_ticket": 2}},
	{"floor": 25, "give": {"gems": 400, "celestial_gem": 1}}, {"floor": 30, "give": {"hunt_core": 80, "summon_ticket": 3}},
	{"floor": 40, "give": {"gems": 600, "gear_chest": 2}}, {"floor": 50, "give": {"summon_ticket": 5, "oath_ring": 1}},
]

static func rift_floor(floor_no: int, week: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("rift%d_%d" % [week, floor_no])
	var lvl := mini(170, 8 + floor_no * 3 + maxi(0, floor_no - 30) * 2)
	var star := clampi(1 + floor_no / 6, 1, 6)
	var units: Array = []
	var used: Array = []
	var boss := floor_no % 5 == 0
	if boss:
		var hids: Array = HEROES.keys()
		var variant: String = RIFT_VARIANTS[rng.randi() % RIFT_VARIANTS.size()]
		units.append({"id": hids[rng.randi() % hids.size()], "cell": Vector2i(1, 1), "level": lvl + 2, "boss": true, "star": star, "elite": true,
			"mirror": true, "variant": variant, "hp_mult": 2.2 + floor_no * 0.03, "atk_mult": 1.0})
		used.append(Vector2i(1, 1))
	var count := mini(5, 2 + floor_no / 4) + (0 if boss else 0)
	while units.size() < count:
		var cell := Vector2i(rng.randi_range(0, 2), rng.randi_range(0, 2))
		if used.has(cell):
			continue
		used.append(cell)
		units.append({"id": RIFT_POOL[rng.randi() % RIFT_POOL.size()], "cell": cell, "level": lvl, "boss": false, "star": star, "elite": floor_no >= 15})
	return {"floor": floor_no, "bg": RIFT_MAPS[(floor_no - 1) / 5 % RIFT_MAPS.size()], "enemies": units, "boss": boss, "level": lvl}

# ------------------------------------------------------------------ Boss Hunt
## Hunting grounds on the new star maps. Each target has 4 difficulties; 3 hunts per day (losses refunded).
const HUNT_TRIES := 3
const HUNT_DIFFS := ["NORMAL", "HARD", "NIGHTMARE", "ABYSS"]
const HUNT_LEVELS := [30, 52, 74, 96]
const HUNTS := [
	{"id": "behemoth", "name": "Starport Behemoth", "boss": "slarkoi", "bg": "space", "minions": ["slime", "gumi_wolf"], "focus": "gear", "hp_k": 0.7,
		"desc": "A colossal beast that feeds on engine light. Drops equipment — SSR gear on higher difficulties."},
	{"id": "spore", "name": "Spore Queen of Mycelia", "boss": "ex_nymph", "bg": "alien", "minions": ["slime", "ex_nymph"], "focus": "rune", "hp_k": 2.0, "atk_k": 1.5,
		"desc": "Her petals are crystallised runes. Drops runes of higher tiers."},
	{"id": "wraith", "name": "Singularity Wraith", "boss": "eroghost", "bg": "blackhole", "minions": ["evy_blood_sage", "eroghost"], "focus": "shard", "hp_k": 1.0,
		"desc": "Woven from swallowed starlight. Drops hero shards for Star Up & Awakening."},
	{"id": "cinder", "name": "Cinder Witch of Dragonbone", "boss": "evy_blood_sage", "bg": "dragonfire", "minions": ["gumi_wolf", "eroghost"], "focus": "stone", "hp_k": 1.9, "atk_k": 1.4,
		"desc": "She brews fire inside a dead dragon's ribs. Drops Evo Crystals (for Star Up, Evolution and Limit Break)."},
	{"id": "leviathan", "name": "Outland Leviathan", "boss": "slime", "bg": "outland", "minions": ["ex_nymph", "slarkoi"], "focus": "core", "hp_k": 1.1, "atk_k": 1.2,
		"desc": "Drifts between the floating isles, swallowing crystals. Drops extra Hunt Cores."},
	{"id": "canopy", "name": "Canopy Nine-Tail", "boss": "gumi_wolf", "bg": "bigtree", "minions": ["ex_nymph", "slarkoi"], "focus": "gold", "hp_k": 1.5, "atk_k": 1.3,
		"desc": "Guardian fox of Yggdrasil's canopy. Drops huge Gold, Hero EXP and EXP Potions."},
]
const HUNT_SHOP := [
	{"id": "hs_ssr_weapon", "name": "SSR Weapon", "price": 260, "give": {"gear:weapon:SSR": 1}, "limit": 2},
	{"id": "hs_ssr_armor", "name": "SSR Armor", "price": 260, "give": {"gear:armor:SSR": 1}, "limit": 2},
	{"id": "hs_ssr_acc", "name": "SSR Accessory", "price": 260, "give": {"gear:accessory:SSR": 1}, "limit": 2},
	{"id": "hs_rune3", "name": "Grand Rune Chest", "price": 150, "give": {"rune_chest": 1}, "limit": 4},
	{"id": "hs_cgem", "name": "Celestial Gem", "price": 180, "give": {"celestial_gem": 1}, "limit": 3},
	{"id": "hs_ticket", "name": "Summon Ticket", "price": 120, "give": {"summon_ticket": 1}, "limit": 5},
	{"id": "hs_exp", "name": "EXP Potion x5", "price": 40, "give": {"exp_potion": 5}, "limit": 10},
]

static func hunt_def(id: String) -> Dictionary:
	for h in HUNTS:
		if h["id"] == id:
			return h
	return HUNTS[0]

## Element that beats the hunt target (same rule as the World Boss).
static func hunt_weak(id: String) -> String:
	var grp: String = ELEMENT_GROUP.get(element_of(hunt_def(id)["boss"]), "LIGHT")
	for k in ELEMENT_BEATS.keys():
		if ELEMENT_BEATS[k] == grp:
			return k
	return "LIGHT"

static func hunt_stage(id: String, diff: int) -> Dictionary:
	var h := hunt_def(id)
	var lvl: int = HUNT_LEVELS[diff]
	var units: Array = [{"id": h["boss"], "cell": Vector2i(1, 1), "level": lvl + 3, "boss": true, "star": 2 + diff, "elite": true, "mirror": true, "variant": "astral",
		"hp_mult": (5.0 + diff * 0.8) * float(h.get("hp_k", 1.0)), "atk_mult": 1.15 * float(h.get("atk_k", 1.0))}]
	var cells := [Vector2i(0, 0), Vector2i(0, 2), Vector2i(2, 0), Vector2i(2, 2)]
	for i in diff + 1:
		units.append({"id": h["minions"][i % 2], "cell": cells[i], "level": lvl, "boss": false, "star": 1 + diff, "elite": diff >= 2})
	var rewards := {"hunt_core": 12 + diff * 10, "gold": 6000 + diff * 9000}
	match str(h["focus"]):
		"gold":
			rewards["gold"] = int(rewards["gold"]) * 3
			rewards["hero_exp"] = 5000 + diff * 7000
			rewards["exp_potion"] = 2 + diff * 2
	return {"name": "%s  •  %s" % [h["name"], HUNT_DIFFS[diff]], "level": lvl, "bg": h["bg"], "enemies": units, "rewards": rewards,
		"first_gems": 80 * (diff + 1), "mod": {"elem": hunt_weak(id), "atk": 0.3, "name": "Hunter's Instinct: %s units +30%% ATK" % hunt_weak(id)}}

# ------------------------------------------------------------------ Story Links
## Heroes bound by the story fight better together. Active when every member is deployed.
const LINKS := [
	# ---- 7 December 2026 heroes
	{"id": "void_dawn", "name": "Void & Dawn", "heroes": ["zara", "helia"], "bonus": {"atk": 0.10, "hp": 0.06}, "line": "Where cosmic midnight meets the first ray of morning."},
	{"id": "twin_aegis", "name": "Bastions of Heaven & Iron", "heroes": ["bellona", "stella", "maxima"], "bonus": {"def": 0.12, "hp": 0.08}, "line": "Three greatshields side by side — nothing breaches this wall."},
	{"id": "abyss_diva", "name": "Tidal Encore", "heroes": ["sirenna", "miyu"], "bonus": {"atk": 0.08, "hp": 0.06}, "line": "An abyssal aria and a starlight idol chorus."},
	{"id": "fallen_sin", "name": "Crimson & Fallen Wings", "heroes": ["asmodea", "azazela"], "bonus": {"atk": 0.08}, "line": "One tempts, one reaps. Neither obeys heaven."},
	{"id": "rose_star", "name": "Rose & Starlight", "heroes": ["cassia", "lumina"], "bonus": {"atk": 0.08}, "line": "A rapier's grace and a greatsword's flash."},
	{"id": "frost_runes", "name": "Snowblossom Sisters", "heroes": ["mashiro", "noel"], "bonus": {"atk": 0.08, "def": 0.06}, "line": "Quiet frost petals and sparkling winter runes."},
	{"id": "shadow_lotus", "name": "Silent Blades", "heroes": ["ru", "osuri"], "bonus": {"atk": 0.08}, "line": "Two shadows behind the Commander — one giggles, one bows."},
	{"id": "dream_mirror", "name": "Mirage & Reflection", "heroes": ["yume", "mona"], "bonus": {"atk": 0.08, "hp": 0.06}, "line": "Dreams on the water, stars in the glass."},
	{"id": "night_hunters", "name": "Eclipse & Duskwing", "heroes": ["lunar", "sora"], "bonus": {"atk": 0.08}, "line": "Crescent steel below, violet lightning above."},
	{"id": "gun_sniper", "name": "Crosswind Marksmen", "heroes": ["kazumi", "scarlet"], "bonus": {"atk": 0.08}, "line": "One charges on the gale, one covers from a mile away."},
	# ---- 19 November 2026 heroes
	{"id": "jade", "name": "Jade Twin Flames", "heroes": ["kyra", "tora"], "bonus": {"atk": 0.08}, "line": "One crouches, one kicks. Both glow green."},
	{"id": "sparring", "name": "Sparring Partners", "heroes": ["toka", "sharas"], "bonus": {"atk": 0.06, "hp": 0.06}, "line": "Gloves and chainsaws. The gym will never recover."},
	{"id": "clinic", "name": "Field Clinic", "heroes": ["fuji", "yumi"], "bonus": {"def": 0.08, "hp": 0.06}, "line": "One bandages, one guards the door with a hammer."},
	{"id": "spotlight", "name": "Spotlight Rivals", "heroes": ["vila", "tsundae"], "bonus": {"atk": 0.08}, "line": "It's NOT a rivalry. ...It's a rivalry."},
	{"id": "starbow", "name": "Starbow & Seraph", "heroes": ["aura", "seraph"], "bonus": {"atk": 0.06, "def": 0.06}, "line": "Rings of light and a thousand watching eyes."},
	{"id": "halo", "name": "Halo & Veil", "heroes": ["seraph", "morana"], "bonus": {"hp": 0.06, "atk": 0.06}, "line": "One prays to heaven, one argues with it."},
	{"id": "foxflame", "name": "Foxfire & Lava", "heroes": ["tamo", "gala"], "bonus": {"atk": 0.08}, "line": "Two queens, one bonfire, zero patience."},
	{"id": "cats", "name": "Mischief & Machines", "heroes": ["luby", "micca"], "bonus": {"atk": 0.08}, "line": "One steals snacks, one steals boxes."},
	{"id": "wings", "name": "Wings of Dawn", "heroes": ["angela", "furu"], "bonus": {"def": 0.08, "hp": 0.06}, "line": "Heaven's sword and heaven's prayer."},
	{"id": "phoenix", "name": "Phoenix & Dragon", "heroes": ["kara", "shina"], "bonus": {"atk": 0.08}, "line": "Two flames, one sky."},
	{"id": "blades", "name": "Blade Sisters", "heroes": ["mei", "kali"], "bonus": {"atk": 0.08}, "line": "A hundred blades and one red moon."},
	{"id": "coins", "name": "Counting House", "heroes": ["ninger", "rumi"], "bonus": {"hp": 0.08}, "line": "Every coin accounted for."},
	{"id": "engine", "name": "Engine Hearts", "heroes": ["spimei", "xylia"], "bonus": {"atk": 0.06, "def": 0.06}, "line": "Blueprints with wings."},
	{"id": "dragon", "name": "Dragon Sisters", "heroes": ["shina", "zennyo"], "bonus": {"atk": 0.08}, "line": "Dragons stick together."},
	{"id": "shield", "name": "Shield & Prayer", "heroes": ["fidelia", "furu"], "bonus": {"def": 0.10}, "line": "One guards the body, one guards the soul."},
	{"id": "frost", "name": "Frost & Snow", "heroes": ["valeria", "schylua"], "bonus": {"hp": 0.08}, "line": "A scarf long enough for two."},
	{"id": "freed", "name": "The Freed Blades", "heroes": ["kali", "abadonia"], "bonus": {"atk": 0.08}, "line": "Freed from the Second Eclipse, side by side."},
	{"id": "time", "name": "Keepers of Time", "heroes": ["mora", "lucidria"], "bonus": {"hp": 0.08}, "line": "Old ruins, older clocks."},
	{"id": "empress", "name": "Empress of the Abyss", "heroes": ["eropatra", "cthollia"], "bonus": {"atk": 0.08}, "line": "Gold above, the deep below."},
	{"id": "tide", "name": "Tide Sisters", "heroes": ["scylla", "aqua"], "bonus": {"hp": 0.08}, "line": "The sea sounds louder in the rain."},
	{"id": "mischief", "name": "Mischief Makers", "heroes": ["micca", "vexira"], "bonus": {"atk": 0.08}, "line": "One steals treats, one steals hearts."},
	{"id": "lantern", "name": "Lantern Wishes", "heroes": ["furu", "rumi"], "bonus": {"def": 0.08}, "line": "One lantern for every wish."},
	{"id": "dance", "name": "Starlight Dancers", "heroes": ["glytta", "lumeira"], "bonus": {"atk": 0.06, "hp": 0.06}, "line": "Butterflies and festival steps."},
	{"id": "architect", "name": "Architect & Oracle", "heroes": ["xylia", "gemora"], "bonus": {"def": 0.08}, "line": "Blueprints checked by star maps."},
	{"id": "thunder", "name": "Hunt & Thunder", "heroes": ["atalanta", "siv"], "bonus": {"atk": 0.08}, "line": "Race you to the next storm!"},
	{"id": "blaze", "name": "Blaze Brigade", "heroes": ["rubby", "shina"], "bonus": {"atk": 0.06}, "line": "Fireworks and dragonfire."},
	{"id": "wander", "name": "Wanderer & Sage", "heroes": ["sven", "hyeonxa"], "bonus": {"hp": 0.08}, "line": "Quiet roads and quieter tea."},
	{"id": "warm", "name": "Warm Hearts", "heroes": ["eurnipha", "cthollia"], "bonus": {"hp": 0.08}, "line": "Saved from the Hollow Star together."},
	{"id": "faces", "name": "Faces Only", "heroes": ["scylla", "angela", "mei"], "bonus": {"atk": 0.05, "hp": 0.05, "def": 0.05}, "line": "No masks, no verdicts, no perfect records."},
	{"id": "dawn", "name": "Good Morning", "heroes": ["lumeira", "kara", "gemora"], "bonus": {"atk": 0.05, "hp": 0.05, "def": 0.05}, "line": "A nap, a cup of tea and a small warm star."},
	{"id": "thaw", "name": "After the Thaw", "heroes": ["valeria", "rubby", "aqua"], "bonus": {"atk": 0.05, "hp": 0.05, "def": 0.05}, "line": "Ice, fireworks and rain — the recipe for spring."},
	{"id": "lastlight", "name": "The Last Light", "heroes": ["shina", "fidelia", "mora"], "bonus": {"atk": 0.06, "hp": 0.06, "def": 0.06}, "line": "Today, tomorrow, and every tomorrow after that."},
]

static func links_of(id: String) -> Array:
	return LINKS.filter(func(l): return (l["heroes"] as Array).has(id))

static func link_bonus_text(l: Dictionary) -> String:
	var parts: Array = []
	for k in ["atk", "hp", "def"]:
		if l["bonus"].has(k):
			parts.append("%s +%d%%" % [k.to_upper(), roundi(float(l["bonus"][k]) * 100)])
	return ", ".join(parts)

# ------------------------------------------------------------------ Commander Tactics
## One tactic is equipped before battle and fires automatically when its trigger happens.
const TACTICS := [
	{"id": "rally", "name": "Rally Cry", "req": 3, "trigger": "Start of Round 2", "icon": "icon_skill_ultimate"},
	{"id": "mend", "name": "Field Medic", "req": 6, "trigger": "Start of Round 3", "icon": "icon_heart"},
	{"id": "barrage", "name": "Opening Barrage", "req": 10, "trigger": "Start of Round 1", "icon": "icon_combat_target"},
	{"id": "aegis", "name": "Aegis Protocol", "req": 14, "trigger": "An ally drops below 40% HP", "icon": "icon_equipment"},
	{"id": "second_wind", "name": "Second Wind", "req": 20, "trigger": "The first ally falls", "icon": "icon_awakening"},
]
const TACTIC_MAX_LV := 5

static func tactic_def(id: String) -> Dictionary:
	for t in TACTICS:
		if t["id"] == id:
			return t
	return {}

## Effect strength for a tactic at a level.
static func tactic_value(id: String, lv: int) -> float:
	match id:
		"rally": return 0.15 + 0.05 * lv          # team ATK +
		"mend": return 0.15 + 0.05 * lv           # heal % max HP
		"barrage": return 0.6 + 0.2 * lv          # x average ally ATK to every enemy
		"aegis": return 0.15 + 0.05 * lv          # shield % max HP
		"second_wind": return 0.2 + 0.06 * lv     # revive HP %
	return 0.0

static func tactic_desc(id: String, lv: int) -> String:
	var v := tactic_value(id, lv)
	match id:
		"rally": return "All allies gain +%d%% ATK for 2 rounds." % roundi(v * 100)
		"mend": return "Heals all allies for %d%% Max HP and cleanses their debuffs." % roundi(v * 100)
		"barrage": return "Artillery strikes every enemy for %d%% of your team's average ATK." % roundi(v * 100)
		"aegis": return "Shields all allies for %d%% of their Max HP (once)." % roundi(v * 100)
		"second_wind": return "Revives the fallen ally with %d%% HP (once)." % roundi(v * 100)
	return ""

static func tactic_cost(lv: int) -> int:
	return 15000 * lv * lv

# ------------------------------------------------------------------ Seasonal festivals (by calendar month)
const FESTIVALS := {
	1: {"name": "New Dawn Festival", "fx": "firefly", "color": "#ffd479", "bg": "asgard", "featured": ["mora", "lucidria"],
		"lines": [["mora", "A new year, Commander. The clocks are ticking forward — together with you."], ["lucidria", "...I made a wish at the shrine. No, I won't tell you what it was."]]},
	2: {"name": "Sweetheart Festival", "fx": "heart", "color": "#ff8fb8", "bg": "lobby", "featured": ["vexira", "eurnipha"],
		"lines": [["vexira", "Ara~ chocolate for me? Or... shall I be the gift?"], ["eurnipha", "I made you something. It's warm. Like a hug you can eat."]]},
	3: {"name": "Sakura Bloom", "fx": "petal", "color": "#ffc4dc", "bg": "forest", "featured": ["lumeira", "glytta"],
		"lines": [["lumeira", "The petals are dancing with the butterflies~ Let's nap under the trees."], ["glytta", "Flower viewing party! I'll dance, you clap. Deal?"]]},
	4: {"name": "Sakura Bloom", "fx": "petal", "color": "#ffc4dc", "bg": "forest", "featured": ["lumeira", "glytta"],
		"lines": [["lumeira", "The petals are dancing with the butterflies~ Let's nap under the trees."], ["glytta", "Flower viewing party! I'll dance, you clap. Deal?"]]},
	5: {"name": "Rainbell Season", "fx": "rain", "color": "#a8d8ff", "bg": "aqua", "featured": ["aqua", "scylla"],
		"lines": [["aqua", "Rain is the sky's tea party. Share my umbrella, Commander?"], ["scylla", "...The sea sounds louder in the rain. I like it. And you."]]},
	6: {"name": "Rainbell Season", "fx": "rain", "color": "#a8d8ff", "bg": "aqua", "featured": ["aqua", "scylla"],
		"lines": [["aqua", "Rain is the sky's tea party. Share my umbrella, Commander?"], ["scylla", "...The sea sounds louder in the rain. I like it. And you."]]},
	7: {"name": "Summer Splash", "fx": "firefly", "color": "#9ff5ff", "bg": "pool", "featured": ["atalanta", "rubby"],
		"lines": [["atalanta", "Race you to the water! Loser buys shaved ice!"], ["rubby", "Summer fireworks are my specialty~ Stand back. Further. FURTHER."]]},
	8: {"name": "Summer Fireworks", "fx": "firefly", "color": "#ffb86b", "bg": "pool", "featured": ["atalanta", "rubby"],
		"lines": [["rubby", "Look up, Commander! That one's shaped like you!"], ["atalanta", "I'll catch every falling spark. ...For you."]]},
	9: {"name": "Tsukimi Moon Festival", "fx": "firefly", "color": "#e6e9ff", "bg": "ice", "featured": ["gemora", "cthollia"],
		"lines": [["gemora", "Lunar brightness at maximum. Recommended activity: moon-viewing with the Commander."], ["cthollia", "The moon pulls the tide... and something pulls me toward you."]]},
	10: {"name": "Moonlit Masquerade", "fx": "leaf", "color": "#ff9a4a", "bg": "hell", "featured": ["hyeonxa", "micca"],
		"lines": [["micca", "Trick or treat! ...I already took the treat. Hehe."], ["hyeonxa", "My birthday and a masquerade on the same night. Don't spoil it, Commander."]]},
	11: {"name": "Harvest Lantern Festival", "fx": "lantern", "color": "#ffb05c", "bg": "forest", "featured": ["furu", "rumi"],
		"lines": [["furu", "We release one lantern for every wish. I wrote mine for you, Commander."], ["rumi", "Lantern stalls, mochi stalls, fortune stalls! ...Lend me some gold?"]]},
	12: {"name": "Starfall Winter Festival", "fx": "snow", "color": "#ffffff", "bg": "ice", "featured": ["valeria", "schylua"],
		"lines": [["valeria", "Snow, cocoa, and you. This is the winter I always wanted."], ["schylua", "...I knitted a scarf. It's long enough for two. Don't make it weird."]]},
}
const FEST_DAILY_CAP := 400       # Lantern Charms from battles per day
const FEST_SHOP := [
	{"id": "fs_ticket", "name": "Summon Ticket", "price": 120, "give": {"summon_ticket": 1}, "limit": 6},
	{"id": "fs_gems", "name": "100 Gems", "price": 60, "give": {"gems": 100}, "limit": 6},
	{"id": "fs_shard0", "name": "Featured Shard x10", "price": 100, "give": {"shard:@0": 10}, "limit": 6},
	{"id": "fs_shard1", "name": "Featured Shard x10", "price": 100, "give": {"shard:@1": 10}, "limit": 6},
	{"id": "fs_cgem", "name": "Celestial Gem", "price": 150, "give": {"celestial_gem": 1}, "limit": 2},
	{"id": "fs_cake", "name": "Sweet Cake x2", "price": 40, "give": {"sweet_cake": 2}, "limit": 5},
	{"id": "fs_bouquet", "name": "Bouquet x2", "price": 40, "give": {"bouquet": 2}, "limit": 5},
	{"id": "fs_gear", "name": "Gear Chest", "price": 80, "give": {"gear_chest": 1}, "limit": 3},
	{"id": "fs_energy", "name": "Energy Flask", "price": 30, "give": {"energy_potion": 1}, "limit": 10},
]

# ------------------------------------------------------------------ World Boss (weekly)
const WORLD_BOSSES := [
	{"id": "gumi_wolf", "name": "Astral Nine-Tail", "bg": "hell"},
	{"id": "slarkoi", "name": "Crypt Behemoth", "bg": "battle"},
	{"id": "slime", "name": "Gelatinous Overlord", "bg": "aqua"},
	{"id": "ex_nymph", "name": "Corrupted Forest Queen", "bg": "forest"},
	{"id": "ygg_naar", "name": "Eye of the Primordial", "bg": "galaxy"},
	{"id": "ymir", "name": "Ymir, Bone Throne Colossus", "bg": "necro"},
	{"id": "svormentis", "name": "Svormentis, the Devouring Maw", "bg": "outland"},
	# 15 Nov foes. Order matters: week % size picks the boss, and this order keeps the week of the
	# update (week 2967 -> index 8) on Serpentia, so nobody's weekly progress jumps to another boss.
	{"id": "lolth", "name": "Lolth, Broodmother of Whispers", "bg": "necro"},
	{"id": "serpentia", "name": "Serpentia, Flame-Scale Lamia", "bg": "dragonfire"},
	{"id": "code_zero", "name": "Code Zero, Skull Worm Colossus", "bg": "space"},
	{"id": "octavia", "name": "Octavia-Vex, Tide of a Thousand Arms", "bg": "aqua"},
]
const WB_TRIES := 3
## Weekly cumulative damage milestones.
const WB_MILESTONES := [
	{"dmg": 30000, "give": {"gold": 20000, "exp_potion": 2}},
	{"dmg": 100000, "give": {"gems": 100, "gear_chest": 1}},
	{"dmg": 250000, "give": {"summon_ticket": 1, "gold": 40000}},
	{"dmg": 600000, "give": {"gems": 200, "rune_chest": 1}},
	{"dmg": 1200000, "give": {"summon_ticket": 2, "celestial_gem": 1}},
	{"dmg": 2500000, "give": {"gems": 300, "gear_chest": 2}},
	{"dmg": 5000000, "give": {"summon_ticket": 3, "gems": 500}},
]
## Weekly ranking rewards (rank <= key).
const WB_RANK_REWARDS := [[1, {"gems": 600, "summon_ticket": 3}], [3, {"gems": 400, "summon_ticket": 2}], [10, {"gems": 250, "summon_ticket": 1}], [9999, {"gems": 100}]]

static func world_boss(week: int) -> Dictionary:
	var b: Dictionary = WORLD_BOSSES[posmod(week, WORLD_BOSSES.size())].duplicate()
	var grp: String = ELEMENT_GROUP.get(element_of(b["id"]), "LIGHT")
	var weak := "LIGHT"
	for k in ELEMENT_BEATS.keys():
		if ELEMENT_BEATS[k] == grp:
			weak = k
	b["weak"] = weak
	b["mod"] = {"elem": weak, "atk": 0.3, "name": "Weakness: %s heroes +30%% ATK" % weak}
	return b

static func wb_rank_reward(rank: int) -> Dictionary:
	for r in WB_RANK_REWARDS:
		if rank <= int(r[0]):
			return r[1]
	return {}

static func raid_max_hp(lv: int) -> int:
	return 120000 * lv + 60000 * lv * lv

## Training Ground: one unkillable sparring partner per element group ({elem, id}), in ELEMENT order.
static func training_dummies() -> Array:
	var out: Array = []
	for g in ["FIRE", "WATER", "WIND", "EARTH", "LIGHT", "DARK"]:
		for id in ENEMIES.keys():
			if str(ELEMENT_GROUP.get(element_of(id), element_of(id))) == g:
				out.append({"elem": g, "id": id})
				break
	return out

static func training_dummy(elem: String) -> String:
	for d in training_dummies():
		if d["elem"] == elem:
			return d["id"]
	return str(training_dummies()[0]["id"])

static func raid_boss(lv: int) -> Array:
	return [{"id": "ygg_naar", "cell": Vector2i(1, 1), "level": 6 + lv * 7, "boss": true, "raid": true}]

static var _tex_cache: Dictionary = {}
static var _json: Dictionary = {}

# ----------------------------------------------------------------- textures

static func tex(path: String) -> Texture2D:
	if path == "":
		return null
	if _tex_cache.has(path):
		return _tex_cache[path]
	if waiting(path):
		# deferred web art that has not been downloaded yet: show a stand-in (not cached under this path)
		_want(path)
		return _stand_in_tex(path)
	var t: Texture2D = null
	if ResourceLoader.exists(path):
		t = load(path) as Texture2D
	_tex_cache[path] = t
	return t

# ----------------------------------------------------------------- deferred web art (game/core/art_pack.gd)
# The web build leaves evolution art out of the first download (tools/make_art_packs.py). Those paths are
# listed in data/deferred_art.json and count as existing; until their pack is loaded tex() shows a stand-in.

static var _deferred: Dictionary = {}
static var _deferred_read := false

static func deferred_files() -> Dictionary:
	if not _deferred_read:
		_deferred_read = true
		if FileAccess.file_exists("res://data/deferred_art.json"):
			var m: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/deferred_art.json"))
			if m is Dictionary:
				for i in (m["packs"] as Array).size():
					for f in m["packs"][i]["files"]:
						_deferred[str(f)] = i
	return _deferred

## ResourceLoader.exists, but deferred art that is still downloading counts as present.
static func has_res(path: String) -> bool:
	return ResourceLoader.exists(path) or deferred_files().has(path)

## True for deferred art whose pack has not arrived yet.
static func waiting(path: String) -> bool:
	if not deferred_files().has(path):
		return false
	# test switch: FAKE_DEFERRED=<seconds> pretends the packs are still downloading (shot_runner checks)
	if _fake_ms < 0:   # counted from the first art request, like a real download that starts at boot
		_fake_ms = Time.get_ticks_msec() + int(float(OS.get_environment("FAKE_DEFERRED")) * 1000.0) if OS.get_environment("FAKE_DEFERRED") != "" else 0
	if _fake_ms > 0 and Time.get_ticks_msec() < _fake_ms:
		return true
	return not ResourceLoader.exists(path)
static var _fake_ms := -1

## Small preview of deferred base art (tools/make_art_packs.py writes art/_lo/<original path>, compiled into the
## main pck). Shown only while the full-size art downloads; the real art replaces it, nothing is downgraded.
const LO_DIR := "res://art/_lo/"

## What to show in place of art that is still downloading: its small preview (art/_lo), else the Lv1 form
## (same folder, <name>_char_stage1 / _sprite_stage1). The Lv1 form may itself be downloading (tex() then
## shows that one's preview).
static func stand_in(path: String) -> String:
	var lo := LO_DIR + path.trim_prefix("res://")
	if ResourceLoader.exists(lo):
		return lo
	var dir := path.get_base_dir()
	var m := RegEx.create_from_string("^(.*_(char|sprite))_(evo\\d+|stage[2-9])").search(path.get_file())
	if m:
		var p := "%s/%s_stage1.png" % [dir, m.get_string(1)]
		if has_res(p):
			return p
	for f in DirAccess.get_files_at(dir):
		var q := "%s/%s" % [dir, f.trim_suffix(".import").trim_suffix(".remap")]
		# heroes name their first form *_stage1, enemies *_1 (e.g. lizamorph_sprite_1.png)
		if q != path and (q.contains("stage1") or q.ends_with("_sprite_1.png") or q.ends_with("_char_1.png")) and has_res(q):
			return q
	return ""

## Stand-in texture for `path`. A preview is wrapped so it reports the real art's resource_path: face crops,
## rigs and depth maps (all keyed by path, in 0..1 units) then frame it exactly like the full-size art.
static var _stand_cache: Dictionary = {}
static func _stand_in_tex(path: String) -> Texture2D:
	if _stand_cache.has(path):
		return _stand_cache[path]
	var sp := stand_in(path)
	if sp == "" or sp == path:
		return null
	var t := tex(sp)
	if t != null and sp.begins_with(LO_DIR):
		var at := AtlasTexture.new()
		at.atlas = t
		at.region = Rect2(Vector2.ZERO, t.get_size())
		at.set_path_cache(path)   # not registered in the resource cache: load(path) still gets the real file
		t = at
	_stand_cache[path] = t
	return t

## Ask the downloader (core/art_pack.gd) to fetch this file's pack next. Once per path.
static var _wanted: Dictionary = {}
static func _want(path: String) -> void:
	if _wanted.has(path):
		return
	_wanted[path] = true
	var ml := Engine.get_main_loop() as SceneTree
	var g: Node = ml.root.get_node_or_null("Game") if ml else null
	var ap: Variant = g.get("art_pack") if g else null
	if ap is Node and is_instance_valid(ap) and (ap as Node).has_method("want"):
		(ap as Node).call("want", path)

## A pack arrived: forget the stand-ins so the real art is used from now on.
static func deferred_loaded(files: Array) -> void:
	for f in files:
		_tex_cache.erase(str(f))
		_stand_cache.erase(str(f))
		_wanted.erase(str(f))
		bust_forget(str(f))
	# face / bust crops were cut from the stand-in: cut them again from the real art
	for k in _tex_cache.keys():
		if str(k).begins_with("face:") or str(k).begins_with("bust:"):
			_tex_cache.erase(k)

static func icon(name: String) -> Texture2D:
	return tex("res://art/icons/%s.png" % name)

## 2.5D live rigs: art path → depth map + pivots (UV space) for game/ui/live25d.gdshader.
## Built from the artist's pivot sheet (Karakter Euphoria Online/hero/Glytta/glytta_char_evo2_3d.png).
const GLYTTA_EVO2_RIG := {
	"depth": "res://art/characters/heroes/glytta/char/glytta_char_evo2_depth.png",
	"head_c": Vector2(0.46, 0.30), "head_r": Vector2(0.11, 0.095), "neck": Vector2(0.48, 0.378),
	"chest": Vector2(0.49, 0.46), "eye": Vector2(0.473, 0.309), "eye_size": Vector2(0.021, 0.0098),
	"mouth": Vector2(0.502, 0.3496), "mouth_size": Vector2(0.02, 0.012),
	"halo": Vector4(0.482, 0.15, 0.115, 0.03), "big_eye": Vector3(0.893, 0.569, 0.055), "small_eye": Vector3(0.149, 0.7375, 0.02),
	"glow_color": Color(0.45, 0.85, 1.0), "rim_color": Color(0.75, 0.9, 1.0),
}
const LIVE_RIGS := {
	"res://art/characters/heroes/glytta/char/glytta_char_evo2.png": GLYTTA_EVO2_RIG,
	"res://art/characters/heroes/glytta/char/glytta_char_evo2_a.png": GLYTTA_EVO2_RIG,
}

## Pivot rigs for enemy illustrations (game/ui/char_rig.gd + char_rig.gdshader), UV space of the art.
## eyes: [[corner x, y, other corner x, y, upper-lid y, lower-lid y], second eye] ([] = hidden eye)
## bones: [pivot x, y, tip x, y, width, swing rad, speed, phase] • floats: [x, y, radius, bob] • glows: [x, y, radius]
const ENEMY_RIGS := {
	"res://art/characters/enemies/octra/char/octra_char_stage1.png": {
		"head": Vector3(0.69, 0.13, 0.085),
		"neck": Vector2(0.67, 0.22),
		"hips": Vector2(0.5, 0.5),
		"chest": Vector2(0.56, 0.33),
		"chest_w": 0.1,
		"eyes": [[0.6525, 0.14, 0.676, 0.141, 0.1377, 0.1437], [0.7055, 0.1405, 0.7405, 0.143, 0.1377, 0.1448]],
		"bones": [[0.47, 0.27, 0.41, 0.05, 0.09, 0.022, 1.0, 0], [0.76, 0.2, 0.84, 0.62, 0.06, 0.02, 1.2, 1], [0.8, 0.62, 0.84, 0.86, 0.1, 0.03, 0.8, 2], [0.4, 0.72, 0.6, 0.83, 0.07, 0.03, 0.9, 3], [0.2, 0.62, 0.1, 0.48, 0.05, 0.05, 1.1, 4], [0.42, 0.07, 0.32, 0.16, 0.035, 0.07, 1.6, 5], [0.45, 0.08, 0.53, 0.12, 0.03, 0.07, 1.7, 6]],
		"glows": [[0.41, 0.04, 0.025], [0.82, 0.76, 0.03]],
		"glow_color": Color(0.6, 0.4, 1.0)},
	"res://art/characters/enemies/ymir/char/ymir_char_stage1.png": {
		"head": Vector3(0.52, 0.14, 0.07),
		"neck": Vector2(0.52, 0.2),
		"hips": Vector2(0.48, 0.5),
		"chest": Vector2(0.5, 0.29),
		"chest_w": 0.09,
		"head_amp": 0.6,
		"body_amp": 0.35,
		"eyes": [[0.4935, 0.1425, 0.5235, 0.1465, 0.1383, 0.1473], [0.5545, 0.153, 0.581, 0.1555, 0.1507, 0.1574]],
		"bones": [[0.7, 0.17, 0.73, 0.27, 0.03, 0.06, 1.5, 1], [0.4, 0.15, 0.33, 0.42, 0.06, 0.02, 1.1, 2], [0.34, 0.36, 0.25, 0.55, 0.05, 0.015, 0.9, 3]],
		"glows": [[0.5, 0.04, 0.05]],
		"glow_color": Color(1.0, 0.85, 0.4)},
	"res://art/characters/enemies/slime/char/slime_char_stage1.png": {
		"head": Vector3(0.5, 0.12, 0.075),
		"neck": Vector2(0.5, 0.18),
		"hips": Vector2(0.47, 0.5),
		"chest": Vector2(0.5, 0.3),
		"chest_w": 0.1,
		"eyes": [[0.459, 0.1195, 0.5025, 0.1215, 0.1144, 0.129], [0.543, 0.1215, 0.572, 0.124, 0.116, 0.129]],
		"bones": [[0.4, 0.1, 0.2, 0.4, 0.07, 0.025, 1.2, 0], [0.58, 0.12, 0.72, 0.38, 0.05, 0.02, 1.3, 1], [0.62, 0.4, 0.92, 0.06, 0.06, 0.012, 0.9, 2], [0.32, 0.27, 0.06, 0.62, 0.06, 0.012, 0.8, 3]],
		"floats": [[0.9, 0.44, 0.06, 0.012], [0.75, 0.62, 0.05, 0.01], [0.2, 0.95, 0.045, 0.006], [0.36, 0.92, 0.045, 0.006], [0.72, 0.92, 0.05, 0.006], [0.86, 0.95, 0.045, 0.006]],
		"glows": [[0.06, 0.62, 0.04]],
		"glow_color": Color(1.0, 0.85, 0.3)},
	"res://art/characters/enemies/gumi_wolf/char/gumi_wolf_char_stage1.png": {
		"head": Vector3(0.5, 0.12, 0.08),
		"neck": Vector2(0.5, 0.2),
		"hips": Vector2(0.5, 0.52),
		"chest": Vector2(0.5, 0.32),
		"chest_w": 0.1,
		"speed": 1.15,
		"bones": [[0.33, 0.2, 0.05, 0.38, 0.08, 0.03, 1.2, 0], [0.67, 0.2, 0.97, 0.32, 0.08, 0.03, 1.3, 1], [0.62, 0.58, 0.47, 0.88, 0.07, 0.045, 1.4, 2], [0.4, 0.08, 0.38, 0.02, 0.03, 0.05, 2.0, 3], [0.58, 0.08, 0.6, 0.02, 0.03, 0.05, 2.1, 4], [0.26, 0.3, 0.25, 0.2, 0.04, 0.03, 1.0, 5], [0.74, 0.32, 0.76, 0.25, 0.04, 0.03, 1.0, 6]],
		"glows": [[0.46, 0.16, 0.03], [0.54, 0.16, 0.03], [0.34, 0.12, 0.04], [0.66, 0.12, 0.04]],
		"glow_color": Color(0.9, 0.4, 1.0)},
	"res://art/characters/enemies/eroghost/char/eroghost_char_stage1.png": {
		"head": Vector3(0.47, 0.08, 0.08),
		"neck": Vector2(0.47, 0.2),
		"hips": Vector2(0.48, 0.5),
		"chest": Vector2(0.48, 0.27),
		"chest_w": 0.1,
		"speed": 0.85,
		"bones": [[0.38, 0.22, 0.27, 0.35, 0.07, 0.035, 1.0, 0], [0.6, 0.22, 0.72, 0.35, 0.07, 0.035, 1.0, 1.5], [0.6, 0.4, 0.72, 0.7, 0.07, 0.03, 1.0, 2], [0.32, 0.42, 0.27, 0.6, 0.05, 0.025, 1.1, 3], [0.48, 0.7, 0.48, 0.97, 0.12, 0.008, 0.8, 4]],
		"floats": [[0.26, 0.12, 0.06, 0.012], [0.68, 0.05, 0.06, 0.012], [0.15, 0.41, 0.06, 0.012], [0.84, 0.37, 0.06, 0.012], [0.62, 0.58, 0.06, 0.01], [0.32, 0.78, 0.07, 0.01]],
		"glows": [[0.62, 0.58, 0.05], [0.32, 0.79, 0.05]],
		"glow_color": Color(0.6, 0.9, 1.0)},
	"res://art/characters/enemies/evy_blood_sage/char/evy_blood_sage_char_stage1.png": {
		"head": Vector3(0.45, 0.13, 0.07),
		"neck": Vector2(0.46, 0.2),
		"hips": Vector2(0.47, 0.5),
		"chest": Vector2(0.46, 0.28),
		"chest_w": 0.1,
		"bones": [[0.27, 0.25, 0.2, 0.2, 0.04, 0.02, 1.0, 0], [0.3, 0.33, 0.1, 0.37, 0.05, 0.02, 1.0, 1], [0.6, 0.24, 0.8, 0.26, 0.05, 0.02, 1.0, 2], [0.58, 0.4, 0.82, 0.48, 0.05, 0.02, 1.0, 3], [0.33, 0.45, 0.3, 0.57, 0.04, 0.02, 1.0, 4], [0.55, 0.2, 0.68, 0.55, 0.07, 0.02, 1.2, 5], [0.38, 0.2, 0.24, 0.5, 0.06, 0.02, 1.2, 6], [0.7, 0.12, 0.66, 0.04, 0.04, 0.06, 1.5, 7]],
		"glows": [[0.43, 0.13, 0.02], [0.51, 0.13, 0.02], [0.22, 0.19, 0.045], [0.12, 0.35, 0.045], [0.82, 0.5, 0.05], [0.77, 0.25, 0.04]],
		"glow_color": Color(0.8, 0.4, 1.0)},
	"res://art/characters/enemies/ex_nymph/char/ex_nymph_char_stage1.png": {
		"head": Vector3(0.5, 0.15, 0.08),
		"neck": Vector2(0.5, 0.24),
		"hips": Vector2(0.5, 0.5),
		"chest": Vector2(0.5, 0.32),
		"chest_w": 0.08,
		"eyes": [[0.4685, 0.17, 0.4995, 0.17, 0.1675, 0.1758], [0.549, 0.1665, 0.58, 0.1685, 0.1642, 0.1726]],
		"bones": [[0.4, 0.4, 0.05, 0.72, 0.15, 0.035, 2.8, 0], [0.6, 0.4, 0.95, 0.75, 0.15, 0.035, 2.8, 0.4], [0.38, 0.1, 0.33, 0.33, 0.04, 0.03, 1.3, 1], [0.62, 0.1, 0.73, 0.33, 0.04, 0.03, 1.3, 2], [0.4, 0.58, 0.37, 0.75, 0.07, 0.02, 1.0, 3]],
		"glows": [[0.36, 0.67, 0.05]],
		"glow_color": Color(1.0, 0.3, 0.4)},
	"res://art/characters/enemies/hairly/char/hairly_char_stage1.png": {
		"head": Vector3(0.52, 0.2, 0.07),
		"neck": Vector2(0.52, 0.27),
		"hips": Vector2(0.58, 0.58),
		"chest": Vector2(0.53, 0.36),
		"chest_w": 0.08,
		"speed": 0.9,
		"eyes": [[0.478, 0.198, 0.501, 0.2005, 0.1956, 0.2028], [0.5285, 0.1955, 0.556, 0.1945, 0.1917, 0.1995]],
		"bones": [[0.68, 0.35, 0.97, 0.5, 0.06, 0.035, 1.0, 0], [0.5, 0.3, 0.55, 0.62, 0.12, 0.01, 0.9, 1], [0.22, 0.62, 0.05, 0.9, 0.06, 0.015, 0.7, 2]],
		"glows": [[0.62, 0.1, 0.04]],
		"glow_color": Color(0.5, 0.5, 1.0)},
	"res://art/characters/enemies/lizamorph/char/lizamorph_char_stage1.png": {
		"head": Vector3(0.47, 0.74, 0.1),
		"neck": Vector2(0.47, 0.64),
		"hips": Vector2(0.47, 0.45),
		"chest": Vector2(0.47, 0.55),
		"chest_w": 0.12,
		"head_band": 0.0,
		"head_amp": 0.7,
		"body_amp": 0.4,
		"bones": [[0.42, 0.38, 0.12, 0.08, 0.09, 0.04, 0.9, 0], [0.15, 0.15, 0.1, 0.32, 0.06, 0.05, 1.5, 1], [0.38, 0.75, 0.12, 0.9, 0.07, 0.02, 1.0, 2], [0.58, 0.72, 0.75, 0.86, 0.05, 0.02, 1.0, 3]],
		"glows": [[0.44, 0.785, 0.02], [0.52, 0.785, 0.02], [0.12, 0.2, 0.07]],
		"glow_color": Color(0.75, 0.35, 1.0)},
	"res://art/characters/enemies/scomantis/char/scomantis_char_stage1.png": {
		"head": Vector3(0.52, 0.22, 0.07),
		"neck": Vector2(0.52, 0.29),
		"hips": Vector2(0.5, 0.52),
		"chest": Vector2(0.5, 0.34),
		"chest_w": 0.1,
		"eyes": [[0.475, 0.237, 0.5055, 0.2395, 0.234, 0.2435], [0.5435, 0.2255, 0.5815, 0.223, 0.219, 0.2305]],
		"bones": [[0.36, 0.32, 0.14, 0.12, 0.14, 0.022, 0.9, 0], [0.66, 0.4, 0.82, 0.66, 0.14, 0.02, 0.8, 1.5], [0.42, 0.25, 0.3, 0.55, 0.06, 0.02, 1.2, 2], [0.6, 0.26, 0.66, 0.5, 0.04, 0.02, 1.2, 3], [0.45, 0.12, 0.38, 0.03, 0.03, 0.03, 1.6, 4], [0.55, 0.11, 0.53, 0.02, 0.03, 0.03, 1.6, 5]],
		"glows": [[0.475, 0.238, 0.018], [0.565, 0.222, 0.018]],
		"glow_color": Color(0.5, 1.0, 0.3)},
	"res://art/characters/enemies/serpentia/char/serpentia_char_stage1.png": {
		"head": Vector3(0.48, 0.14, 0.07),
		"neck": Vector2(0.48, 0.2),
		"hips": Vector2(0.52, 0.45),
		"chest": Vector2(0.5, 0.27),
		"chest_w": 0.09,
		"eyes": [[0.4385, 0.1355, 0.465, 0.1385, 0.1336, 0.142], [0.494, 0.131, 0.5225, 0.1285, 0.127, 0.1336]],
		"bones": [[0.33, 0.24, 0.19, 0.13, 0.06, 0.02, 1.0, 0], [0.38, 0.2, 0.3, 0.42, 0.06, 0.025, 1.2, 1], [0.62, 0.2, 0.75, 0.42, 0.07, 0.025, 1.2, 2], [0.45, 0.93, 0.24, 0.97, 0.06, 0.06, 1.1, 3], [0.8, 0.75, 0.95, 0.88, 0.06, 0.03, 1.0, 4], [0.25, 0.55, 0.1, 0.72, 0.07, 0.02, 0.9, 5]],
		"glows": [[0.2, 0.12, 0.08]],
		"glow_color": Color(1.0, 0.6, 0.2)},
	"res://art/characters/enemies/skelinch/char/skelinch_char_stage1.png": {
		"head": Vector3(0.5, 0.15, 0.07),
		"neck": Vector2(0.5, 0.22),
		"hips": Vector2(0.5, 0.52),
		"chest": Vector2(0.5, 0.33),
		"chest_w": 0.1,
		"eyes": [[0.4, 0.1653, 0.487, 0.1688, 0.1582, 0.171], [0.569, 0.163, 0.658, 0.1583, 0.1524, 0.1689]],
		"bones": [[0.3, 0.15, 0.1, 0.42, 0.06, 0.025, 1.2, 0], [0.75, 0.15, 0.9, 0.4, 0.06, 0.025, 1.2, 1], [0.5, 0.03, 0.6, 0.0, 0.04, 0.03, 1.4, 2]]},
	"res://art/characters/enemies/slarkoi/char/slarkoi_char_stage1.png": {
		"head": Vector3(0.47, 0.14, 0.08),
		"neck": Vector2(0.47, 0.21),
		"hips": Vector2(0.45, 0.5),
		"chest": Vector2(0.45, 0.29),
		"chest_w": 0.1,
		"eyes": [[0.391, 0.1315, 0.443, 0.1345, 0.1262, 0.141], [0.517, 0.125, 0.5655, 0.122, 0.118, 0.132]],
		"bones": [[0.3, 0.2, 0.08, 0.55, 0.08, 0.025, 1.1, 0], [0.65, 0.2, 0.92, 0.55, 0.08, 0.025, 1.1, 1.5], [0.72, 0.3, 0.86, 0.58, 0.05, 0.015, 0.9, 2]]},
	"res://art/characters/enemies/svormentis/char/svormentis_char_stage1.png": {
		"head": Vector3(0.4, 0.15, 0.07),
		"neck": Vector2(0.4, 0.21),
		"hips": Vector2(0.38, 0.4),
		"chest": Vector2(0.38, 0.27),
		"chest_w": 0.08,
		"body_amp": 0.5,
		"eyes": [[0.352, 0.148, 0.3785, 0.1505, 0.1388, 0.1575], [0.403, 0.1525, 0.432, 0.155, 0.1412, 0.162]],
		"bones": [[0.75, 0.7, 0.1, 0.92, 0.12, 0.03, 0.9, 0], [0.75, 0.3, 0.95, 0.02, 0.15, 0.02, 1.1, 1], [0.22, 0.55, 0.02, 0.7, 0.1, 0.03, 1.3, 2], [0.6, 0.47, 0.33, 0.55, 0.12, 0.015, 0.8, 3], [0.33, 0.2, 0.25, 0.45, 0.05, 0.02, 1.2, 4]]},
	"res://art/characters/enemies/voodoo/char/voodoo_char_stage1.png": {
		"head": Vector3(0.49, 0.11, 0.065),
		"neck": Vector2(0.49, 0.17),
		"hips": Vector2(0.5, 0.42),
		"chest": Vector2(0.5, 0.24),
		"chest_w": 0.09,
		"eyes": [[0.4555, 0.0975, 0.4795, 0.1005, 0.0935, 0.1045], [0.5085, 0.1155, 0.536, 0.119, 0.1105, 0.1207]],
		"bones": [[0.6, 0.19, 0.95, 0.12, 0.06, 0.02, 1.0, 0], [0.33, 0.29, 0.18, 0.55, 0.06, 0.02, 1.0, 1.5], [0.58, 0.15, 0.82, 0.42, 0.07, 0.03, 1.1, 2], [0.4, 0.15, 0.3, 0.32, 0.05, 0.02, 1.2, 3]]},
	"res://art/characters/enemies/ygg_naar/char/ygg_naar_char_stage1.png": {
		"head": Vector3(0.27, 0.26, 0.08),
		"eyes": [[0.255, 0.273, 0.345, 0.276, 0.264, 0.29], [], [0.1, 0.075, 0.15, 0.075, 0.05, 0.1], [0.68, 0.111, 0.735, 0.111, 0.087, 0.135], [0.505, 0.1925, 0.565, 0.1925, 0.17, 0.215], [0.915, 0.3775, 0.975, 0.3775, 0.35, 0.405], [0.015, 0.425, 0.075, 0.425, 0.4, 0.45], [0.17, 0.7, 0.225, 0.7, 0.68, 0.72]],
		"neck": Vector2(0.3, 0.33),
		"hips": Vector2(0.5, 0.5),
		"chest": Vector2(0.3, 0.42),
		"chest_w": 0.08,
		"head_band": 0.0,
		"body_amp": 0.4,
		"speed": 0.9,
		"bones": [[0.5, 0.28, 0.12, 0.05, 0.07, 0.035, 0.9, 0], [0.55, 0.27, 0.55, 0.17, 0.07, 0.04, 1.0, 1], [0.62, 0.27, 0.92, 0.38, 0.08, 0.035, 0.9, 2], [0.6, 0.3, 0.72, 0.1, 0.07, 0.035, 1.1, 3], [0.36, 0.6, 0.38, 0.82, 0.06, 0.04, 1.0, 4], [0.6, 0.55, 0.72, 0.75, 0.06, 0.04, 1.0, 5], [0.25, 0.6, 0.18, 0.72, 0.06, 0.04, 1.0, 6], [0.15, 0.38, 0.05, 0.42, 0.05, 0.04, 1.2, 7], [0.2, 0.3, 0.12, 0.6, 0.07, 0.015, 1.0, 8]],
		"glows": [[0.12, 0.06, 0.04], [0.53, 0.19, 0.035], [0.7, 0.11, 0.04], [0.95, 0.37, 0.04], [0.05, 0.42, 0.04], [0.18, 0.7, 0.04]],
		"glow_color": Color(0.6, 0.4, 1.0)},
}

## Pivot rigs for hero illustrations (same format as ENEMY_RIGS; eyes measured on close-ups).
const HERO_RIGS := {
	"res://art/characters/heroes/abadonia/char/abadonia_char_stage1.png": {
		"head": Vector3(0.55, 0.105, 0.05),
		"neck": Vector2(0.55, 0.15),
		"hips": Vector2(0.5, 0.45),
		"chest": Vector2(0.5, 0.22),
		"chest_w": 0.08,
		"eyes": [[0.543, 0.153, 0.57, 0.157, 0.151, 0.161], [0.604, 0.155, 0.627, 0.153, 0.1525, 0.162]],
		"body_amp": 0.6,
		"bones": [[0.45, 0.12, 0.3, 0.4, 0.06, 0.02, 1.1, 0], [0.15, 0.45, 0.05, 0.75, 0.08, 0.02, 0.9, 1]]},
	"res://art/characters/heroes/angela/char/angela_char_stage1.png": {
		"head": Vector3(0.52, 0.07, 0.05),
		"neck": Vector2(0.51, 0.12),
		"hips": Vector2(0.52, 0.42),
		"chest": Vector2(0.52, 0.23),
		"chest_w": 0.08,
		"eyes": [[0.5, 0.0905, 0.522, 0.0925, 0.0875, 0.0955], [0.5475, 0.094, 0.57, 0.093, 0.09, 0.097]],
		"bones": [[0.38, 0.25, 0.12, 0.6, 0.15, 0.025, 1.1, 0], [0.66, 0.25, 0.9, 0.6, 0.15, 0.025, 1.1, 0.5], [0.6, 0.1, 0.65, 0.3, 0.05, 0.02, 1.2, 1]]},
	"res://art/characters/heroes/atalanta/char/atalanta_char_stage1.png": {
		"head": Vector3(0.38, 0.175, 0.07),
		"neck": Vector2(0.4, 0.26),
		"hips": Vector2(0.55, 0.52),
		"chest": Vector2(0.45, 0.35),
		"chest_w": 0.09,
		"eyes": [[0.263, 0.136, 0.305, 0.145, 0.13, 0.15], [0.345, 0.138, 0.395, 0.135, 0.129, 0.151]],
		"bones": [[0.5, 0.2, 0.7, 0.5, 0.1, 0.02, 1.0, 0]]},
	"res://art/characters/heroes/cthollia/char/cthollia_char_stage1.png": {
		"head": Vector3(0.53, 0.3, 0.04),
		"neck": Vector2(0.53, 0.34),
		"hips": Vector2(0.53, 0.55),
		"chest": Vector2(0.53, 0.42),
		"chest_w": 0.06,
		"eyes": [[0.413, 0.321, 0.442, 0.329, 0.3205, 0.331], [0.456, 0.338, 0.469, 0.337, 0.335, 0.342]],
		"bones": [[0.4, 0.45, 0.08, 0.3, 0.06, 0.04, 1.0, 0], [0.45, 0.4, 0.25, 0.12, 0.05, 0.04, 1.1, 1], [0.62, 0.42, 0.85, 0.25, 0.06, 0.04, 1.0, 2], [0.62, 0.5, 0.95, 0.6, 0.06, 0.04, 1.0, 3], [0.35, 0.55, 0.05, 0.62, 0.06, 0.04, 0.9, 4], [0.7, 0.25, 0.85, 0.08, 0.1, 0.02, 0.8, 5], [0.5, 0.6, 0.3, 0.85, 0.08, 0.02, 1.0, 6], [0.55, 0.6, 0.85, 0.85, 0.08, 0.02, 1.0, 7]]},
	"res://art/characters/heroes/eropatra/char/eropatra_char_stage1.png": {
		"head": Vector3(0.42, 0.215, 0.045),
		"neck": Vector2(0.43, 0.26),
		"hips": Vector2(0.45, 0.48),
		"chest": Vector2(0.45, 0.32),
		"chest_w": 0.07,
		"eyes": [[0.497, 0.23, 0.535, 0.236, 0.226, 0.239], [0.556, 0.238, 0.58, 0.233, 0.233, 0.244]],
		"bones": [[0.3, 0.4, 0.18, 0.8, 0.08, 0.015, 0.9, 0], [0.6, 0.4, 0.78, 0.78, 0.08, 0.015, 0.9, 1], [0.72, 0.22, 0.74, 0.17, 0.04, 0.02, 1.2, 2], [0.35, 0.25, 0.08, 0.45, 0.06, 0.02, 1.0, 3]],
		"glows": [[0.43, 0.12, 0.04]],
		"glow_color": Color(1.0, 0.85, 0.4)},
	"res://art/characters/heroes/kali/char/kali_char_stage1.png": {
		"head": Vector3(0.55, 0.08, 0.06),
		"neck": Vector2(0.53, 0.14),
		"hips": Vector2(0.52, 0.4),
		"chest": Vector2(0.52, 0.24),
		"chest_w": 0.09,
		"eyes": [[0.473, 0.11, 0.506, 0.113, 0.105, 0.1145], [0.5435, 0.119, 0.576, 0.121, 0.1157, 0.1245]],
		"bones": [[0.38, 0.08, 0.25, 0.5, 0.07, 0.02, 1.1, 0], [0.68, 0.08, 0.82, 0.5, 0.07, 0.02, 1.1, 1]]},
	"res://art/characters/heroes/kara/char/kara_char_stage1.png": {
		"head": Vector3(0.47, 0.12, 0.05),
		"neck": Vector2(0.47, 0.17),
		"hips": Vector2(0.48, 0.42),
		"chest": Vector2(0.48, 0.26),
		"chest_w": 0.08,
		"eyes": [[], [0.451, 0.1335, 0.483, 0.1365, 0.1302, 0.1398]],
		"bones": [[0.38, 0.15, 0.3, 0.4, 0.06, 0.025, 1.1, 0], [0.58, 0.15, 0.68, 0.4, 0.06, 0.025, 1.1, 1]]},
	"res://art/characters/heroes/luby/char/luby_char_stage1.png": {
		"head": Vector3(0.33, 0.195, 0.07),
		"neck": Vector2(0.33, 0.26),
		"eyes": [[0.264, 0.1875, 0.316, 0.2, 0.1875, 0.208], [0.393, 0.1844, 0.433, 0.1798, 0.1785, 0.197]],
		"hips": Vector2(0.45, 0.45),
		"chest": Vector2(0.42, 0.36),
		"chest_w": 0.09,
		"bones": [[0.62, 0.2, 0.85, 0.05, 0.08, 0.015, 0.9, 0]]},
	"res://art/characters/heroes/mei/char/mei_char_stage1.png": {
		"head": Vector3(0.6, 0.15, 0.07),
		"neck": Vector2(0.6, 0.22),
		"hips": Vector2(0.55, 0.5),
		"chest": Vector2(0.58, 0.32),
		"chest_w": 0.09,
		"eyes": [[0.545, 0.164, 0.599, 0.171, 0.1645, 0.1725], [0.656, 0.177, 0.709, 0.178, 0.1735, 0.1795]],
		"bones": [[0.7, 0.12, 0.8, 0.32, 0.07, 0.02, 1.1, 0]]},
	"res://art/characters/heroes/micca/char/micca_char_stage1.png": {
		"head": Vector3(0.55, 0.21, 0.05),
		"neck": Vector2(0.55, 0.26),
		"hips": Vector2(0.53, 0.42),
		"chest": Vector2(0.53, 0.32),
		"chest_w": 0.07,
		"eyes": [[0.513, 0.236, 0.537, 0.24, 0.2325, 0.2445], [0.553, 0.24, 0.576, 0.238, 0.2365, 0.2445]],
		"bones": [[0.47, 0.22, 0.35, 0.42, 0.05, 0.025, 1.2, 0], [0.62, 0.22, 0.68, 0.45, 0.05, 0.025, 1.2, 1], [0.75, 0.45, 0.85, 0.33, 0.1, 0.015, 0.8, 2], [0.75, 0.65, 0.82, 0.78, 0.1, 0.015, 0.8, 3], [0.25, 0.5, 0.15, 0.75, 0.06, 0.03, 1.0, 4]],
		"glows": [[0.83, 0.32, 0.03], [0.8, 0.72, 0.04], [0.6, 0.73, 0.03]],
		"glow_color": Color(1.0, 0.25, 0.2)},
	"res://art/characters/heroes/morana/char/morana_char_stage1.png": {
		"head": Vector3(0.5, 0.1, 0.06),
		"neck": Vector2(0.5, 0.15),
		"hips": Vector2(0.5, 0.42),
		"chest": Vector2(0.52, 0.25),
		"chest_w": 0.08,
		"eyes": [[0.434, 0.115, 0.491, 0.119, 0.1135, 0.1215], [0.543, 0.12, 0.59, 0.117, 0.1145, 0.123]],
		"bones": [[0.62, 0.17, 0.7, 0.35, 0.05, 0.015, 1.0, 0]],
		"glows": [[0.88, 0.07, 0.04]],
		"glow_color": Color(1.0, 0.85, 0.4)},
	"res://art/characters/heroes/seraph/char/seraph_char_stage1.png": {
		"head": Vector3(0.47, 0.14, 0.06),
		"neck": Vector2(0.47, 0.2),
		"hips": Vector2(0.47, 0.47),
		"chest": Vector2(0.47, 0.3),
		"chest_w": 0.08,
		"eyes": [[0.383, 0.118, 0.406, 0.12, 0.116, 0.1235], [0.437, 0.104, 0.46, 0.101, 0.1005, 0.1068]],
		"bones": [[0.35, 0.25, 0.05, 0.65, 0.16, 0.025, 1.1, 0], [0.6, 0.25, 0.95, 0.6, 0.16, 0.025, 1.1, 0.5]]},
	"res://art/characters/heroes/shina/char/shina_char_stage1.png": {
		"head": Vector3(0.42, 0.17, 0.06),
		"neck": Vector2(0.41, 0.23),
		"hips": Vector2(0.4, 0.47),
		"chest": Vector2(0.4, 0.32),
		"chest_w": 0.08,
		"eyes": [[0.401, 0.181, 0.425, 0.179, 0.1755, 0.185], [0.455, 0.172, 0.4865, 0.17, 0.1675, 0.1755]],
		"bones": [[0.45, 0.48, 0.08, 0.82, 0.08, 0.03, 0.9, 0], [0.5, 0.45, 0.9, 0.36, 0.07, 0.03, 0.9, 1], [0.6, 0.6, 0.85, 0.8, 0.07, 0.03, 0.9, 2], [0.35, 0.07, 0.15, 0.08, 0.05, 0.03, 1.0, 3], [0.5, 0.06, 0.8, 0.15, 0.05, 0.03, 1.0, 4]],
		"glows": [[0.48, 0.06, 0.025]],
		"glow_color": Color(1.0, 0.3, 0.3)},
	"res://art/characters/heroes/tamo/char/tamo_char_stage1.png": {
		"head": Vector3(0.6, 0.09, 0.05),
		"neck": Vector2(0.58, 0.13),
		"hips": Vector2(0.58, 0.42),
		"chest": Vector2(0.58, 0.22),
		"chest_w": 0.08,
		"eyes": [[0.566, 0.099, 0.605, 0.104, 0.0978, 0.1045], [0.6386, 0.112, 0.665, 0.112, 0.1087, 0.1142]],
		"bones": [[0.5, 0.1, 0.42, 0.3, 0.06, 0.02, 1.1, 0], [0.68, 0.1, 0.75, 0.3, 0.05, 0.02, 1.1, 1]]},
	"res://art/characters/heroes/valeria/char/valeria_char_stage1.png": {
		"head": Vector3(0.6, 0.18, 0.06),
		"neck": Vector2(0.58, 0.24),
		"hips": Vector2(0.55, 0.55),
		"chest": Vector2(0.58, 0.33),
		"chest_w": 0.08,
		"eyes": [[0.535, 0.193, 0.563, 0.198, 0.191, 0.204], [0.602, 0.212, 0.636, 0.215, 0.2105, 0.2215]],
		"bones": [[0.68, 0.2, 0.88, 0.55, 0.07, 0.02, 1.0, 0]]},
	"res://art/characters/heroes/xylia/char/xylia_char_stage1.png": {
		"head": Vector3(0.58, 0.27, 0.06),
		"neck": Vector2(0.57, 0.33),
		"hips": Vector2(0.5, 0.55),
		"chest": Vector2(0.52, 0.42),
		"chest_w": 0.08,
		"eyes": [[0.493, 0.2655, 0.535, 0.2735, 0.2605, 0.2765], [0.595, 0.2795, 0.648, 0.2775, 0.2725, 0.2855]],
		"bones": [[0.65, 0.25, 0.88, 0.75, 0.08, 0.02, 1.0, 0], [0.4, 0.6, 0.35, 0.85, 0.04, 0.04, 1.2, 1]],
		"floats": [[0.25, 0.16, 0.06, 0.01], [0.12, 0.33, 0.04, 0.01], [0.86, 0.38, 0.05, 0.01], [0.93, 0.48, 0.04, 0.01]],
		"glows": [[0.25, 0.16, 0.05], [0.86, 0.38, 0.04]],
		"glow_color": Color(1.0, 0.55, 0.2)},
	"res://art/characters/heroes/zennyo/char/zennyo_char_stage1.png": {
		"head": Vector3(0.42, 0.18, 0.06),
		"neck": Vector2(0.42, 0.23),
		"hips": Vector2(0.45, 0.48),
		"chest": Vector2(0.42, 0.33),
		"chest_w": 0.09,
		"eyes": [[0.391, 0.167, 0.428, 0.174, 0.163, 0.176], [0.4625, 0.157, 0.512, 0.155, 0.152, 0.1645]],
		"bones": [[0.65, 0.42, 0.6, 0.85, 0.06, 0.03, 1.0, 0], [0.62, 0.2, 0.75, 0.25, 0.06, 0.03, 1.6, 1]],
		"floats": [[0.8, 0.09, 0.05, 0.01], [0.18, 0.17, 0.06, 0.01], [0.83, 0.33, 0.06, 0.01]]},
	"res://art/characters/heroes/aqua/char/aqua_char_stage1.png": {
		"head": Vector3(0.57, 0.12, 0.06),
		"neck": Vector2(0.56, 0.19),
		"hips": Vector2(0.55, 0.45),
		"chest": Vector2(0.55, 0.27),
		"chest_w": 0.08,
		"eyes": [[0.459, 0.121, 0.498, 0.124, 0.118, 0.1245], [0.544, 0.129, 0.58, 0.133, 0.1262, 0.1342]],
		"bones": [[0.65, 0.1, 0.85, 0.5, 0.08, 0.025, 1.0, 0], [0.85, 0.35, 0.95, 0.6, 0.06, 0.03, 1.2, 1], [0.15, 0.45, 0.1, 0.7, 0.06, 0.03, 1.2, 2]],
		"glows": [[0.12, 0.08, 0.05], [0.75, 0.25, 0.05]],
		"glow_color": Color(0.4, 0.9, 1.0)},
	"res://art/characters/heroes/furu/char/furu_char_stage1.png": {
		"head": Vector3(0.66, 0.2, 0.06),
		"neck": Vector2(0.66, 0.27),
		"hips": Vector2(0.66, 0.5),
		"chest": Vector2(0.66, 0.36),
		"chest_w": 0.09,
		"eyes": [[0.573, 0.18, 0.607, 0.183, 0.174, 0.188], [0.645, 0.176, 0.686, 0.174, 0.171, 0.1845]],
		"bones": [[0.8, 0.25, 0.92, 0.6, 0.06, 0.02, 1.0, 0], [0.55, 0.25, 0.5, 0.5, 0.05, 0.015, 1.0, 1], [0.12, 0.42, 0.17, 0.85, 0.06, 0.02, 0.9, 2]]},
	"res://art/characters/heroes/gala/char/gala_char_stage1.png": {
		"head": Vector3(0.49, 0.33, 0.04),
		"neck": Vector2(0.48, 0.37),
		"hips": Vector2(0.5, 0.55),
		"chest": Vector2(0.48, 0.42),
		"chest_w": 0.06,
		"eyes": [[0.52, 0.307, 0.538, 0.31, 0.3052, 0.3105], [0.557, 0.3, 0.578, 0.299, 0.297, 0.302]],
		"bones": [[0.42, 0.33, 0.3, 0.6, 0.05, 0.02, 1.0, 0], [0.5, 0.6, 0.25, 0.85, 0.08, 0.02, 1.0, 1], [0.55, 0.6, 0.8, 0.85, 0.08, 0.02, 1.0, 2], [0.4, 0.25, 0.2, 0.1, 0.15, 0.01, 0.7, 3]],
		"glows": [[0.6, 0.35, 0.05], [0.3, 0.6, 0.05]],
		"glow_color": Color(1.0, 0.5, 0.15)},
	"res://art/characters/heroes/gemora/char/gemora_char_stage1.png": {
		"head": Vector3(0.6, 0.26, 0.06),
		"neck": Vector2(0.6, 0.3),
		"hips": Vector2(0.6, 0.55),
		"chest": Vector2(0.6, 0.38),
		"chest_w": 0.08,
		"eyes": [[0.625, 0.197, 0.659, 0.205, 0.1935, 0.209], [0.6935, 0.219, 0.7175, 0.2245, 0.2158, 0.227]],
		"bones": [[0.55, 0.15, 0.5, 0.6, 0.08, 0.015, 1.0, 0], [0.62, 0.1, 0.65, 0.03, 0.02, 0.04, 1.5, 1]],
		"glows": [[0.1, 0.45, 0.06], [0.92, 0.75, 0.05], [0.66, 0.9, 0.04]],
		"glow_color": Color(0.8, 0.4, 1.0)},
	"res://art/characters/heroes/glytta/char/glytta_char_stage1.png": {
		"head": Vector3(0.5, 0.31, 0.06),
		"neck": Vector2(0.5, 0.37),
		"hips": Vector2(0.5, 0.55),
		"chest": Vector2(0.5, 0.45),
		"chest_w": 0.08,
		"eyes": [[0.45, 0.309, 0.486, 0.311, 0.308, 0.3152], []],
		"bones": [[0.42, 0.25, 0.25, 0.5, 0.07, 0.02, 1.0, 0], [0.5, 0.7, 0.45, 0.85, 0.03, 0.04, 1.3, 1], [0.25, 0.4, 0.1, 0.25, 0.12, 0.015, 0.8, 2], [0.75, 0.4, 0.9, 0.2, 0.12, 0.015, 0.8, 3]],
		"glows": [[0.85, 0.6, 0.05], [0.48, 0.15, 0.08]],
		"glow_color": Color(0.45, 0.85, 1.0)},
	"res://art/characters/heroes/hyeonxa/char/hyeonxa_char_stage1.png": {
		"head": Vector3(0.42, 0.14, 0.05),
		"neck": Vector2(0.43, 0.19),
		"hips": Vector2(0.45, 0.42),
		"chest": Vector2(0.45, 0.27),
		"chest_w": 0.08,
		"eyes": [[0.41, 0.15, 0.435, 0.153, 0.1463, 0.156], [0.456, 0.137, 0.487, 0.134, 0.132, 0.139]],
		"bones": [[0.36, 0.2, 0.08, 0.45, 0.08, 0.025, 1.0, 0], [0.55, 0.2, 0.85, 0.45, 0.08, 0.025, 1.0, 1], [0.65, 0.12, 0.75, 0.05, 0.07, 0.03, 1.0, 2], [0.68, 0.2, 0.75, 0.35, 0.07, 0.03, 1.0, 3]]},
	"res://art/characters/heroes/lumeira/char/lumeira_char_stage1.png": {
		"head": Vector3(0.5, 0.16, 0.06),
		"neck": Vector2(0.5, 0.22),
		"hips": Vector2(0.5, 0.55),
		"chest": Vector2(0.5, 0.33),
		"chest_w": 0.08,
		"eyes": [[0.4515, 0.205, 0.4945, 0.206, 0.1995, 0.2175], [0.533, 0.192, 0.57, 0.191, 0.187, 0.2035]],
		"bones": [[0.38, 0.25, 0.08, 0.55, 0.15, 0.025, 1.1, 0], [0.62, 0.25, 0.92, 0.55, 0.15, 0.025, 1.1, 0.5], [0.4, 0.15, 0.35, 0.42, 0.05, 0.02, 1.1, 1], [0.6, 0.15, 0.66, 0.42, 0.05, 0.02, 1.1, 2]]},
	"res://art/characters/heroes/ninger/char/ninger_char_stage1.png": {
		"head": Vector3(0.47, 0.1, 0.06),
		"neck": Vector2(0.47, 0.16),
		"hips": Vector2(0.48, 0.42),
		"chest": Vector2(0.5, 0.25),
		"chest_w": 0.08,
		"eyes": [[0.4785, 0.116, 0.5065, 0.118, 0.112, 0.1267], [0.534, 0.12, 0.5615, 0.119, 0.1158, 0.1298]],
		"bones": [[0.35, 0.12, 0.2, 0.65, 0.08, 0.02, 1.0, 0], [0.6, 0.12, 0.75, 0.65, 0.08, 0.02, 1.0, 1], [0.4, 0.5, 0.25, 0.9, 0.1, 0.01, 0.8, 2], [0.6, 0.5, 0.8, 0.9, 0.1, 0.01, 0.8, 3]],
		"floats": [[0.1, 0.25, 0.04, 0.008], [0.9, 0.27, 0.05, 0.008], [0.05, 0.55, 0.04, 0.008], [0.93, 0.62, 0.04, 0.008], [0.85, 0.9, 0.04, 0.008], [0.88, 0.04, 0.04, 0.008]],
		"glows": [[0.3, 0.05, 0.04]],
		"glow_color": Color(1.0, 0.85, 0.3)},
	"res://art/characters/heroes/rubby/char/rubby_char_stage1.png": {
		"head": Vector3(0.6, 0.15, 0.07),
		"neck": Vector2(0.6, 0.22),
		"hips": Vector2(0.58, 0.5),
		"chest": Vector2(0.55, 0.3),
		"chest_w": 0.08,
		"eyes": [[0.5295, 0.1005, 0.551, 0.106, 0.0992, 0.1067], [0.596, 0.11, 0.638, 0.114, 0.1073, 0.1153]],
		"bones": [[0.7, 0.15, 0.88, 0.42, 0.07, 0.025, 1.0, 0]],
		"glows": [[0.88, 0.47, 0.035]],
		"glow_color": Color(1.0, 0.75, 0.3)},
	"res://art/characters/heroes/schylua/char/schylua_char_stage1.png": {
		"head": Vector3(0.54, 0.13, 0.06),
		"eyes": [[0.486, 0.123, 0.523, 0.1297, 0.1205, 0.137], [0.556, 0.142, 0.594, 0.1497, 0.139, 0.156]],
		"skin_hint": Color(0.28, 0.74, 0.89, 1.0),
		"neck": Vector2(0.53, 0.18),
		"hips": Vector2(0.5, 0.48),
		"chest": Vector2(0.5, 0.28),
		"chest_w": 0.08,
		"bones": [[0.45, 0.12, 0.25, 0.4, 0.07, 0.025, 1.1, 0], [0.6, 0.12, 0.75, 0.3, 0.06, 0.025, 1.1, 1]],
		"glows": [[0.15, 0.25, 0.08], [0.3, 0.08, 0.04]],
		"glow_color": Color(0.4, 0.9, 1.0)},
	"res://art/characters/heroes/scylla/char/scylla_char_stage1.png": {
		"head": Vector3(0.6, 0.27, 0.05),
		"neck": Vector2(0.6, 0.33),
		"hips": Vector2(0.6, 0.55),
		"chest": Vector2(0.62, 0.4),
		"chest_w": 0.07,
		"eyes": [[0.544, 0.275, 0.576, 0.278, 0.272, 0.2815], [0.615, 0.286, 0.638, 0.284, 0.2836, 0.2895]],
		"bones": [[0.52, 0.3, 0.3, 0.5, 0.07, 0.025, 1.0, 0], [0.68, 0.3, 0.85, 0.48, 0.07, 0.025, 1.0, 1]],
		"glows": [[0.22, 0.55, 0.05]],
		"glow_color": Color(0.75, 0.35, 1.0)},
	"res://art/characters/heroes/spimei/char/spimei_char_stage1.png": {
		"head": Vector3(0.43, 0.21, 0.07),
		"neck": Vector2(0.43, 0.27),
		"hips": Vector2(0.45, 0.5),
		"chest": Vector2(0.45, 0.36),
		"chest_w": 0.09,
		"eyes": [[0.4545, 0.2105, 0.492, 0.206, 0.2054, 0.2143], [0.528, 0.196, 0.56, 0.193, 0.1923, 0.2002]],
		"bones": [[0.33, 0.2, 0.25, 0.4, 0.06, 0.025, 1.1, 0], [0.55, 0.2, 0.65, 0.35, 0.05, 0.025, 1.1, 1]]},
	"res://art/characters/heroes/vexira/char/vexira_char_stage1.png": {
		"head": Vector3(0.47, 0.14, 0.06),
		"neck": Vector2(0.47, 0.2),
		"hips": Vector2(0.5, 0.45),
		"chest": Vector2(0.5, 0.28),
		"chest_w": 0.08,
		"eyes": [[0.457, 0.121, 0.5, 0.125, 0.118, 0.131], [0.539, 0.125, 0.577, 0.121, 0.118, 0.131]],
		"bones": [[0.38, 0.15, 0.35, 0.5, 0.06, 0.025, 1.1, 0], [0.58, 0.15, 0.62, 0.5, 0.06, 0.025, 1.1, 1], [0.68, 0.48, 0.88, 0.58, 0.05, 0.05, 1.4, 2]],
		"floats": [[0.33, 0.1, 0.06, 0.01], [0.88, 0.28, 0.06, 0.01], [0.13, 0.47, 0.06, 0.01], [0.25, 0.28, 0.04, 0.01], [0.75, 0.24, 0.04, 0.01], [0.2, 0.6, 0.04, 0.01]],
		"glows": [[0.25, 0.28, 0.04], [0.75, 0.24, 0.04], [0.2, 0.6, 0.04]],
		"glow_color": Color(1.0, 0.45, 0.7)},
	"res://art/characters/heroes/eurnipha/char/eurnipha_char_stage1.png": {
		"head": Vector3(0.37, 0.15, 0.05),
		"neck": Vector2(0.38, 0.2),
		"hips": Vector2(0.45, 0.45),
		"chest": Vector2(0.42, 0.27),
		"chest_w": 0.07,
		"eyes": [[0.353, 0.139, 0.382, 0.142, 0.1374, 0.1472], [0.401, 0.149, 0.4215, 0.146, 0.1434, 0.1526]],
		"bones": [[0.3, 0.15, 0.1, 0.75, 0.12, 0.015, 0.9, 0], [0.45, 0.15, 0.5, 0.6, 0.08, 0.015, 0.9, 1], [0.75, 0.65, 0.85, 0.78, 0.06, 0.03, 1.0, 2]],
		"floats": [[0.1, 0.33, 0.05, 0.01], [0.68, 0.15, 0.05, 0.01], [0.87, 0.47, 0.05, 0.01]]},
	"res://art/characters/heroes/fidelia/char/fidelia_char_stage1.png": {
		"head": Vector3(0.56, 0.205, 0.06),
		"neck": Vector2(0.56, 0.27),
		"hips": Vector2(0.55, 0.55),
		"chest": Vector2(0.55, 0.37),
		"chest_w": 0.08,
		"eyes": [[0.5135, 0.202, 0.5405, 0.205, 0.197, 0.2133], [0.577, 0.2135, 0.611, 0.212, 0.2083, 0.2243]],
		"bones": [[0.5, 0.2, 0.2, 0.5, 0.1, 0.02, 1.0, 0], [0.68, 0.1, 0.82, 0.2, 0.07, 0.04, 1.5, 1]],
		"glows": [[0.15, 0.3, 0.06]],
		"glow_color": Color(0.5, 0.85, 1.0)},
	"res://art/characters/heroes/lucidria/char/lucidria_char_stage1.png": {
		"head": Vector3(0.51, 0.2, 0.06),
		"neck": Vector2(0.5, 0.26),
		"hips": Vector2(0.48, 0.5),
		"chest": Vector2(0.48, 0.33),
		"chest_w": 0.08,
		"eyes": [[0.459, 0.2035, 0.487, 0.205, 0.198, 0.213], [0.523, 0.21, 0.5685, 0.21, 0.2055, 0.2228]],
		"bones": [[0.35, 0.2, 0.25, 0.65, 0.07, 0.015, 1.0, 0], [0.25, 0.75, 0.15, 0.85, 0.1, 0.015, 0.8, 1], [0.75, 0.75, 0.82, 0.85, 0.1, 0.015, 0.8, 2]],
		"glows": [[0.45, 0.35, 0.03]],
		"glow_color": Color(0.4, 0.9, 1.0)},
	"res://art/characters/heroes/mora/char/mora_char_stage1.png": {
		"head": Vector3(0.6, 0.13, 0.06),
		"neck": Vector2(0.6, 0.19),
		"hips": Vector2(0.55, 0.47),
		"chest": Vector2(0.55, 0.27),
		"chest_w": 0.08,
		"eyes": [[0.5105, 0.114, 0.549, 0.12, 0.1103, 0.122], [0.596, 0.13, 0.629, 0.131, 0.1272, 0.137]],
		"bones": [[0.5, 0.15, 0.35, 0.55, 0.08, 0.02, 1.0, 0], [0.7, 0.15, 0.88, 0.55, 0.08, 0.02, 1.0, 1]],
		"floats": [[0.22, 0.08, 0.09, 0.008]],
		"glows": [[0.22, 0.08, 0.08], [0.6, 0.38, 0.06]],
		"glow_color": Color(0.7, 0.6, 1.0)},
	"res://art/characters/heroes/rumi/char/rumi_char_stage1.png": {
		"head": Vector3(0.74, 0.225, 0.055),
		"neck": Vector2(0.72, 0.29),
		"hips": Vector2(0.58, 0.55),
		"chest": Vector2(0.66, 0.36),
		"chest_w": 0.08,
		"eyes": [[0.7045, 0.221, 0.7355, 0.2255, 0.218, 0.228], [0.7585, 0.239, 0.7835, 0.2395, 0.2352, 0.2451]],
		"bones": [[0.42, 0.4, 0.2, 0.65, 0.1, 0.02, 0.9, 0], [0.75, 0.4, 0.95, 0.65, 0.1, 0.02, 0.9, 1], [0.52, 0.2, 0.45, 0.42, 0.06, 0.02, 1.1, 2]]},
	"res://art/characters/heroes/siv/char/siv_char_stage1.png": {
		"head": Vector3(0.57, 0.1, 0.06),
		"neck": Vector2(0.57, 0.16),
		"hips": Vector2(0.55, 0.42),
		"chest": Vector2(0.57, 0.24),
		"chest_w": 0.08,
		"eyes": [[0.459, 0.0837, 0.5, 0.091, 0.0827, 0.0943], [0.539, 0.099, 0.5675, 0.099, 0.0955, 0.1043]],
		"bones": [[0.43, 0.1, 0.2, 0.55, 0.08, 0.02, 1.0, 0], [0.7, 0.1, 0.85, 0.45, 0.06, 0.02, 1.0, 1]]},
	"res://art/characters/heroes/sven/char/sven_char_stage1.png": {
		"head": Vector3(0.47, 0.1, 0.06),
		"neck": Vector2(0.47, 0.16),
		"hips": Vector2(0.48, 0.42),
		"chest": Vector2(0.47, 0.25),
		"chest_w": 0.09,
		"eyes": [[0.415, 0.15, 0.4485, 0.152, 0.1475, 0.155], [0.5, 0.1485, 0.5415, 0.1465, 0.145, 0.1525]],
		"bones": [[0.35, 0.08, 0.32, 0.22, 0.05, 0.02, 1.1, 0], [0.6, 0.08, 0.62, 0.22, 0.05, 0.02, 1.1, 1]]},
	# ---- 19 November 2026 heroes
	"res://art/characters/heroes/aura/char/aura_char_stage1.png": {
		"head": Vector3(0.415, 0.14, 0.062),
		"neck": Vector2(0.44, 0.215),
		"hips": Vector2(0.47, 0.5),
		"chest": Vector2(0.4, 0.31),
		"chest_w": 0.07,
		"eyes": [[0.347, 0.166, 0.377, 0.159, 0.1555, 0.1685], [0.436, 0.139, 0.476, 0.134, 0.13, 0.147]],
		"lid": ["res://art/lids/aura_char_stage1_lid.png", 0.30596, 0.10083, 0.22383, 0.09],
		"lid_reach": 0.6,
		"glows": [[0.62, 0.065, 0.03], [0.55, 0.68, 0.04], [0.62, 0.37, 0.04]],
		"glow_color": Color(0.4, 0.85, 1.0),
		"bones": [[0.3, 0.15, 0.12, 0.55, 0.06, 0.029, 0.9, 0], [0.56, 0.15, 0.8, 0.55, 0.05, 0.029, 0.9, 1], [0.3, 0.55, 0.12, 0.88, 0.08, 0.0217, 0.8, 2], [0.6, 0.58, 0.85, 0.9, 0.08, 0.0217, 0.8, 3], [0.85, 0.35, 0.95, 0.05, 0.05, 0.008, 0.7, 4]]},
	"res://art/characters/heroes/fuji/char/fuji_char_stage1.png": {
		"head": Vector3(0.53, 0.18, 0.06),
		"neck": Vector2(0.55, 0.26),
		"hips": Vector2(0.55, 0.6),
		"chest": Vector2(0.52, 0.4),
		"chest_w": 0.07,
		"eyes": [[0.465, 0.164, 0.49, 0.1655, 0.1597, 0.1702], []],
		"lid": ["res://art/lids/fuji_char_stage1_lid.png", 0.43529, 0.14167, 0.08382, 0.04667],
		"lid_reach": 0.6,
		"bones": [[0.46, 0.12, 0.4, 0.35, 0.05, 0.0217, 0.9, 0], [0.62, 0.12, 0.75, 0.38, 0.06, 0.0217, 0.9, 1], [0.88, 0.75, 0.92, 0.05, 0.04, 0.005, 0.6, 2]]},
	"res://art/characters/heroes/kyra/char/kyra_char_stage1.png": {
		"head": Vector3(0.5, 0.24, 0.075),
		"neck": Vector2(0.5, 0.33),
		"hips": Vector2(0.5, 0.68),
		"chest": Vector2(0.5, 0.48),
		"chest_w": 0.09,
		"eyes": [[0.411, 0.228, 0.469, 0.23, 0.221, 0.241], [0.553, 0.234, 0.604, 0.231, 0.226, 0.241]],
		"lid": ["res://art/lids/kyra_char_stage1_lid.png", 0.38031, 0.18667, 0.24497, 0.08833],
		"lid_reach": 0.6,
		"glows": [[0.23, 0.69, 0.05], [0.7, 0.81, 0.03], [0.86, 0.58, 0.04]],
		"glow_color": Color(0.3, 1.0, 0.5),
		"bones": [[0.38, 0.15, 0.1, 0.7, 0.08, 0.029, 0.8, 0], [0.62, 0.15, 0.9, 0.7, 0.08, 0.029, 0.8, 1]]},
	"res://art/characters/heroes/sharas/char/sharas_char_stage1.png": {
		"head": Vector3(0.44, 0.18, 0.05),
		"neck": Vector2(0.45, 0.24),
		"hips": Vector2(0.48, 0.47),
		"chest": Vector2(0.5, 0.33),
		"chest_w": 0.07,
		"eyes": [],
		"bones": [[0.5, 0.25, 0.95, 0.45, 0.07, 0.029, 0.9, 0], [0.52, 0.3, 0.85, 0.55, 0.06, 0.029, 0.8, 1], [0.2, 0.1, 0.08, 0.7, 0.05, 0.004, 0.5, 2], [0.65, 0.6, 0.85, 0.75, 0.05, 0.005, 0.5, 3]]},
	"res://art/characters/heroes/toka/char/toka_char_stage1.png": {
		"head": Vector3(0.47, 0.24, 0.085),
		"neck": Vector2(0.47, 0.33),
		"hips": Vector2(0.56, 0.63),
		"chest": Vector2(0.5, 0.48),
		"chest_w": 0.09,
		"eyes": [[0.4, 0.216, 0.447, 0.221, 0.196, 0.234], [0.491, 0.233, 0.533, 0.24, 0.216, 0.253]],
		"lid": ["res://art/lids/toka_char_stage1_lid.png", 0.32454, 0.13083, 0.28348, 0.18583],
		"lid_reach": 0.45,
		"lid_slide": 0,
		"bones": [[0.36, 0.2, 0.18, 0.4, 0.08, 0.029, 1.0, 0], [0.62, 0.2, 0.7, 0.38, 0.06, 0.029, 1.0, 1], [0.68, 0.3, 0.7, 0.08, 0.05, 0.01, 0.8, 2], [0.65, 0.62, 0.92, 0.42, 0.06, 0.01, 0.8, 3]]},
	"res://art/characters/heroes/tora/char/tora_char_stage1.png": {
		"head": Vector3(0.585, 0.2, 0.05),
		"neck": Vector2(0.58, 0.26),
		"hips": Vector2(0.52, 0.48),
		"chest": Vector2(0.55, 0.33),
		"chest_w": 0.07,
		"eyes": [[0.5534, 0.18, 0.5876, 0.176, 0.1725, 0.1835], [0.641, 0.17, 0.677, 0.165, 0.1615, 0.1725]],
		"lid": ["res://art/lids/tora_char_stage1_lid.png", 0.52687, 0.1425, 0.17612, 0.06],
		"lid_reach": 0.6,
		"bones": [[0.6, 0.2, 0.8, 0.55, 0.06, 0.029, 0.9, 0], [0.3, 0.45, 0.2, 0.75, 0.08, 0.0217, 0.7, 1], [0.85, 0.7, 0.68, 0.95, 0.04, 0.005, 0.6, 2]]},
	"res://art/characters/heroes/tsundae/char/tsundae_char_stage1.png": {
		"head": Vector3(0.555, 0.13, 0.055),
		"neck": Vector2(0.565, 0.19),
		"hips": Vector2(0.55, 0.45),
		"chest": Vector2(0.55, 0.26),
		"chest_w": 0.07,
		"eyes": [[0.489, 0.119, 0.53, 0.121, 0.1145, 0.128], [0.5739, 0.131, 0.6061, 0.136, 0.1265, 0.1405]],
		"lid": ["res://art/lids/tsundae_char_stage1_lid.png", 0.45342, 0.09083, 0.1941, 0.07417],
		"glows": [[0.22, 0.25, 0.07]],
		"glow_color": Color(0.4, 0.6, 1.0),
		"bones": [[0.4, 0.1, 0.14, 0.7, 0.07, 0.029, 0.8, 0], [0.71, 0.15, 0.94, 0.62, 0.045, 0.029, 0.8, 1], [0.5, 0.05, 0.4, 0.02, 0.04, 0.029, 1.0, 2]]},
	"res://art/characters/heroes/vila/char/vila_char_stage1.png": {
		"head": Vector3(0.43, 0.1, 0.05),
		"neck": Vector2(0.44, 0.16),
		"hips": Vector2(0.5, 0.46),
		"chest": Vector2(0.47, 0.27),
		"chest_w": 0.07,
		"eyes": [[], [0.386, 0.0885, 0.416, 0.0865, 0.0835, 0.092]],
		"lid": ["res://art/lids/vila_char_stage1_lid.png", 0.35728, 0.06833, 0.08738, 0.03833],
		"lid_reach": 0.6,
		"bones": [[0.15, 0.15, 0.02, 0.3, 0.08, 0.029, 0.7, 0], [0.8, 0.15, 0.95, 0.25, 0.08, 0.029, 0.7, 1], [0.6, 0.12, 0.72, 0.4, 0.05, 0.0217, 0.9, 2], [0.8, 0.55, 0.98, 0.7, 0.04, 0.029, 1.0, 3]]},
	"res://art/characters/heroes/yumi/char/yumi_char_stage1.png": {
		"head": Vector3(0.43, 0.2, 0.06),
		"neck": Vector2(0.45, 0.27),
		"hips": Vector2(0.45, 0.52),
		"chest": Vector2(0.44, 0.36),
		"chest_w": 0.07,
		"eyes": [],
		"bones": [[0.35, 0.2, 0.25, 0.6, 0.06, 0.0217, 0.8, 0], [0.55, 0.2, 0.85, 0.9, 0.08, 0.0217, 0.7, 1], [0.36, 0.1, 0.3, 0.01, 0.04, 0.034, 1.2, 2], [0.42, 0.1, 0.42, 0.01, 0.04, 0.034, 1.2, 3], [0.7, 0.2, 0.78, 0.1, 0.1, 0.005, 0.6, 4]]},
}

## Pivot rig (hero or enemy) for the art shown, or {}.
static func char_rig(tex: Texture2D) -> Dictionary:
	if tex == null:
		return {}
	var p := tex.resource_path
	var r: Dictionary = _rig_for(p)
	if not r.is_empty():
		return r
	# alternate expression of a rigged outfit (same pose): reuse the body rig, no blink (eyes differ)
	if not _alt_rig.has(p):
		var base := str(_inter_base().get(p, ""))
		if base == "":
			var re := RegEx.create_from_string("_(a|b|c|alt\\d+)\\.png$")
			base = re.sub(p, ".png")
		var br: Dictionary = _rig_for(base) if base != p else {}
		if not br.is_empty():
			br = br.duplicate()
			br["eyes"] = []
		_alt_rig[p] = br
	return _alt_rig[p]

static var _alt_rig: Dictionary = {}
static var _form_rigs: Dictionary = {}
static var _inter_map: Dictionary = {}

static func _rig_for(p: String) -> Dictionary:
	if ENEMY_RIGS.has(p):
		return ENEMY_RIGS[p]
	if HERO_RIGS.has(p):
		return HERO_RIGS[p]
	return form_rigs().get(p, {})

## Pivot rigs for the other outfits / forms and for the 15 Nov enemies (data/char_rigs.json; new rigs are
## measured per art, checked with tools/rig_preview.gd + rig_face.gd and merged by tools/merge_dev_rigs.py). JSON arrays become the Vector/Color types the CharRig shader expects.
static func form_rigs() -> Dictionary:
	if _form_rigs.is_empty():
		_form_rigs["_loaded"] = {}
		var f := FileAccess.open("res://data/char_rigs.json", FileAccess.READ)
		if f:
			var parsed: Variant = JSON.parse_string(f.get_as_text())
			if parsed is Dictionary:
				for k in (parsed as Dictionary).keys():
					var src: Dictionary = parsed[k]
					var r: Dictionary = src.duplicate(true)
					var hd: Array = src.get("head", [0.5, 0.15, 0.05])
					r["head"] = Vector3(hd[0], hd[1], hd[2])
					for key in ["neck", "hips", "chest"]:
						var v: Array = src.get(key, [0.5, 0.3])
						r[key] = Vector2(v[0], v[1])
					if src.has("glow_color"):
						var c: Array = src["glow_color"]
						r["glow_color"] = Color(c[0], c[1], c[2])
					if src.has("skin_hint"):
						# face skin tone picked by hand for blushing faces (the cheek ring would pick the blush)
						var sh: Array = src["skin_hint"]
						r["skin_hint"] = Color(sh[0], sh[1], sh[2], 1.0)
					if src.has("blush"):
						var bl: Array = src["blush"]
						r["blush"] = Color(bl[0], bl[1], bl[2], bl[3])
					_form_rigs[str(k)] = r
	return _form_rigs

## interaction (alternate expression) art path → its outfit's base art path
static func _inter_base() -> Dictionary:
	if _inter_map.is_empty():
		_inter_map["_loaded"] = ""
		for group in ["heroes", "enemies"]:
			for e in (_db().get(group, {}) as Dictionary).values():
				var states: Dictionary = (e as Dictionary).get("char_states", {})
				for st in states.values():
					var base := str((st as Dictionary).get("base", ""))
					for q in (st as Dictionary).get("interactions", []):
						_inter_map[str(q)] = base
	return _inter_map

static func enemy_rig(tex: Texture2D) -> Dictionary:
	return {} if tex == null else ENEMY_RIGS.get(tex.resource_path, {})


static var _auto_rig: Dictionary = {}

## Hand-made rig if there is one, else the automatic 2.5D depth (art/depth/<name>_depth.png).
static func live_rig(tex: Texture2D) -> Dictionary:
	if tex == null:
		return {}
	var p := tex.resource_path
	if LIVE_RIGS.has(p):
		return LIVE_RIGS[p]
	if not char_rig(tex).is_empty():
		return {}   # pivot-rigged art: CharRig animates it instead of the depth tilt
	if not (p.contains("/heroes/") or p.contains("/enemies/")):
		return {}
	if not _auto_rig.has(p):
		var dp := "res://art/depth/%s_depth.png" % p.get_file().get_basename()
		_auto_rig[p] = {"depth": dp, "generic": true, "strength": 0.011, "chest": Vector2(0.5, 0.36)} if ResourceLoader.exists(dp) else {}
	return _auto_rig[p]

## Each hero's own backdrop (her realm). New files dropped into this folder as bg_<hero id>.jpg are picked up
## automatically; a hero without one falls back to the map of her element.
const HERO_BG_DIR := "res://backround image/new backround hero/hero_backgrounds/"

static func hero_bg_path(id: String) -> String:
	id = base_id(id)
	for suffix in ["", "_special_skin"]:
		var p := "%sbg_%s%s.jpg" % [HERO_BG_DIR, id, suffix]
		if ResourceLoader.exists(p):
			return p
	return ""

static func has_hero_bg(id: String) -> bool:
	return hero_bg_path(id) != ""

## Background key for a hero: usable anywhere a bg key is (set_bg, dialogue, DB.bg).
static func hero_bg_key(id: String) -> String:
	return "hero:" + base_id(id)

static func bg(key: String) -> Texture2D:
	if key.begins_with("hero:"):
		var hid := key.substr(5)
		var hp := hero_bg_path(hid)
		if hp != "":
			return tex(hp)
		key = str(ELEM_BG.get(ELEMENT_GROUP.get(element_of(hid), "LIGHT"), "lobby"))
	return tex(BG.get(key, BG["lobby"]))

static func _db() -> Dictionary:
	if _json.is_empty():
		var f := FileAccess.open("res://data/character_database.json", FileAccess.READ)
		if f:
			var parsed: Variant = JSON.parse_string(f.get_as_text())
			if parsed is Dictionary:
				_json = parsed
	return _json

static func _entry(id: String) -> Dictionary:
	var d := _db()
	if d.get("heroes", {}).has(id):
		return d["heroes"][id]
	return d.get("enemies", {}).get(id, {})

static func _state_sort_key(k: String) -> String:
	# stage1..stageN first, then evo1..evoN, then special
	if k.begins_with("stage"):
		return "0" + k.substr(5).pad_zeros(2)
	if k.begins_with("evo"):
		return "1" + k.substr(3).pad_zeros(2)
	return "2" + k

## Ordered list of full-art paths (the "skins"/art tiers) for a hero or enemy.
## art_list() probes the disk (ResourceLoader.exists) for every outfit, ~1.6 ms a call; hero data never
## changes at runtime, so the result is cached (a copy is returned so callers may modify it).
static var _art_list_cache: Dictionary = {}

static func art_list(id: String) -> Array:
	if not _art_list_cache.has(id):
		_art_list_cache[id] = _art_list_scan(id)
	return (_art_list_cache[id] as Array).duplicate()

## Path of an outfit's art (same pick as art()), without loading it.
static func art_path(id: String, index: int = 0) -> String:
	id = base_id(id)
	var pv := _private_override(id, index)
	if pv != "":
		return pv
	var cf := costume_form_def(id, index)
	if not cf.is_empty():
		return str(cf["base"])
	var l := art_list(id)
	if l.is_empty():
		return ""
	return str(l[clampi(index, 0, l.size() - 1)])

static func tex_loaded(path: String) -> bool:
	return _tex_cache.has(path)

static func portrait_path(id: String) -> String:
	var p := str(_entry(id).get("portrait", ""))
	if p != "" and ResourceLoader.exists(p):
		return p
	return art_path(id, 0)

## True when art(id, index) would not hit the disk.
static func art_ready(id: String, index: int = 0) -> bool:
	return tex_loaded(art_path(id, index))

## True when face(id, skin) would not hit the disk.
static func face_ready(id: String, skin: int = -1) -> bool:
	id = base_id(id)
	if _tex_cache.has("face:%s:%d" % [id, skin]):
		return true
	return tex_loaded(portrait_path(id) if skin < 0 else art_path(id, skin))

static func _art_list_scan(id: String) -> Array:
	var states: Dictionary = _entry(id).get("char_states", {})
	var keys: Array = states.keys()
	keys.sort_custom(func(a, b): return _state_sort_key(a) < _state_sort_key(b))
	var out: Array = []
	for k in keys:
		if k == "lobby":
			continue   # lobby pose is not an outfit
		var p: String = str(states[k].get("base", ""))
		if p != "" and has_res(p):
			out.append(p)
	if out.is_empty():
		var portrait := str(_entry(id).get("portrait", ""))
		if portrait != "":
			out.append(portrait)
	return out

## Private Room interactions (room.gd action bar): label, reaction lines, bond EXP (x2 in her favourite room).
const ROOM_ACTIONS := [
	{"id": "pat", "label": "PAT", "bond": 6, "lines": ["Mm... a little more.", "W-why are you patting me?", "...That's nice. Don't stop yet."]},
	{"id": "hands", "label": "HANDS", "bond": 6, "lines": ["Your hand is warm.", "Don't let go, okay?", "Just for a moment... like this."]},
	{"id": "tickle", "label": "TICKLE", "bond": 5, "lines": ["Hey! Stop it! Haha!", "Th-that tickles! Commander!", "You're unfair! Hahaha!"]},
	{"id": "whisper", "label": "WHISPER", "bond": 7, "lines": ["...Really? You mean that?", "Say it again. Quietly.", "That stays our secret."]},
	{"id": "cheer", "label": "CHEER", "bond": 5, "lines": ["Thanks. I feel better already.", "Then I'll do my best for you!", "Watch me shine, Commander."]},
	{"id": "snack", "label": "SNACK", "bond": 5, "lines": ["Mmm! Delicious!", "You brought this just for me?", "Here, you have half."]},
]
const ROOM_ACTION_CAP := 12   # rewarded interactions per day (they still play after that, without bond)

## Costume (special skin) forms: [{"base", "interactions", "kind": "stage"|"evo", "n"}] (tools/costume_forms.py).
## Which one shows is the hero's chosen costume form (Game.costume_form), unlocked by her rank.
static func special_forms(id: String, index: int = -1) -> Array:
	var bid := base_id(id)
	if index >= 0 and index == special2_index(bid):
		return _entry(bid).get("special2_forms", [])
	return _entry(bid).get("special_forms", [])

## The costume form to show when outfit `index` is a special skin, else {}.
static func costume_form_def(id: String, index: int) -> Dictionary:
	if not is_special_skin(id, index):
		return {}
	var f := special_forms(id, index)
	if f.is_empty():
		return {}
	return f[clampi(_costume_form(id, index), 0, f.size() - 1)]

## Game.private_override(id, index) without naming the autoload: the private outfit path while it is worn.
static func _private_override(id: String, index: int) -> String:
	var ml := Engine.get_main_loop() as SceneTree
	var g: Node = ml.root.get_node_or_null("Game") if ml else null
	return str(g.call("private_override", id, index)) if g and g.has_method("private_override") else ""

## Game.costume_form(id, index) without naming the autoload (db.gd also compiles where "Game" is not a global).
static func _costume_form(id: String, index: int = -1) -> int:
	var ml := Engine.get_main_loop() as SceneTree
	var g: Node = ml.root.get_node_or_null("Game") if ml else null
	return int(g.call("costume_form", id, index)) if g and g.has_method("costume_form") else 0

static func costume_form_label(fm: Dictionary) -> String:
	return ("Evolution %d" if str(fm["kind"]) == "evo" else "Stage %d") % int(fm["n"])

## Dedicated lobby pose (e.g. *_char_loby.png), or null.
static func lobby_art(id: String) -> Texture2D:
	var st: Dictionary = _entry(base_id(id)).get("char_states", {}).get("lobby", {})
	var p := str(st.get("base", ""))
	return tex(p) if p != "" and has_res(p) else null

## Alternate expression (the "a" variants) for an outfit, or null.
static func alt_art(id: String, index: int = 0) -> Texture2D:
	if _private_override(base_id(id), index) != "":
		return null   # the private outfit has no alternate expressions
	var cf := costume_form_def(id, index)
	if not cf.is_empty():
		for p in cf.get("interactions", []):
			if has_res(str(p)):
				return tex(str(p))
		return null
	var states: Dictionary = _entry(base_id(id)).get("char_states", {})
	var keys: Array = states.keys().filter(func(k): return k != "lobby")
	keys.sort_custom(func(a, b): return _state_sort_key(a) < _state_sort_key(b))
	if keys.is_empty():
		return null
	var inter: Array = states[keys[clampi(index, 0, keys.size() - 1)]].get("interactions", [])
	for p in inter:
		if has_res(str(p)):
			return tex(str(p))
	return null

## Every alternate expression of an outfit (paths), in order.
static func alt_arts(id: String, index: int = 0) -> Array:
	var cf := costume_form_def(id, index)
	if not cf.is_empty():
		return (cf.get("interactions", []) as Array).filter(func(q): return has_res(str(q)))
	var states: Dictionary = _entry(base_id(id)).get("char_states", {})
	var keys: Array = states.keys().filter(func(k): return k != "lobby")
	keys.sort_custom(func(a, b): return _state_sort_key(a) < _state_sort_key(b))
	if keys.is_empty():
		return []
	return states[keys[clampi(index, 0, keys.size() - 1)]].get("interactions", []).filter(func(q): return has_res(str(q)))

static func art(id: String, index: int = 0) -> Texture2D:
	id = base_id(id)
	var pv := _private_override(id, index)
	if pv != "":
		return tex(pv)
	var cf := costume_form_def(id, index)
	if not cf.is_empty():
		return tex(str(cf["base"]))
	var l := art_list(id)
	if l.is_empty():
		return null
	return tex(l[clampi(index, 0, l.size() - 1)])

static func portrait(id: String) -> Texture2D:
	var p := str(_entry(id).get("portrait", ""))
	if p != "" and ResourceLoader.exists(p):
		return tex(p)
	return art(id, 0)

## Square-ish face crop of the portrait for cards and icons.
static func face(id: String, skin: int = -1) -> Texture2D:
	id = base_id(id)
	var key := "face:%s:%d" % [id, skin]
	if _tex_cache.has(key):
		return _tex_cache[key]
	var base: Texture2D = portrait(id) if skin < 0 else art(id, skin)
	if base == null:
		return null
	var w := float(base.get_width())
	var h := float(base.get_height())
	var at := AtlasTexture.new()
	at.atlas = base
	# full-body art: precomputed head crop (tools/gen_face_crops.py); chest-up portraits: top-centre crop
	var fc: Array = _face_crops().get(base.resource_path, [])
	if fc.size() == 4:
		at.region = Rect2(float(fc[0]) * w, float(fc[1]) * h, float(fc[2]) * w, float(fc[3]) * h)
	else:
		var side := minf(w * 0.78, h * 0.62)
		at.region = Rect2((w - side) * 0.5, h * 0.03, side, side * 1.15)
	_tex_cache[key] = at
	return at

## Head-and-chest crop for tall cards (hero cards): the face crop widened around the head.
## Chest-up portraits without a precomputed crop use the same region as face().
static func bust(id: String, skin: int = -1) -> Texture2D:
	id = base_id(id)
	var key := "bust:%s:%d" % [id, skin]
	if _tex_cache.has(key):
		return _tex_cache[key]
	var base: Texture2D = portrait(id) if skin < 0 else art(id, skin)
	if base == null:
		return null
	var fc: Array = _face_crops().get(base.resource_path, [])
	if fc.size() != 4:
		var f := face(id, skin)
		_tex_cache[key] = f
		return f
	var w := float(base.get_width())
	var h := float(base.get_height())
	var fx := float(fc[0]) * w
	var fy := float(fc[1]) * h
	var fw := float(fc[2]) * w
	var cx := fx + fw * 0.5
	var bw := minf(w, fw * 2.1)
	var bh := minf(h, bw * 1.4)
	var bx := clampf(cx - bw * 0.5, 0.0, w - bw)
	var by := clampf(fy - fw * 0.12, 0.0, h - bh)
	var at := AtlasTexture.new()
	at.atlas = base
	at.region = Rect2(bx, by, bw, bh)
	_tex_cache[key] = at
	return at

## Centre of the face in an illustration, as a fraction of its size (x, y), plus the face width fraction (z).
## Used to frame close-ups (ultimate cut-in, avatars) on the face instead of the middle of the picture.
static func face_focus(tex: Texture2D) -> Vector3:
	if tex == null:
		return Vector3(0.5, 0.2, 0.3)
	var fc: Array = _face_crops().get(tex.resource_path, [])
	if fc.size() == 4:
		return Vector3(float(fc[0]) + float(fc[2]) * 0.5, float(fc[1]) + float(fc[3]) * 0.5, float(fc[2]))
	return Vector3(0.5, 0.2, 0.3)

## Half-body crop of a full art for picker cards (Formation / Battle Prep), normalised on the HEAD so every
## card shows the head at the same size and place whatever the pose: crop width = BUST_K x head radius
## (pivot rig "head" [x, y, r], r in art-height units), head centre at BUST_HEAD_Y of the crop height,
## horizontally on the eyes (rig "eyes") or the head. Arts without a rig fall back to the face crop.
## Calibrated on Morana / Sven / Abadonia (tools/bust_calib.gd). `aspect` = h / w. Cached per texture + aspect.
const BUST_K := 5.5
const BUST_HEAD_Y := 0.24
static var _bust_cache: Dictionary = {}
static func bust_tex(t: Texture2D, aspect: float = 1.2) -> Texture2D:
	if t == null:
		return null
	var key := "%s|%.2f" % [t.resource_path, aspect]
	if _bust_cache.has(key):
		return _bust_cache[key]
	var ts := t.get_size()
	var r := char_rig(t)
	var hv: Variant = r.get("head", null)
	var hr := 0.0
	var cx := 0.0
	var cy := 0.0
	if hv is Vector3 or (hv is Array and (hv as Array).size() >= 3):
		var hx := float(hv.x) if hv is Vector3 else float(hv[0])
		var hy := float(hv.y) if hv is Vector3 else float(hv[1])
		var hz := float(hv.z) if hv is Vector3 else float(hv[2])
		hr = hz * ts.y
		cx = hx * ts.x
		cy = hy * ts.y
		var exs: Array = []
		for e in r.get("eyes", []):
			var ea: Array = Array(e)
			if ea.size() >= 4:
				exs.append(float(ea[0]))
				exs.append(float(ea[2]))
		if not exs.is_empty():
			cx = (float(exs.max()) + float(exs.min())) * 0.5 * ts.x
	else:
		var ff := face_focus(t)
		hr = 0.24 * clampf(ff.z, 0.08, 0.6) * ts.x
		cx = ff.x * ts.x
		cy = ff.y * ts.y
	var w := minf(ts.x, hr * BUST_K)
	var h := w * aspect
	if h > ts.y:
		h = ts.y
		w = h / aspect
	var x := clampf(cx - w * 0.5, 0.0, ts.x - w)
	var y := clampf(cy - h * BUST_HEAD_Y, 0.0, ts.y - h)
	var at := AtlasTexture.new()
	at.atlas = t
	at.region = Rect2(x, y, w, h)
	at.filter_clip = true
	_bust_cache[key] = at
	return at

## Forget cached crops of a texture path (deferred art arrived: the stand-in crop must not stay).
static func bust_forget(path: String) -> void:
	for k in _bust_cache.keys():
		if str(k).begins_with(path + "|"):
			_bust_cache.erase(k)

static var _face_crop_json: Dictionary = {}
static var _face_crop_loaded := false

static func _face_crops() -> Dictionary:
	if not _face_crop_loaded:
		_face_crop_loaded = true
		if FileAccess.file_exists("res://data/face_crops.json"):
			var d = JSON.parse_string(FileAccess.get_file_as_string("res://data/face_crops.json"))
			if d is Dictionary:
				_face_crop_json = d
	return _face_crop_json

## Wide head-and-shoulders crop for battle cut-ins. Finds the top of the
## visible figure from the image alpha so tall/short art both frame the face.
static func cutin(id: String) -> Texture2D:
	var key := "cutin:" + id
	if _tex_cache.has(key):
		return _tex_cache[key]
	var base := art(id, 0)
	if base == null:
		return null
	var img := base.get_image()
	var w := float(base.get_width())
	var h := float(base.get_height())
	var top := 0.0
	if img != null:
		if img.is_compressed():
			img = img.duplicate()
			img.decompress()
		var found := false
		for yi in range(0, img.get_height(), maxi(1, img.get_height() / 120)):
			for xi in range(int(img.get_width() * 0.25), int(img.get_width() * 0.75), maxi(1, img.get_width() / 60)):
				if img.get_pixel(xi, yi).a > 0.5:
					top = float(yi) / img.get_height() * h
					found = true
					break
			if found:
				break
	var ch := minf(h - top, w * 0.5)
	var at := AtlasTexture.new()
	at.atlas = base
	at.region = Rect2(0, top + h * 0.02, w, ch)
	_tex_cache[key] = at
	return at

## Loads the illustrations a battle will show for this unit: the action-banner face, the cut-in crop
## (boss / area skills) and the full art of an SSR ally's ultimate — same rule as battle.gd uses to trigger
## them — so the fight never stalls on a full-size texture load. Already-loaded art costs nothing.
static func warm_battle_art(id: String, ally: bool, boss: bool, skin: int = 0) -> void:
	face(id)
	var ult := ally and not boss and rarity_at_least(id, "SSR")
	if ult or boss or str(skill_of(id).get("shape", "single")) in ["all", "square", "x"]:
		cutin(id)
		if ult:
			art(id, skin)
			if has_hero_bg(id):
				bg(hero_bg_key(id))   # the realm behind her ultimate

## Chibi battle sprite. Evolved sprite unlocks at 5★.
static func sprite(id: String, star: int = 1, skin: int = -1) -> Texture2D:
	var p := sprite_path(id, star, skin)
	return tex(p) if p != "" else art(id, 0)

## Path of the battle sprite sprite() shows ("" when the full art stands in).
static func sprite_path(id: String, star: int = 1, skin: int = -1) -> String:
	if is_special_skin(id, skin):
		var s2 := skin == special2_index(id)
		var sp := str(_entry(id).get("special2_sprite" if s2 else "special_sprite", ""))
		var spe := str(_entry(id).get("special2_sprite_evo" if s2 else "special_sprite_evo", ""))
		var cfs := special_forms(id, skin)
		if not cfs.is_empty():
			# costume with forms: evolution forms use the evolved sprite, stage n the n-th sprite when there is one
			var cf: Dictionary = cfs[clampi(_costume_form(id, skin), 0, cfs.size() - 1)]
			if str(cf["kind"]) == "evo" and spe != "" and has_res(spe):
				sp = spe
			elif int(cf["n"]) >= 2:
				var tag := "_special2" if s2 else "_special"
				var spn := sp.replace(tag + ".png", "%s_%d.png" % [tag, int(cf["n"])])
				if has_res(spn) and spn != spe:
					sp = spn
		elif star >= 5 and spe != "" and has_res(spe):
			sp = spe
		if sp != "" and has_res(sp):
			return sp
	var sprites: Array = _entry(id).get("sprites", [])
	var base_list: Array = []
	var evo_list: Array = []
	for s in sprites:
		var p := str(s)
		if not has_res(p):
			continue
		if p.contains("_evo") or p.contains("_special"):
			evo_list.append(p)
		else:
			base_list.append(p)
	base_list.sort()
	evo_list.sort()
	if star >= 5 and not evo_list.is_empty():
		return str(evo_list[0])
	if not base_list.is_empty():
		return str(base_list[0])
	if not evo_list.is_empty():
		return str(evo_list[0])
	return ""

## A hero's battle sprites in unlock order: the Lv1 form first, then later stage forms, then evolutions
## (special-outfit sprites are left out). Used by the Commander avatar picker.
static func sprite_forms(id: String) -> Array:
	var base_list: Array = []
	var evo_list: Array = []
	for s in _entry(id).get("sprites", []):
		var p := str(s)
		if not has_res(p) or p.contains("_special"):
			continue
		if p.contains("_evo"):
			evo_list.append(p)
		else:
			base_list.append(p)
	base_list.sort()
	evo_list.sort()
	return base_list + evo_list

## Star a sprite form needs: Lv1 form always, later stage forms at 4 stars, evolutions at 5.
static func sprite_form_star(id: String, form: int) -> int:
	if form <= 0:
		return 0
	var l := sprite_forms(id)
	if form >= l.size():
		return 99
	return 5 if str(l[form]).contains("_evo") else 4

static func boss_sprite(id: String) -> Texture2D:
	var p := boss_sprite_path(id)
	return tex(p) if p != "" else art(id, 0)

static func boss_sprite_path(id: String) -> String:
	for s in _entry(id).get("sprites", []):
		if str(s).contains("_evo") and has_res(str(s)):
			return str(s)
	return sprite_path(id)

static var _atk_json: Dictionary = {}
static var _atk_read := false
static var _atk_cache: Dictionary = {}

## Attack animation for a battle sprite (data/attack_anims.json, made by tools/import_attack_sprites.py from the
## owner's GIF/APNG files): {"frames": [Texture2D], "ms": [frame ms], "box": [..], "sbox": [..]}, or {} when the
## sprite has none or its frames are still downloading (web deferred evolution art) - the static sprite is used then.
static func attack_anim(sprite_res: String) -> Dictionary:
	if sprite_res == "":
		return {}
	if _atk_cache.has(sprite_res):
		return _atk_cache[sprite_res]
	if not _atk_read:
		_atk_read = true
		if FileAccess.file_exists("res://data/attack_anims.json"):
			var m: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/attack_anims.json"))
			if m is Dictionary:
				_atk_json = m
	var e: Dictionary = _atk_json.get(sprite_res, {})
	if e.is_empty() or waiting(sprite_res):
		return {}
	var frames: Array = []
	for f in e.get("frames", []):
		if waiting(str(f)) or not ResourceLoader.exists(str(f)):
			return {}   # not cached: try again once the pack is in
		frames.append(tex(str(f)))
	var out := {"frames": frames, "ms": e.get("ms", []), "box": e.get("box", [0, 0, 1, 1]), "sbox": e.get("sbox", [0, 0, 1, 1])}
	_atk_cache[sprite_res] = out
	return out

# ----------------------------------------------------------------- hero info

static func hero_ids() -> Array:
	var ids: Array = HEROES.keys()
	ids.sort_custom(func(a, b):
		var ra: int = -rarity_rank(str(HEROES[a]["rarity"]))
		var rb: int = -rarity_rank(str(HEROES[b]["rarity"]))
		return a < b if ra == rb else ra < rb)
	return ids

static func name_of(id: String) -> String:
	if id == "nar":
		return ""
	if id.begins_with("mirror:"):
		return "Mirror " + name_of(id.substr(7)).split(" ")[0]
	if id.begins_with("hollow:"):
		return "Hollow " + name_of(id.substr(7)).split(" ")[0]
	if id.begins_with("echo:"):
		return "Echo of " + name_of(id.substr(5)).split(" ")[0]
	if id.begins_with("ashen:"):
		return "Ashen " + name_of(id.substr(6)).split(" ")[0]
	if id.begins_with("feral:"):
		return "Feral " + name_of(id.substr(6)).split(" ")[0]
	if id.begins_with("frost:"):
		return "Frostbound " + name_of(id.substr(6)).split(" ")[0]
	if id.begins_with("dream:"):
		return "Dreambound " + name_of(id.substr(6)).split(" ")[0]
	if id.begins_with("jade:"):
		return "Masked " + name_of(id.substr(5)).split(" ")[0]
	var e := _entry(id)
	return str(e.get("display_name", id.capitalize()))

static func title_of(id: String) -> String:
	return str(_entry(id).get("title", ""))

static func element_of(id: String) -> String:
	return str(_entry(id).get("element", "LIGHT"))

static func theme_color(id: String) -> Color:
	if id.begins_with("mirror:"):
		return Color("#7a3cc8")
	if id.begins_with("hollow:"):
		return Color("#1f8a9a")
	if id.begins_with("echo:"):
		return Color("#9a8550")
	if id.begins_with("ashen:"):
		return Color("#8a3a20")
	if id.begins_with("feral:"):
		return Color("#9a2a1f")
	if id.begins_with("frost:"):
		return Color("#3f7fb8")
	if id.begins_with("dream:"):
		return Color("#b05fc0")
	if id.begins_with("jade:"):
		return Color("#2f9a6a")
	var c := str(_entry(id).get("theme_color", ""))
	if c != "":
		return Color(c)
	return ELEMENT_COLOR.get(element_of(id), Color("#a98cff"))

static func rarity_of(id: String) -> String:
	return str(HEROES.get(id, {}).get("rarity", "R"))

static func role_of(id: String) -> String:
	if HEROES.has(id):
		return str(HEROES[id]["role"])
	return str(ENEMIES.get(id, {}).get("role", "WARRIOR"))

static func skill_of(id: String) -> Dictionary:
	if HEROES.has(id):
		return HEROES[id]["skill"]
	if not _enemy_skill.has(id):
		# enemies carry no written description: a copy gets one built from the skill's numbers
		var sk: Dictionary = (ENEMIES.get(id, {}).get("skill", {"name": "Strike", "aim": "front", "shape": "single", "mult": 1.0}) as Dictionary).duplicate()
		if not sk.has("desc"):
			sk["desc"] = skill_desc(sk)
		_enemy_skill[id] = sk
	return _enemy_skill[id]

static var _enemy_skill: Dictionary = {}

## Plain-English description of a skill from its data (aim, shape, multiplier and effects).
## Story chapters (0-based) whose enemy pool or boss includes this foe, in order.
static func chapters_with(id: String) -> Array:
	var out: Array = []
	for i in CHAPTERS.size():
		var chd: Dictionary = CHAPTERS[i]
		if (chd["pool"] as Array).has(id) or str(chd.get("boss", "")) == id:
			out.append(i)
	return out

static func skill_desc(sk: Dictionary) -> String:
	var txt := ""
	if str(sk.get("aim", "front")) == "ally_all":
		var parts: Array = []
		if sk.has("heal"):
			parts.append("Heals every ally for %d%% ATK" % int(round(float(sk["heal"]) * 100.0)))
		if sk.has("team_atk"):
			parts.append("raises allies' ATK by %d%%" % int(round(float(sk["team_atk"]) * 100.0)))
		if sk.has("shield_team"):
			parts.append("shields allies for %d%% Max HP" % int(round(float(sk["shield_team"]) * 100.0)))
		if sk.has("cleanse"):
			parts.append("cleanses debuffs")
		if parts.is_empty():
			return "Supports all allies."
		return ", ".join(parts).left(1).to_upper() + ", ".join(parts).substr(1) + "."
	var area: String = {"single": "one enemy", "line": "a whole row", "column": "a whole column", "pierce": "the target and the one behind it",
		"cross": "the target and its four neighbours", "square": "a 2x2 area", "x": "the target and its four corners", "all": "every enemy"}.get(str(sk.get("shape", "single")), "one enemy")
	var aim_s := str(sk.get("aim", "front"))
	var who: String = "the weakest foe" if aim_s == "lowest" else ("the back line" if aim_s == "back" else "the front")
	txt = "Hits %s (aimed at %s) for %d%% ATK." % [area, who, int(round(float(sk.get("mult", 1.0)) * 100.0))]
	var fx: Array = []
	if sk.has("burn"):
		fx.append("Burns for %d%% ATK each round" % int(float(sk["burn"]) * 100.0))
	if sk.has("stun"):
		fx.append("%d%% chance to Stun" % int(float(sk["stun"]) * 100.0))
	if sk.has("silence"):
		fx.append("%d%% chance to Silence" % int(float(sk["silence"]) * 100.0))
	if sk.has("def_down"):
		fx.append("lowers DEF by %d%%" % int(float(sk["def_down"]) * 100.0))
	if sk.has("atk_down"):
		fx.append("lowers ATK by %d%%" % int(float(sk["atk_down"]) * 100.0))
	if sk.has("heal_block"):
		fx.append("blocks healing")
	if sk.has("drain"):
		fx.append("heals herself for %d%% of the damage" % int(float(sk["drain"]) * 100.0))
	if sk.has("execute"):
		fx.append("+%d%% damage to targets under 35%% HP" % int(float(sk["execute"]) * 100.0))
	if sk.has("crit_bonus"):
		fx.append("+%d%% crit chance" % int(float(sk["crit_bonus"]) * 100.0))
	if sk.has("shield_self"):
		fx.append("shields herself for %d%% Max HP" % int(float(sk["shield_self"]) * 100.0))
	if sk.has("shield_team"):
		fx.append("shields allies for %d%% Max HP" % int(float(sk["shield_team"]) * 100.0))
	if sk.has("team_atk"):
		fx.append("raises allies' ATK by %d%%" % int(float(sk["team_atk"]) * 100.0))
	if sk.has("taunt"):
		fx.append("Taunts for %d round%s" % [int(sk["taunt"]), "" if int(sk["taunt"]) == 1 else "s"])
	if not fx.is_empty():
		txt += " " + ", ".join(fx).capitalize().left(1) + ", ".join(fx).substr(1) + "."
	return txt

static func base_stats(id: String) -> Dictionary:
	var d: Dictionary = HEROES.get(id, ENEMIES.get(id, {}))
	return {"hp": int(d.get("hp", 1500)), "atk": int(d.get("atk", 150)), "def": int(d.get("def", 60))}

static func level_cap(star: int, lb: int = 0) -> int:
	return 20 + star * 10 + lb * LB_STEP

## Limit Break: 6★ heroes at their level cap can raise it +5 per step (up to Lv.100).
const MAX_LB := 4
const LB_STEP := 5

static func lb_cost(lb: int) -> Dictionary:
	return {"hunt_core": 40 * (lb + 1), "shards": 20 * (lb + 1), "gold": 60000 * (lb + 1)}

static func exp_to_next(level: int) -> int:
	return 80 + level * level * 6

static func gold_to_next(level: int) -> int:
	return 200 + level * 120

static func shards_for_star(star: int) -> int:
	return [0, 10, 20, 40, 60, 100, 0][clampi(star, 0, 6)]

static func bond_to_next(bond: int) -> int:
	return 60 + bond * 40

## Final stats for a hero instance (level, star, bond, oath).
static func stats_for(id: String, level: int, star: int, bond: int = 1, oath: bool = false) -> Dictionary:
	var b := base_stats(id)
	var m := (1.0 + 0.085 * float(level - 1)) * (1.0 + 0.14 * float(star - 1)) * (1.0 + 0.02 * float(bond - 1))
	if oath:
		m *= 1.10
	return {"hp": int(b["hp"] * m), "atk": int(b["atk"] * m), "def": int(b["def"] * m)}

static func power_of(stats: Dictionary) -> int:
	return int(stats["hp"] * 0.25 + stats["atk"] * 2.2 + stats["def"] * 1.6)

## The element group that deals +30% to `grp` ("" when nothing does).
static func counter_of(grp: String) -> String:
	for k in ELEMENT_BEATS.keys():
		if ELEMENT_BEATS[k] == grp:
			return k
	return ""

static func element_mult(att_elem: String, def_elem: String) -> float:
	var a: String = ELEMENT_GROUP.get(att_elem, att_elem)
	var d: String = ELEMENT_GROUP.get(def_elem, def_elem)
	if ELEMENT_BEATS.get(a, "") == d:
		return 1.3
	if ELEMENT_BEATS.get(d, "") == a and not (a in ["LIGHT", "DARK"]):
		return 0.85
	return 1.0

static func shape_label(skill: Dictionary) -> String:
	var aim := str(skill.get("aim", "front"))
	var shape := str(skill.get("shape", "single"))
	if aim == "ally_all":
		return "All allies"
	var aim_txt: String = {"front": "Front target", "back": "Furthest target", "lowest": "Weakest target"}.get(aim, "Target")
	var shape_txt: String = {"single": "single", "pierce": "+ behind", "line": "whole row", "column": "whole column", "cross": "cross", "square": "2x2", "x": "X shape", "all": "all enemies"}.get(shape, shape)
	return "%s • %s" % [aim_txt, shape_txt]

## Cells (col,row) hit by a shape around target cell. col 0 = front line.
static func shape_cells(shape: String, target: Vector2i) -> Array:
	var out: Array = []
	match shape:
		"single":
			out = [target]
		"pierce":
			out = [target, target + Vector2i(1, 0)]
		"line":
			out = [Vector2i(0, target.y), Vector2i(1, target.y), Vector2i(2, target.y)]
		"column":
			out = [Vector2i(target.x, 0), Vector2i(target.x, 1), Vector2i(target.x, 2)]
		"cross":
			out = [target, target + Vector2i(1, 0), target + Vector2i(-1, 0), target + Vector2i(0, 1), target + Vector2i(0, -1)]
		"square":
			var dy := 1 if target.y < 2 else -1
			out = [target, target + Vector2i(1, 0), target + Vector2i(0, dy), target + Vector2i(1, dy)]
		"x":
			out = [target, target + Vector2i(1, 1), target + Vector2i(-1, -1), target + Vector2i(1, -1), target + Vector2i(-1, 1)]
		"all":
			for c in 3:
				for r in 3:
					out.append(Vector2i(c, r))
	var valid: Array = []
	for v in out:
		if v.x >= 0 and v.x < 3 and v.y >= 0 and v.y < 3 and not valid.has(v):
			valid.append(v)
	return valid

# ----------------------------------------------------------------- stages

static func stage_count() -> int:
	return CHAPTERS.size() * STAGES_PER_CHAPTER

static func stage_id(index: int) -> String:
	return "%d-%d" % [index / STAGES_PER_CHAPTER + 1, index % STAGES_PER_CHAPTER + 1]

static func stage(index: int) -> Dictionary:
	var ch: int = index / STAGES_PER_CHAPTER
	var st: int = index % STAGES_PER_CHAPTER
	var chapter: Dictionary = CHAPTERS[ch]
	var is_boss := st == STAGES_PER_CHAPTER - 1
	# Arc 2 (chapter 7+) enemies are star-ranked to stay a late-game challenge
	var arc_star: int = 1 if ch < 6 else mini(5, ch - 3)
	var level := 1 + ch * 9 + int(st * 1.6)
	if ch >= 10:
		# Arc 3: gentler level curve (heroes cap at Lv.70); difficulty comes from Mirror bosses & 5★ foes
		level = 84 + (ch - 10) * 4 + int(st * 1.2)
	if ch >= 18:
		# Arc 5: endgame plateau — difficulty comes from astral bosses, not raw levels
		level = 114 + (ch - 18) * 2 + int(st * 1.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7919 * (index + 1)
	var count := mini(5, 2 + (st + ch * 2) / 2)
	if is_boss:
		count = mini(5, count + 1)
	var pool: Array = chapter["pool"]
	var units: Array = []
	var used: Array = []
	if is_boss:
		units.append({"id": chapter["boss"], "cell": Vector2i(1, 1), "level": level + 2, "boss": true, "star": arc_star, "elite": ch >= 6, "mirror": bool(chapter.get("mirror", false)), "variant": str(chapter.get("variant", "mirror" if chapter.get("mirror", false) else "")), "hp_mult": float(chapter.get("boss_hp", 3.5)), "atk_mult": float(chapter.get("boss_atk", 1.3))})
		used.append(Vector2i(1, 1))
	while units.size() < count:
		var eid: String = pool[rng.randi_range(0, pool.size() - 1)]
		if ch >= 10 and eid == "ygg_naar" and units.any(func(x): return x["id"] == "ygg_naar"):
			eid = "eroghost"
		var role := role_of(eid)
		var col := 0 if role in ["TANK", "WARRIOR"] else (2 if role in ["MAGE", "ASSASSIN", "RANGER"] else 1)
		if rng.randf() < 0.3:
			col = rng.randi_range(0, 2)
		var cell := Vector2i(col, rng.randi_range(0, 2))
		var tries := 0
		while used.has(cell) and tries < 20:
			cell = Vector2i(rng.randi_range(0, 2), rng.randi_range(0, 2))
			tries += 1
		if used.has(cell):
			break
		used.append(cell)
		units.append({"id": eid, "cell": cell, "level": level, "boss": false, "star": arc_star, "elite": ch >= 6})
	return {
		"index": index, "id": stage_id(index), "chapter": ch, "boss": is_boss,
		"name": ("BOSS • " if is_boss else "") + "%s %d" % [chapter["name"], st + 1], "mod": chapter.get("mod", {}),
		"bg": chapter["bg"], "level": level, "enemies": units, "energy": 6 + ch,
		"gold": 400 + index * 90, "hero_exp": 300 + index * 70, "player_exp": 35 + index * 4,
		"first_gems": 150 if is_boss else 50, "first_items": {"summon_ticket": 2} if is_boss else ({"summon_ticket": 1} if st == 2 else {}),
	}

## Hard mode: same map, stronger 3★ enemies, an extra unit and guaranteed hero shards
## (R/SR shards on normal nodes, SSR shards on the chapter boss).
static func hard_stage(index: int) -> Dictionary:
	var st := stage(index).duplicate(true)
	var ch: int = st["chapter"]
	st["hard"] = true
	st["id"] = "H" + str(st["id"])
	st["name"] = "HARD • " + str(st["name"])
	st["level"] = int(st["level"]) + 14
	var used: Array = []
	for e in st["enemies"]:
		e["level"] = int(e["level"]) + 14
		e["star"] = 4 if e.get("boss", false) else 3
		e["elite"] = true
		used.append(e["cell"])
	if st["enemies"].size() < 5:
		var pool: Array = CHAPTERS[ch]["pool"]
		for c in [Vector2i(2, 0), Vector2i(2, 2), Vector2i(1, 0), Vector2i(1, 2), Vector2i(0, 0)]:
			if not used.has(c):
				st["enemies"].append({"id": pool[index % pool.size()], "cell": c, "level": st["level"], "star": 3, "boss": false})
				break
	st["energy"] = int(st["energy"]) + 4
	st["gold"] = int(st["gold"]) * 2
	st["hero_exp"] = int(st["hero_exp"]) * 2
	st["first_gems"] = 200 if st["boss"] else 80
	st["first_items"] = {}
	var ids: Array = hero_ids()
	var ssr: Array = ids.filter(func(h): return rarity_at_least(h, "SSR"))
	var low: Array = ids.filter(func(h): return not rarity_at_least(h, "SSR"))
	st["shard_id"] = ssr[ch % ssr.size()] if st["boss"] else low[(index * 7) % low.size()]
	st["shards"] = 5 if st["boss"] else 4
	return st

## Tower of Trials milestone chests: claimable once the floor is cleared.
## Star Chests: collect stars in one chapter (6 stages x 3 = 18) to open three chests.
const STAR_CHEST_NEED := [6, 12, 18]

static func star_chest_reward(ch: int, tier: int, hard: bool) -> Dictionary:
	var m := 2 if hard else 1
	match tier:
		0: return {"gold": (3000 + 1500 * ch) * m, "exp_potion": 2 * m}
		1: return {"gems": 40 * m, "skill_book": 1}
		_: return {"gems": 80 * m, "summon_ticket": 1} if not hard else {"gems": 160, "gear_chest": 1, "summon_ticket": 1}

const TOWER_MILESTONES := [
	{"floor": 10, "give": {"gems": 200, "summon_ticket": 1}},
	{"floor": 20, "give": {"gems": 300, "gear_chest": 1, "gold": 50000}},
	{"floor": 30, "give": {"summon_ticket": 2, "rune_chest": 1}},
	{"floor": 40, "give": {"gems": 500, "celestial_gem": 2}},
	{"floor": 50, "give": {"summon_ticket": 3, "gear_chest": 2}},
	{"floor": 60, "give": {"gems": 800, "rune_chest": 2}},
	{"floor": 80, "give": {"summon_ticket": 5, "skin_ticket": 1}},
	{"floor": 100, "give": {"gems": 1500, "oath_ring": 1}},
]

static func tower_floor(floor_no: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = 104729 * floor_no
	var max_tier_rank := mini(ENEMY_TIER_ORDER.size() - 1, 2 + floor_no / 4)
	var ids: Array = ENEMIES.keys().filter(func(e): return enemy_tier_rank(enemy_tier(str(e))) <= max_tier_rank)
	if ids.is_empty():
		ids = ENEMIES.keys()
	if floor_no >= 6:
		ids += ["fidelia", "rumi", "glytta", "scylla", "hyeonxa"]
	if floor_no >= 15:
		ids += ["shina", "xylia", "valeria", "bellona", "helia"]
	var level := 4 + floor_no * 3
	var units: Array = []
	var used: Array = []
	var count := mini(5, 3 + floor_no / 4)
	while units.size() < count:
		var cell := Vector2i(rng.randi_range(0, 2), rng.randi_range(0, 2))
		if used.has(cell):
			continue
		used.append(cell)
		units.append({"id": ids[rng.randi_range(0, ids.size() - 1)], "cell": cell, "level": level, "star": clampi(1 + floor_no / 5, 1, 6), "boss": floor_no % 5 == 0 and units.is_empty()})
	return {"floor": floor_no, "level": level, "enemies": units, "bg": ["galaxy", "hell", "ice", "asgard"][floor_no % 4],
		"gems": 100 if floor_no % 5 == 0 else 30, "gold": 1500 + floor_no * 400, "items": {"summon_ticket": 1} if floor_no % 5 == 0 else {}}

# ---------------------------------------------------------------- messenger
## Heroes text the Commander. Each day up to MSG_PER_DAY new chats arrive; reply to raise Bond.
## Thread: [hero lines, [reply A, reply B], [answer A, answer B], index of the reply she likes best].
const MSG_PER_DAY := 3
const MSG_BOND := 2            # personal chat unlocks at this Bond level
const MSG_BOND_BEST := 40
const MSG_BOND_OK := 20
const MSG_PERSONAL_GEMS := 30
const MSG_LOG_MAX := 40
const MSG_PERSONAL := {
	"shina": [["Commander, are you awake?", "I accidentally melted the training dummy again. Third one this week."], ["Your flame is getting stronger. I'm proud of you.", "...Should I order them in bulk?"], ["P-proud? Hmph. Then I'll melt a fourth one just for you.", "Bulk?! ...Actually, yes. Fireproof ones, please."], 0],
	"xylia": [["I drew up plans for a new wing of the base.", "There's a balcony. Facing your office. Purely for strategic reasons."], ["Strategic reasons, huh?", "Approved. Build it."], ["...Fine. It has a nice view of you working. Is that a crime?", "Efficient. I like that about you. Construction starts tomorrow."], 1],
	"micca": [["Commander~ I found something shiny in the dungeon!", "Guess what's inside my box today. Wrong answers get bitten. Hehe."], ["Is it... me?", "Treasure?"], ["...How did you know?! Okay, it's a photo of you. Don't tell anyone.", "Close! It's a cookie I saved for you. Only slightly chewed."], 0],
	"cthollia": [["The abyss is quiet tonight.", "It usually screams. I think it's sulking because I talk about you too much."], ["Tell it I said hello.", "Maybe talk about me a little less?"], ["...It purred. The abyss has never purred before.", "No. The abyss will simply have to cope."], 0],
	"valeria": [["It snowed on the northern ridge.", "I built a small snow fort. It has two seats."], ["Save me a seat.", "Isn't it cold?"], ["Already saved. I'll bring a blanket... for you, not me.", "Cold? I'm a Frost Knight. ...But you can hold my hand if you're worried."], 0],
	"eropatra": [["Commander. Your Empress requires grapes.", "Peeled. By you. Within the hour."], ["Yes, Your Majesty.", "Peel them yourself~"], ["Good. Obedient AND handsome. I chose well.", "...How bold. Nobody has ever refused me. I find that intriguing."], 1],
	"furu": [["I lit a candle for everyone in the squad today.", "Yours was the biggest one. I hope that's okay."], ["Thank you, Furu.", "The biggest? Am I in trouble?"], ["You protect all of us. The light should protect you too.", "No! It's just... you're very important. To the squad. And to me."], 0],
	"glytta": [["I'm practicing a new dance!", "It needs a partner. Hint: it's you. Hint two: you can't say no."], ["I have two left feet.", "Teach me."], ["Then I'll lead! Crystal steps are very forgiving.", "Yay! One, two, crystal spin... You're a natural, Commander!"], 1],
	"hyeonxa": [["Nine heads, nine opinions.", "Today all nine agree on one thing. Lunch. With you."], ["Unanimous? Then I can't refuse.", "What do the heads want to eat?"], ["Democracy wins! Meet me at the mess hall.", "Head four wants spicy soup. Head seven wants whatever you're having."], 0],
	"scylla": [["The tide came in strange today.", "It left a perfect seashell right at my feet. I'm giving it to you."], ["I'll keep it on my desk.", "The sea must like you."], ["Then a piece of my ocean will always be with you.", "The sea and I agree on many things. Including you."], 0],
	"lumeira": [["Commander! A golden butterfly landed on my nose!", "That means great luck is coming. Maybe for both of us?"], ["I already feel lucky.", "Make a wish!"], ["Ehehe... the butterflies were right again!", "I did! ...I won't tell you what it was. But you're in it."], 0],
	"gemora": [["Recon report: the eastern pass is clear.", "Also, you skipped lunch. I can see your desk from here."], ["You're watching me?", "Okay, I'll eat now."], ["Overwatch is my job. Your health is... a priority target.", "Confirmed. Target is eating. Mission success."], 1],
	"fidelia": [["I reinforced the gate today.", "And the walls. And your door. Twice."], ["Twice?", "Thank you for always protecting me."], ["You can never be too safe. Especially you.", "...That's my oath. But it doesn't feel like a duty anymore."], 1],
	"lucidria": [["I found an old inscription in the ruins.", "A promise between a guardian and her lord. It made me think of us."], ["What did it say?", "Then let's make our own promise."], ["'Until the walls fall.' ...Mine never will.", "Agreed. I won't fall, and you won't stop trusting me."], 1],
	"eurnipha": [["It's cold today...", "Can I sit next to you for a while? Just to warm up."], ["Of course.", "I'll make you hot cocoa."], ["Mm... you're so warm, Commander. Five more minutes.", "With marshmallows? ...You spoil me."], 1],
	"rumi": [["Exorcised three ghosts at the old barracks!", "I believe the standard fee is one dessert per ghost."], ["Three desserts, coming up.", "That's not standard at all."], ["Pleasure doing business! Next ghost is half price for you.", "It is now. I set the standards. Pay up~"], 0],
	"mora": [["I paused time for a second today.", "Just to look at you a little longer. ...Don't make that face."], ["What face?", "You could've just asked."], ["That one. The smug one. I'm pausing time again.", "...Then I'm asking. Can I stay a little longer?"], 1],
	"abadonia": [["My lions are restless.", "They want to hunt. I want to ride. You're coming."], ["Is that an order?", "Lead the way, my Queen."], ["It's an invitation. From a queen, those are the same thing.", "Ha! Good answer. Saddle up, Commander."], 1],
	"atalanta": [["Ran around the whole base 40 times!", "Bet you can't do 10. Loser buys dinner~"], ["You're on.", "I'll just buy dinner now."], ["Ooh, brave! I'll wait at the finish line. For a while.", "Smart AND generous! Tonight, the big steak place~"], 0],
	"kali": [["I polished all hundred blades today.", "It took eight hours. I thought about you for most of it."], ["Only most?", "That's dedication."], ["The other hours were about how to impress you. So... all of it.", "Dedication is my weapon too. You'll see."], 0],
	"zennyo": [["One of my little dragons sneezed fire on the curtains.", "He's sorry. He wants a head pat from you as forgiveness."], ["Bring him over.", "Only if you get one too."], ["He's purring! I've never heard him purr before.", "...Fine. But only one. ...Okay, two."], 1],
	"aqua": [["I blessed the water supply today.", "Everyone who drinks it will feel refreshed. Especially you."], ["Is that why I feel so good?", "Thank you, Aqua."], ["Of course! And maybe a little because of me~", "Stay hydrated, Commander. The chalice is always full for you."], 0],
	"rubby": [["Small problem.", "Big boom. Nobody's hurt! The kitchen is just... redecorated."], ["Rubby...", "Was it at least fun?"], ["I'll fix it! With fewer explosions this time. Probably.", "SO fun. Next time I'll invite you. From a safe distance."], 1],
	"schylua": [["Harvest season for the frost reaper.", "I reaped many enemies today. I left a flower on your desk."], ["A flower from a reaper?", "It's beautiful."], ["Even reapers can grow things. ...Only for you.", "Like you. ...Forget I said that."], 1],
	"vexira": [["Ara~ I stole something from you today.", "Check your pocket, Commander~"], ["My lucky coin is gone!", "...You left a note instead?"], ["I'll return it... in exchange for a date. Fair trade~", "'IOU one kiss.' I always pay my debts, Commander~"], 1],
	"siv": [["I fixed your chair!", "It was squeaking. Now it's... in four pieces. But they're really strong pieces!"], ["Thanks, I guess?", "Let's fix it together."], ["I'll make you a NEW one! With a cupholder!", "Together? Okay! You hold, I hammer. Wait, not your hand—"], 1],
	"sven": [["I've been to many lands.", "None of them had a sunset like the one from your tower. Join me tonight?"], ["I'll be there.", "Tell me about the other lands."], ["Then my sword can rest. And so can I.", "Gladly. Though the best story is still how I met you."], 0],
	"angela": [["The heavens sent me another message.", "'Make sure the Commander sleeps before midnight.' ...I may have written that one myself."], ["Caught you.", "I'll go to bed now."], ["It's a holy mission! Self-assigned, but still holy.", "Good. I'll stand guard by the door. Goodnight, Commander."], 1],
	"kara": [["Death checked her list today.", "Your name isn't on it. I made sure. You're welcome."], ["That's... comforting?", "Thank you, Kara."], ["It should be. I'm very thorough.", "Don't thank me. Just stay alive. That's all I ask."], 1],
	"mei": [["Someone touched my ears at the market today.", "I almost drew my sword. ...You're the only one allowed."], ["I'm honored.", "Can I touch them now?"], ["You should be. It's a very exclusive privilege.", "...Just once. Gently. And you never tell anyone."], 1],
	"ninger": [["I flipped my lucky coin 10 times today!", "Heads every time. You know what that means? Today is YOUR lucky day!"], ["Then let's summon!", "Are you sure it's a fair coin?"], ["That's the spirit! Pull one for me too!", "It's... mostly fair. Luck is a skill, Commander!"], 0],
	"spimei": [["Drone 3 took a photo of you yawning.", "For security. I'm not keeping it. ...I'm keeping it."], ["Delete it!", "Send me a copy."], ["Sorry, access denied. Encryption level: crush.", "...Okay. But you have to send me a selfie back. Fair trade."], 1],
	"gala": [["My parasol octopus ate your paperwork.", "All of it. I'd apologise, but it looked so happy."], ["Good. I hated that paperwork.", "Gala!"], ["See? Everyone wins. Come shade under my parasol, darling~", "Don't 'Gala' me. ...Say it again, actually. I like how you say it."], 0],
	"morana": [["I heard confessions all morning.", "None of them were yours. I'm... disappointed."], ["I'll come by tonight.", "I have nothing to confess."], ["Tonight, then. I'll light the candles. Only for you.", "Everyone has something. I'll wait. Priestesses are patient."], 0],
	"seraph": [["One of my wing-eyes winked at you today.", "I didn't tell it to. It just... did."], ["Wink back for me.", "Can you control them?"], ["...All thousand of them just blushed. Thank you. I think.", "Mostly. Except when you're around. Then they do whatever they want."], 0],
	"tamo": [["A queen does not ask for head pats.", "...But if a Commander OFFERED, a queen would not refuse."], ["I'm offering.", "Ask me nicely."], ["Hmph. Good. All nine tails accept.", "...Please. There. Are you happy? My tails are wagging, don't look!"], 0],
	"aura": [["I practised archery all morning.", "Every arrow hit the target. Then I imagined it was your heart and missed them all."], ["Maybe aim a bit lower?", "Try again with me watching."], ["...Commander! That's not what I meant!", "With you watching? I'll miss on purpose."], 1],
	"fuji": [["Your health report came back.", "Heart rate: elevated whenever I'm in the room. Very interesting."], ["Is that serious, nurse?", "That's your fault."], ["Extremely. Daily check-ups are required.", "Then I'll take full responsibility."], 0],
	"kyra": [["The jade flames got bigger today.", "They do that when I'm... thinking about someone. Don't ask who."], ["Who?", "They're pretty."], ["I said don't ask! ...It's you. Obviously.", "...Pretty. Hmph. Fine. They're yours to look at."], 0],
	"sharas": [["I sharpened both chainsaws for you!", "As a present. They're very romantic chainsaws."], ["That's... thoughtful?", "Maybe flowers next time?"], ["Right?! Nobody else gets chainsaws from me.", "Flowers?! ...Fine. Flaming flowers."], 0],
	"toka": [["Spar with me after training!", "Winner gets a hug. Loser ALSO gets a hug. Everybody wins!"], ["You're on.", "Can I skip the punching part?"], ["Yes! Gloves on, Commander!", "...Okay. Hug first. Punching later."], 0],
	"tora": [["I can kick higher than my own head.", "Want to see? ...Close your eyes first. Okay, open. Did you see?"], ["You were too fast.", "Show me again."], ["A dancer never reveals her tricks.", "...Again? You just like watching me."], 1],
	"tsundae": [["I bought too many sweets by accident.", "Here. Take them. NOT because I bought them for you."], ["Thank you, Tsundae.", "These are my favourites..."], ["D-don't thank me! It was an accident!", "...I know. I asked. I mean, I didn't ask! Whatever!"], 1],
	"vila": [["My stream hit a million views!", "Everyone in chat asked who the handsome Commander in the background was."], ["What did you tell them?", "Delete that clip!"], ["'Mine.' ...Chat went wild~", "Too late, it's already trending~"], 0],
	"yumi": [["The bunnies made you a flower crown.", "...I helped. A little. Mostly I held the hammer so nobody stole it."], ["I'll wear it proudly.", "Thank the bunnies for me."], ["Hop! The bunnies are happy. Yumi is... also happy.", "They say you're welcome. Yumi says it too."], 0],
	"luby": [["Nya~ My mecha cat got an upgrade!", "It can give head pats now. ...Please test it. On me. For science."], ["For science, then.", "Why not ask the cat?"], ["Nyaa~ ...The experiment is a success. Repeat daily.", "It's not the same! Only your hands are calibrated right!"], 0],
	"zara": [["I compressed a dying star into a paperweight for your desk.", "Don't drop it. It weighs slightly less than a moon."], ["That's the coolest gift ever.", "Is my desk safe?!"], ["Fufu. Anything I place in your hands obeys you.", "Reinforced with Void gravity. Perfectly safe, my Commander."], 0],
	"bellona": [["Gate inspection complete, Commander!", "Also... I saved you a bowl of hot stew from the watch-house."], ["Let's eat it together.", "You always look out for everyone."], ["Yes, sir! Food tastes twice as good off duty with you.", "...Especially you. Though that's off the official report."], 0],
	"helia": [["Wake up, sleepy Commander! The sunrise today is golden-pink!", "I'm hovering right outside your balcony window!"], ["Opening the window now!", "Five more minutes..."], ["Woohoo! Morning breeze incoming—catch!", "Nope! Personal sun says morning starts right now!"], 0],
	"sirenna": [["I hummed a new melody by the fountain.", "All the koi fish gathered in a heart shape. Want to see?"], ["On my way.", "Did you charm the fish?"], ["Fufu, walk slowly—I'll keep singing till you arrive♪", "Only a tiny bit~ Saving the real charm for you♪"], 0],
	"asmodea": [["I blended a new night-blooming perfume.", "Come tell me if it's too dangerously sweet, darling♡"], ["I'll be the judge.", "Sounds like a trap~"], ["Good boy♡ Sit close so you don't miss the top note.", "A trap you're already walking toward with a smile~"], 0],
	"azazela": [["Hey! You left your coat on the training bench!", "I brought it back. N-not because I wanted an excuse to visit!"], ["Thanks, Azazela.", "Did you wear it on the way?"], ["H-hmph! Just don't catch a cold, dummy!", "W-what?! No! ...Okay maybe my wings got chilly for two seconds!"], 0],
	"cassia": [["A crimson rose bloomed beside the fencing court.", "Naturally, I claimed it for my favourite partner."], ["I'll wear it with pride.", "Duel you for it?"], ["Splendid. It matches your courage wonderfully.", "En garde, Commander! Winner pins it on the loser~"], 0],
	"lumina": [["Meteor shower tonight at 23:00!", "I already staked out two spots on the observatory roof!"], ["Bringing snacks and blankets!", "Count me in!"], ["Best Commander EVER! Starlight picnic!", "Yay! Let's count a hundred shooting stars together!"], 0],
	"mashiro": [["...It started snowing.", "My hands aren't cold, yet... I still want to hold yours."], ["Come to my office, tea's hot.", "My hands are free right now."], ["...On my way. Save the seat beside you.", "...Mm. Coming right over."], 1],
	"ru": [["Guess where I'm texting you from~", "Hint: look up at the rafters! Just kidding—behind your curtain!"], ["Come out and have dango!", "Sneakiest bodyguard alive."], ["DANGO?! Materializing in three, two, one—!", "Hehe, nobody sneaks within a mile of my Commander!"], 0],
	"stella": [["Evening patrol concluded without incident.", "The stars align favorably over your banner tonight, Commander."], ["Rest well, Stella.", "Watch the stars with me a bit?"], ["Thank you. Knowing you rest peacefully is my reward.", "...Gladly. Setting my shield aside for the hour."], 1],
	"yume": [["Fwaa~ I fell asleep on the library sofa...", "And dreamed you brought me warm lavender milk♪"], ["Bringing a mug right now.", "Prophetic dreamer, huh?"], ["Mmm~ Best dream coming true in real life♪", "Fufu, when it's about you, my dreams never miss~"], 0],
	"kazumi": [["Tuned up my gunblade barrel!", "Zero recoil drift! Wanna come watch me blast ten targets in two seconds?"], ["Lead the way, partner!", "Don't blow up the range!"], ["Haha, front-row goggles for my #1 partner!", "Hey, I'm surgical! Mostly! Come watch anyway!"], 0],
	"lunar": [["The camp grows quiet after midnight.", "I left a silver crescent charm by your lantern for safe dreams."], ["I'll keep it close.", "Still out on night watch?"], ["May the moonlight guard you until dawn.", "Always. Though knowing you're awake makes the watch warmer."], 0],
	"noel": [["Look at this photo! My mini-snowman learned to wave both arms!", "I named him Little Commander!"], ["Does he look like me?", "Show me in person!"], ["Super handsome twig eyebrows—spot on!", "Yay! Running over right now before he gets shy!"], 1],
	"osuri": [["My lord, a stray breeze blew cherry petals across the courtyard.", "I gathered the unblemished ones in tea for you."], ["You're too kind, Osuri.", "Sit and drink a cup with me."], ["Serving you brings quiet joy to this blade.", "...By your leave, my lord. I would treasure that."], 1],
	"scarlet": [["Spotted you rubbing your shoulders through my scope from Tower B.", "Posture check, Commander. Also, coffee's downstairs."], ["Caught red-handed.", "Join me for that coffee?"], ["Nothing escapes my crosshairs. Go stretch.", "...Target accepted. Leaving the rifle upstairs."], 1],
	"sora": [["Raced a thunderbolt across the valley!", "Pretty sure it was a tie! Next time I win for sure!"], ["You're already lightning fast.", "Careful up there!"], ["Hehe, wait till you see my supersonic dive!", "Aw, worried about me? Don't sweat it, I always fly back to you!"], 0],
	"maxima": [["Hey, quit overworking!", "Even heavy titanium frames need maintenance downtime, got it?!"], ["Yes ma'am, taking a break.", "Maintain break-time with me?"], ["Good! Drink water too!", "W-with you?! ...Fine, I've got ten minutes between wrench checks!"], 1],
	"miyu": [["Hummed a new cheer riff and everyone in the hallway started clapping♪", "Want the VIP first listen?"], ["Always your #1 fan!", "Sing it live for me!"], ["Ehehe♡ VIP pass granted for life!", "Clearing my throat—one, two, starlight go~♪"], 0],
	"mona": [["The astral basin rippled three times at dusk.", "That means someone dear is about to knock on my door. Was I right?"], ["Putting my coat on now!", "Uncanny as always, Mona."], ["Fufu, the kettle will whistle the second you arrive.", "Not fate—I simply know your footsteps by heart."], 0],
}
const MSG_BOND2 := 6           # second personal chat unlocks at this Bond level
const MSG_PERSONAL2 := {
	"shina": [["Commander... can I tell you something embarrassing?", "When I was little, my flame scared everyone away. You're the first person who never flinched."], ["Your flame is warm, not scary.", "I'm just too stubborn to run."], ["W-warm? ...Say that again. No, don't. My face is on fire. Literally.", "Hmph. Then stay stubborn. Forever, preferably."], 0],
	"xylia": [["I've been redrawing the plans for the whole capital.", "Every version has the same thing in the centre. A house. For two."], ["Who's the second person?", "Show me the plans."], ["Don't make me say it. You're smarter than that, Commander.", "...Here. The study has two desks facing each other. Don't laugh."], 1],
	"micca": [["Commander, I have a secret.", "My box isn't for treasure. It's where I keep things I'm scared to lose. It's mostly stuff you gave me."], ["Then I'll keep giving you things.", "Can I see inside?"], ["...You'll need a bigger box for me then. Hehe.", "Only you. Close your eyes first. ...Okay, open. Surprise, it's me hugging you!"], 1],
	"cthollia": [["Do you ever wonder what's at the bottom of the abyss?", "I used to think it was nothing. Now I think it was waiting for someone to look back at it. Like you did."], ["I'll always look back.", "That's a little scary."], ["...Then the abyss will never be lonely again. Neither will I.", "I know. But you stayed anyway. That's why I trust you."], 0],
	"valeria": [["I visited my old knight order today.", "They asked who I serve now. I said 'the Commander.' Then I said it again, because I liked how it sounded."], ["I'm proud to have you.", "Only twice?"], ["...Proud. Hm. I'll carry that word into every battle.", "Fine. Three times. And once more in my head on the way back."], 0],
	"eropatra": [["An Empress doesn't apologise.", "But... I was harsh with you yesterday. I hope you're not cross with me."], ["I could never stay mad at you.", "Is this an apology, Your Majesty?"], ["Good. Then I'll allow you to hold my hand in public. A rare honour.", "It's... a royal acknowledgement. ...Yes. It's an apology. Don't tell the court."], 1],
	"furu": [["I prayed for a long time tonight.", "Not for victory. Just that you'd always come home safe. Is it selfish to pray for one person?"], ["Not selfish at all.", "Then I'll pray for you too."], ["Thank you... I feel lighter now. Like the light itself said yes.", "Then our prayers will meet halfway. I like that."], 1],
	"glytta": [["I finished my new dance.", "It's called 'Waiting for the Commander.' It's very long and has a lot of spinning."], ["Perform it for me tonight.", "Why is it so long?"], ["Front row seat, just for you! Don't blink.", "...Because you're always busy. But the ending is happy! You come back."], 0],
	"hyeonxa": [["The nine heads had a vote last night.", "They decided I should tell you something. It was unanimous. ...I like you. A lot. All of me does."], ["I like all nine of you too.", "Even head four?"], ["All nine are blushing. That has never happened in recorded history.", "Head four says especially head four. She's very loud about it."], 0],
	"scylla": [["The sea took many things from me.", "But it brought me to you. I think we're even now."], ["I'm glad it did.", "What did it take?"], ["So am I. The tide doesn't scare me anymore.", "My home. My crew. ...Ask me again someday. When I'm ready."], 0],
	"lumeira": [["All the butterflies flew to your window this morning.", "They only do that for people who make someone very, very happy."], ["Who did I make happy?", "That's a lot of butterflies."], ["Ehehe... you know exactly who. She's typing this message.", "It's how happy I am, counted in butterflies!"], 0],
	"gemora": [["Confession from overwatch.", "I don't actually need to watch your desk. I just like seeing you."], ["I know. I wave at you sometimes.", "Keep watching, then."], ["...Those waves were for ME? Recalibrating everything.", "Copy that. Permanent assignment accepted."], 0],
	"fidelia": [["I had a nightmare that I wasn't fast enough to protect you.", "I know it's silly. I just needed to hear you're okay."], ["I'm right here. I'm okay.", "You're always fast enough."], ["...Good. I'll sleep better now. Goodnight, Commander.", "Then I'll keep training until that's always true."], 0],
	"lucidria": [["Ruins remember everything.", "If they could remember one day of my life, I'd want it to be the day I met you."], ["Then let's make better days.", "That's beautiful."], ["Agreed. I'll carve every one of them into stone.", "It's true. Ancient walls don't lie."], 0],
	"eurnipha": [["I used to think warmth only came from fire.", "Then I met you. Now I don't need fire anymore."], ["You make me warm too.", "Don't freeze without me."], ["Mm... then we'll keep each other warm. Always.", "I won't. I'll stay close, so I never have to."], 0],
	"rumi": [["Real talk, Commander.", "I tease you about payment, but I'd fight every ghost in the world for free. If it's for you."], ["That's the nicest thing you've ever said.", "Can I get that in writing?"], ["Don't get used to it. ...Okay, get a little used to it.", "Hmph! Fine. Signed, sealed, exorcised. No refunds."], 0],
	"mora": [["I could rewind time if I wanted to.", "But I'd never undo a single moment with you. Not even the awkward ones."], ["Especially not the awkward ones.", "What would you undo, then?"], ["...Yes. Those are my favourites, secretly.", "Only the time I wasted before I met you."], 1],
	"abadonia": [["A queen rides alone. That's what I was taught.", "But lately, the saddle feels empty without you behind me."], ["Then I'll ride with you.", "Is that a confession, my Queen?"], ["Then it's settled. My lions approve of you, by the way.", "...A queen doesn't confess. She declares. And yes."], 1],
	"atalanta": [["I've never let anyone catch me.", "But I've been running slower around you lately. Did you notice?"], ["I noticed.", "I thought I was getting faster."], ["...You weren't supposed to notice! Ugh, I'm too obvious.", "Nope! I was waiting for you. ...Don't tell anyone."], 0],
	"kali": [["A hundred blades, one heart.", "I've said that many times as a joke. I'm not joking anymore."], ["I know. I feel the same.", "Who does the heart belong to?"], ["...Then all hundred blades are yours to command.", "You. It's always been you. Stop smiling like that."], 0],
	"zennyo": [["My dragons have a ritual.", "They only sleep next to someone they'd die to protect. Last night they slept on your cloak."], ["Then I'll protect them too.", "They're welcome anytime."], ["You're one of the family now. ...My family.", "Me too? ...I mean, the dragons. The dragons are welcome. And me."], 0],
	"aqua": [["The chalice reflects what someone truly wants.", "When I looked into it today, it showed your face."], ["What does that mean?", "Then I'm yours."], ["It means... I'd better be honest with my wishes. And with you.", "...Okay. Now I need to sit down. My heart is splashing everywhere."], 1],
	"rubby": [["My friends here only stay calm around one person.", "It's you. And honestly? I'm the same."], ["You make me calm too.", "Even the explosive ones?"], ["Really? Then let's stay calm together. With occasional fireworks.", "ESPECIALLY the explosive ones. And me. I'm the most explosive one."], 0],
	"schylua": [["Reapers aren't supposed to want things.", "But I want to stay by your side when the war is over. Is that allowed?"], ["It's more than allowed.", "Let's survive the war first."], ["...Then I'll stop being only a reaper. For you.", "Then I'll reap everything in our way. Quickly."], 0],
	"vexira": [["Ara~ remember the note I left? 'IOU one kiss'.", "I'm a thief, Commander. Thieves don't usually pay. But I'd like to."], ["I'm collecting.", "Thieves pay their debts?"], ["Close your eyes~ ...Too slow. Already stolen.", "Only to the one who stole their heart first. Unfair, isn't it?"], 0],
	"siv": [["I made you something.", "It's a hammer-shaped pendant. It took me ten tries. Nine of them exploded."], ["I'll wear it every day.", "Nine exploded?!"], ["Really? Then I'll make a matching one for me!", "Forge accidents! The tenth one is perfect though. Just like... nevermind!"], 0],
	"sven": [["My sword has wandered for a long time.", "I think I finally found the place it wants to rest. Right here."], ["Then stay.", "What changed?"], ["I will. For as long as you'll have me.", "You did. Simple as that."], 0],
	"angela": [["I have a confession for a heavenly guardian.", "I wasn't sent here. I asked to come. Because I saw you from above and couldn't look away."], ["I'm glad you chose me.", "Did heaven let you?"], ["So am I. Heaven can wait. You can't.", "Not really. I came anyway. Don't tell them."], 0],
	"kara": [["Death doesn't get attached.", "That's the rule. I've broken it. Because of you."], ["I'm glad you did.", "What happens now?"], ["...So am I. Don't make me regret it. Stay alive.", "Now I walk beside you as myself. Not as Death. Just Kara."], 1],
	"mei": [["In my village, touching the ears means a promise.", "...I didn't tell you that before. You've already touched them three times."], ["Then I'll keep the promise.", "What did I promise?"], ["...Good. Then I won't have to draw my sword at you.", "To stay. Forever. ...Don't laugh. It's very serious."], 0],
	"ninger": [["I stopped flipping my lucky coin.", "I don't need it anymore. My luckiest day was the day you recruited me."], ["Mine too.", "Keep it anyway, for good luck."], ["Ehehe! Then we're both lucky. That's double luck!", "Okay! I'll flip it once a day. For both of us."], 0],
	"spimei": [["I deleted all the photos.", "...Okay, I deleted most of them. I kept one. You were smiling at me in it."], ["Keep that one forever.", "Show me which one."], ["System update: crush encryption upgraded to 'permanent'.", "...Here. That was the day you said I was the best engineer you've ever met."], 0],
	"gala": [["I set the sky on fire once, you know.", "Just to see if anyone would notice me. Nobody did. ...You notice me every day."], ["I'll always notice you.", "Please don't set the sky on fire."], ["...Careful, darling. Say that again and my flames turn pink.", "No promises~ But I'll aim for your heart instead."], 0],
	"morana": [["I've been praying differently lately.", "I used to pray for forgiveness. Now I pray you'll come back safe."], ["I always come back.", "Who answers those prayers?"], ["Then my prayers are already answered. Every evening.", "You do. Every time you walk through that door."], 0],
	"seraph": [["Heaven sent me down to watch over you.", "I was supposed to go back after the war. I asked to stay. They said no. I stayed anyway."], ["I'm glad you stayed.", "You disobeyed heaven?"], ["...Then it was worth falling a little. For you.", "For you? I'd disobey it twice."], 0],
	"tamo": [["My crown is heavy today.", "A queen can't show weakness. ...But you're not my subject. You're... you."], ["Then rest here with me.", "Let me carry it for a while."], ["...Only for a moment. ...Maybe two. Stay right there.", "Silly. It's a crown. ...But thank you. Truly."], 0],
	"aura": [["The rings around me used to keep everyone away.", "Now they only open for you. I didn't tell them to."], ["Then I'll stay inside the ring.", "Can I touch one?"], ["...Good. Don't ever step out.", "Gently. They're... a bit like my heart."], 0],
	"fuji": [["Nurses aren't supposed to have favourite patients.", "I broke that rule the first day you came to my clinic."], ["I'm glad you did.", "Am I a good patient?"], ["Then let's keep it a secret between doctor and patient.", "The worst. You never rest. ...Please rest. For me."], 0],
	"kyra": [["Everyone runs when they see the horns.", "You didn't. You asked if they were warm."], ["Are they?", "They suit you."], ["...Touch them and find out. Just once.", "...Idiot. Now my flames are pink."], 0],
	"sharas": [["Dragons hoard treasure.", "I don't have gold. So I decided my treasure is you. You're in my hoard now."], ["I'll stay in your hoard.", "Do I get a chainsaw too?"], ["Good! No escaping. Dragon rules.", "Only if you promise to hug me with both arms instead."], 0],
	"toka": [["I've never lost a match.", "But when you smile at me, my guard drops every time. Is that a loss?"], ["Call it a draw.", "That's a win for me."], ["A draw... I like that. Rematch forever, then!", "No fair! ...Okay. Just this once."], 0],
	"tora": [["The jade dragon only bows to the strong.", "It bowed to you yesterday. I've never seen it do that."], ["Maybe it knows how I feel about you.", "I'm not that strong."], ["...Then it's smarter than me. Because I only just realised it too.", "Strength isn't only muscles, Commander. It chose right."], 0],
	"tsundae": [["Listen. I'm only saying this once.", "I... like it when you're around. There. Happy?! Don't make that face!"], ["Very happy.", "Say it again?"], ["Hmph! ...Me too. A little. A lot. Shut up.", "N-no! ...Okay. I like it. Once more and that's it!"], 0],
	"vila": [["I turned the camera off tonight.", "Some moments aren't for the stream. Just for us."], ["I like this version of you.", "What happened to 'we're live'?"], ["...The real me? Then you're the only one who gets to see her.", "You happened, Commander. You're better than any audience."], 0],
	"yumi": [["Yumi guards everyone. That's her job.", "But who guards Yumi? ...The bunnies said you would."], ["I will. Always.", "The bunnies are right."], ["Then Yumi can put the hammer down. Just for a little.", "Bunnies are always right. Yumi trusts them. And you."], 0],
	"luby": [["Nya... my mecha cat has a new feature.", "It plays a song when you're nearby. I didn't program that. It just... started."], ["Maybe it knows something.", "That's a bug."], ["It knows I'm happy around you. Nya~ Machines don't lie.", "It's NOT a bug! It's a feature! ...A very embarrassing feature."], 0],
	"zara": [["Eternity on the Void Throne taught me that every star eventually dims.", "Yet watching you struggle, laugh, and triumph... makes me want to guard this fleeting era forever."], ["Stay with me beyond this era too.", "Even an Empress gets attached?"], ["...Bold mortal. Very well — my cosmos is bound to yours now.", "Only to one soul in all creation. Wear that honour proudly."], 0],
	"bellona": [["I took off my gauntlets tonight and noticed my hands weren't trembling after battle.", "Usually the weight of everyone's lives haunts me... until you stood beside my shield."], ["We share that weight together.", "You never have to carry it alone."], ["...Thank you, Commander. My shield—and my heart—are yours.", "Hearing you say that makes me feel invincible."], 0],
	"helia": [["People always call me their sunshine, so I try never to look tired.", "Around you, though... I don't have to pretend. Even sunset feels warm."], ["You can always rest with me.", "I love both your dawn and sunset."], ["...Hehe, careful, Commander, or I'll melt right into your arms.", "W-whoa, direct hit to the solar core! You really are amazing!"], 1],
	"sirenna": [["Sirens are taught that every song is a lure and every listener is prey.", "Then you listened without fear, and suddenly I was the one caught in the melody."], ["Sing for me anytime, Sirenna.", "Then let's write a duet."], ["Only for you, my dear Commander... every single night♪", "Fufu, a duet where neither of us ever lets go♪"], 0],
	"asmodea": [["I've whispered temptations to kings and watched them crumble in seconds.", "So why is my own heart racing just because you remembered how I take my tea?"], ["Because it's genuine, not a game.", "Maybe I'm tempting you back~"], ["...Dangerous answer, darling. Keep spoiling me and I'll never leave♡", "Oh, it's working far too well~ Come closer and take responsibility♡"], 0],
	"azazela": [["When I fell from the silver spire, I swore I'd never trust anyone's orders again.", "...Don't get cocky, okay?! You're the ONE exception in the whole world!"], ["I won't ever betray that trust.", "Glad to be your one exception."], ["...I know you won't. That's why I'm still here, dummy.", "S-stop smiling so warmly! My black feathers are puffing up!"], 0],
	"cassia": [["In high society, every duel and every compliment hides a blade.", "With you, there is no mask, no feint—just a warmth that disarms me completely."], ["My guard is always down with you too.", "May I have this dance, duelist?"], ["Then let us guard each other's hearts, Commander.", "Gladly. No rapiers tonight—only your hand in mine."], 0],
	"lumina": [["Sometimes I worry my starlight blade isn't bright enough compared to legends.", "Then you call my name on the field, and I feel like I could cleave the night in two!"], ["You're already my brightest star.", "We'll become legends together."], ["Ehehe... don't blame me if I glow all night after hearing that!", "Deal! Promise on the North Star, Commander!"], 0],
	"mashiro": [["...Snow melts when spring comes. I used to fear warm things for that reason.", "Now I realize... being warmed by you doesn't make me disappear. It makes me whole."], ["I'll keep you warm every season.", "Stay right beside me, Mashiro."], ["...Mm. Spring, summer, winter... I want them all with you.", "Always. My hand already knows the shape of yours."], 0],
	"ru": [["Ninjas aren't supposed to exist on paper, let alone in someone's heart.", "If the war ends... can I stop being a shadow and walk right beside you in the sun?"], ["Walk beside me starting today.", "You're never 'just a shadow' to me."], ["...Sniff. Hey, ninjas don't cry! That's just... happy mist!", "Hehe... then remember my real name forever, Commander♡"], 0],
	"stella": [["Every constellation on my shield records an oath of ancient knights.", "Tonight I etched a tiny new star on the inside rim—a private vow to protect you."], ["May I see it?", "I swear to protect you back."], ["...Here, right over my grip, where it touches my heart.", "A mutual oath under the stars. Nothing could make me happier."], 1],
	"yume": [["I can weave any paradise inside a dream, Commander...", "Yet lately I rush to wake up every morning, because reality with you is sweeter."], ["Good morning, every morning.", "Let's make waking life even better."], ["Fufu~ Promise you'll greet me like that for years to come♪", "Mmm~ Then hold my hand while we take a real walk today♪"], 0],
	"kazumi": [["I drift wherever the gale blows—never stayed in one garrison longer than a month.", "Funny thing is, my compass needle keeps pointing straight back to your door."], ["Looks like you found home, partner.", "Good, I'd miss my best gunblade."], ["...Home, huh? Yeah. Sounds pretty great with you in it.", "Heh, try getting rid of me now! I'm parked here for good!"], 0],
	"lunar": [["Moonlight has no warmth of its own; it only reflects the sun.", "Meeting you made me understand how brightly a quiet heart can shine."], ["Your calm light guides all of us.", "Then I'll always shine toward you."], ["...You honour me deeply, Commander. My crescent blades are yours.", "...My cheeks feel warm even under the night wind."], 1],
	"noel": [["Grandma told me winter runes only sparkle at full power near true affection!", "Look—my sleeve runes turn bright rose-gold every time you message me!"], ["That's adorable, Noel.", "Let's test them in person!"], ["Ehehe, caught red-handed by my own magic!", "Waaah, if you stand close I'll light up like a festival tree!"], 0],
	"osuri": [["A retainer's blade must remain calm as still water.", "Yet when your eyes meet mine, ripples cross my heart that no meditation can quiet."], ["You don't need to hide them from me.", "Speak to me as Osuri, not a retainer."], ["...My lord is dangerously gentle. I surrender gladly.", "...Just Osuri. Then... stay with me a while longer tonight."], 1],
	"scarlet": [["Snipers calculate windage, heartbeat, and distance down to the fraction.", "Zero equations prepared me for how hard my pulse spikes when you stand this close."], ["Maybe put the scope down.", "Your heartbeat sounds fine to me."], ["...Copy that. Switching to zero-range mode with you.", "Smooth talker. Lucky for you, you're my favourite target."], 0],
	"sora": [["Up above the thunderclouds, it's super quiet and kinda lonely.", "Knowing you're looking up waiting for my landing makes every dive feel like coming home!"], ["My eyes are always on the sky for you.", "Welcome home anytime, Sora."], ["Woohoo! Best landing beacon a sky-striker could ask for!", "Hehe, catching me when I land is part of the deal now!"], 0],
	"maxima": [["Everyone sees the giant titanium shield and forgets I'm still a girl underneath.", "You noticed the scratch on my finger before the dent on my armor... idiot."], ["Of course I worry about you first.", "Armor can be forged; there's only one you."], ["...Ugh, don't say stuff like that so seriously! Thank you...", "W-well obviously! And there's only one Commander for me too!"], 1],
	"miyu": [["Idols sing to make thousands of strangers smile at once.", "Secretly, though? My newest chorus was written with an audience of one in mind."], ["I'll treasure every note, Miyu.", "Sing it just for me after hours?"], ["Ehehe♡ Knowing you're listening makes my voice soar!", "Promise! Private encore on the roof tonight♪"], 0],
	"mona": [["My astral mirror shows possible futures branching like starlight.", "In every single future where I am truly happy... you are standing right beside me."], ["Let's make that future our real one.", "I don't need a mirror to know that."], ["...Fufu. Fate sealed, my dear Commander.", "Oh? Confident! Then take my hand and prove the stars right."], 0],
}
## Chats triggered by what the Commander does. Variant picked by day.
const MSG_EVENTS := {
	"gift": [
		[["Commander! I got your gift!", "You didn't have to... but I'm really happy you did."], ["You deserve it.", "Just a small thing."], ["Hehe... I'll treasure it. Really.", "Small things from you are the biggest things to me."], 0],
		[["I saw what you left for me.", "...I've been smiling for an hour. My cheeks hurt."], ["Good. Keep smiling.", "Was it the right one?"], ["Only if you promise to smile too.", "It was perfect. You know me well."], 0],
		[["A gift? For me?", "Now I have to think of something to give you back..."], ["Your smile is enough.", "Surprise me."], ["Th-that's unfair! You can't just say things like that!", "Oh, I will. Get ready, Commander."], 0],
	],
	"win": [
		[["We won! Did you see that?!", "Your orders were perfect today."], ["Your form was flawless.", "Just doing my job."], ["Hehe, I was showing off a little. For you.", "Well, you do it really well. Let's celebrate!"], 0],
		[["Another victory under your command.", "I don't think we'd win half as often without you."], ["It's teamwork.", "You flatter me."], ["Teamwork... with you leading. I like this team.", "It's not flattery if it's true."], 0],
		[["Phew, that battle was close!", "...You weren't worried about me, were you?"], ["I'm always worried about you.", "Not at all. I trust you."], ["...Oh. Then I'll be extra careful. For you.", "That's even better. I'll keep earning it."], 1],
	],
}
## Everyday chats any hero can send (one is picked per hero per day).
const MSG_TOPICS := [
	[["Good morning, Commander!", "Did you sleep well?"], ["Like a rock. You?", "Not really. Too much paperwork."], ["Great! I dreamed we won every battle.", "Then take a break with me later. The paperwork can wait."], 1],
	[["That last battle was intense!", "Did you see my finishing move?"], ["You were amazing out there.", "I was busy giving orders."], ["Hehe... I fight better when you're watching.", "Then I'll do it again next time. Watch closely!"], 0],
	[["It's raining outside.", "Do you like the rain, Commander?"], ["I love the sound of it.", "I prefer sunny days."], ["Me too. It makes the base feel cozy.", "Then I'll be your sunshine until it stops."], 0],
	[["I'm starving after training.", "What should we eat tonight?"], ["Something sweet.", "Whatever you like."], ["Dessert for dinner? I like the way you think.", "Careful, I might pick something very expensive~"], 0],
	[["The stars are really clear tonight.", "Are you still awake?"], ["Yes. Want to stargaze?", "Just finishing some reports."], ["Meet me on the roof. I'll bring a blanket.", "Don't stay up too late. ...Okay, I'll keep you company."], 0],
	[["Hey, Commander.", "Thanks for always looking out for us."], ["That's what I'm here for.", "You all look out for me too."], ["Still. It means a lot. To me especially.", "...Then we'll keep looking out for each other. Deal?"], 1],
]

## Thread data for a key: "p"/"p2" = personal chats, "gift<N>"/"win<N>" = event chats, "t<N>" = everyday topic N.
static func msg_thread(id: String, key: String) -> Array:
	if key == "p":
		return MSG_PERSONAL.get(base_id(id), [])
	if key == "p2":
		return MSG_PERSONAL2.get(base_id(id), [])
	if key.begins_with("gift") or key.begins_with("win"):
		var kind := "gift" if key.begins_with("gift") else "win"
		var vi := int(key.substr(kind.length()))
		var vs: Array = MSG_EVENTS[kind]
		return vs[vi] if vi >= 0 and vi < vs.size() else []
	var i := int(key.substr(1))
	return MSG_TOPICS[i] if i >= 0 and i < MSG_TOPICS.size() else []
