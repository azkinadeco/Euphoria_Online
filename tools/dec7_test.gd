extends SceneTree
## Headless verification test for the 7 December 2026 Major Content, Rarity, Enemy Tier, Role/Range & Trails Update.
## Run: Godot --headless --path . -s res://tools/dec7_test.gd

var fails := 0
var G: Node

func check(cond: bool, what: String) -> void:
	if cond:
		print("  ok   ", what)
	else:
		fails += 1
		print("  FAIL ", what)

func _process(_d: float) -> bool:
	if G != null:
		return false
	var gs: Script = load("res://game/core/game.gd")
	if gs == null or not gs.can_instantiate():
		print("RESULT: FAIL (game.gd failed to compile)")
		quit(1)
		return true
	G = gs.new()
	G.persist = false
	G.unlimited_slots = true
	root.add_child(G)
	G.name = "Game"
	G.s = G.new_state()
	G._check_day()
	_run()
	print("RESULT: %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(1 if fails > 0 else 0)
	return true

func _run() -> void:
	print("[1. 67 Heroes, Rarities, Roles, Attack Ranges, 2.5D Rigs & Interactive Tap Dialogues]")
	var new_heroes := [
		"zara", "bellona", "helia", "sirenna", "asmodea", "azazela", "cassia", "lumina",
		"mashiro", "ru", "stella", "yume", "kazumi", "lunar", "noel", "osuri",
		"scarlet", "sora", "maxima", "miyu", "mona"
	]
	check(DB.HEROES.size() == 67, "total heroes = 67 (got %d)" % DB.HEROES.size())
	check(DB.heroes_of_rarity("OR") == ["zara"], "Zara is the sole OR (Void) hero")
	check(DB.heroes_of_rarity("MR").size() == 5 and DB.heroes_of_rarity("MR").has("bellona") and DB.heroes_of_rarity("MR").has("helia") and DB.heroes_of_rarity("MR").has("sirenna"), "5 MR heroes incl. Bellona, Helia, Sirenna")
	check(DB.heroes_of_rarity("LR").size() == 17 and DB.rarity_of("tamo") == "LR", "17 LR heroes incl. Tamo upgraded to LR")
	check(DB.heroes_of_rarity("UR").size() == 21, "21 UR heroes")
	check(DB.heroes_of_rarity("SSR").size() == 15, "15 SSR heroes")
	check(DB.heroes_of_rarity("SR").size() == 4 and DB.heroes_of_rarity("R").size() == 2 and DB.heroes_of_rarity("N").size() == 2, "4 SR, 2 R, 2 N heroes")

	var valid_roles := ["MAGE", "WARRIOR", "TANK", "ASSASSIN", "HEALER", "BUFFER"]
	var bad_heroes: Array = []
	for hid in DB.HEROES.keys():
		var h_id := str(hid)
		var rng := DB.attack_range(h_id)
		var rl := DB.role_of(h_id)
		var rinfo := DB.role_info(h_id)
		var ok: bool = valid_roles.has(rl) and rng in ["melee", "ranged"]
		ok = ok and str(rinfo[0]).contains("MELEE" if rng == "melee" else "RANGED")
		ok = ok and DB.art(h_id, 0) != null and DB.sprite(h_id, 1) != null and DB.face(h_id) != null
		ok = ok and not DB.profile(h_id).is_empty() and DB.bond_story(h_id, 0).size() >= 3
		ok = ok and DB.MSG_PERSONAL.has(h_id) and DB.MSG_PERSONAL2.has(h_id)
		ok = ok and DB.char_rig(DB.art(h_id, 0)).has("neck")
		if not ok:
			bad_heroes.append(h_id)
	check(bad_heroes.is_empty(), "all 67 heroes have valid role, melee/ranged tag, art, sprite, face, 2.5D rig, profile, memories & chats (%s)" % str(bad_heroes))

	var bad_new_dialogs: Array = []
	for nh in new_heroes:
		var td := DB.hero_tap_dialog(nh)
		var vl := DB.voice(nh, "greet")
		var ok_d: bool = td.has("head") and td.has("body") and td.has("legs") and td.has("prompt")
		ok_d = ok_d and (td["head"] as Array).size() >= 2 and (td["body"] as Array).size() >= 2 and (td["legs"] as Array).size() >= 2
		ok_d = ok_d and str(vl.get("jp", "")) != "" and str(vl.get("en", "")) != ""
		if not ok_d:
			bad_new_dialogs.append(nh)
	check(bad_new_dialogs.is_empty(), "all 21 new heroes have unique JP/EN voice scripts and multi-zone interactive tap dialogues (%s)" % str(bad_new_dialogs))
	check(ResourceLoader.exists("res://audio/voice/zara_greet.wav") and ResourceLoader.exists("res://audio/voice/bellona_greet.wav"), "Voice Lab generated WAVs imported for Zara & Bellona")

	print("[2. New Special Costumes: Aqua Orange, Tamo Artist, Angela Lingerie (special2 + private)]")
	var we := DB.wardrobe_entries()
	check(we.any(func(e): return e["hero"] == "aqua" and e["name"] == "Orange Sunburst"), "Wardrobe lists Aqua - Orange Sunburst")
	check(we.any(func(e): return e["hero"] == "tamo" and e["name"] == "Foxfire Atelier"), "Wardrobe lists Tamo - Foxfire Atelier")
	check(we.any(func(e): return e["hero"] == "angela" and e["key"] == "angela:2" and e["name"] == "Seraphic Silk Lingerie"), "Wardrobe lists Angela - Seraphic Silk Lingerie (2nd special skin)")

	for ch_skin in ["aqua", "tamo", "angela"]:
		if not G.owns(ch_skin):
			G.add_hero(ch_skin)
	G.give({"skin_ticket": 5})
	var aq_si := DB.special_index("aqua")
	var tm_si := DB.special_index("tamo")
	var ag_si1 := DB.special_index("angela")
	var ag_si2 := DB.special2_index("angela")
	check(aq_si > 0 and tm_si > 0 and ag_si1 > 0 and ag_si2 > ag_si1, "special skin indices valid (angela special=%d, special2=%d)" % [ag_si1, ag_si2])
	check(G.buy_costume("aqua", aq_si) == "" and G.skin_unlocked("aqua", aq_si), "buy Aqua Orange Sunburst")
	check(G.buy_costume("tamo", tm_si) == "" and G.skin_unlocked("tamo", tm_si), "buy Tamo Foxfire Atelier")
	check(G.buy_costume("angela", ag_si1) == "" and G.buy_costume("angela", ag_si2) == "" and G.skin_unlocked("angela", ag_si2), "buy both Angela special skins independently")
	check(DB.special_forms("aqua", aq_si).size() == 2 and DB.special_forms("tamo", tm_si).size() == 6 and DB.special_forms("angela", ag_si2).size() == 5, "all 3 new costumes have their progressive stage + evo forms (2, 6, 5)")
	G.s["heroes"]["angela"]["star"] = DB.MAX_STAR
	G.s["heroes"]["angela"]["evo"] = 4
	check(G.set_costume_form("angela", 4, ag_si2) == "" and int(G.hero("angela")["skin"]) == ag_si2 and G.costume_form("angela", ag_si2) == 4, "Angela special2 form selection equips special2 and stores costume_form2")
	check(DB.sprite("aqua", 5, aq_si) != null and DB.sprite("tamo", 5, tm_si) != null and DB.sprite("angela", 5, ag_si2) != null, "all 3 new costumes resolve custom battle sprites")
	check(G.private_path("angela").ends_with("angela_char_private.png") and ResourceLoader.exists(G.private_path("angela")), "Angela private room outfit imported")

	print("[3. 50 Enemies, Progressive Difficulty Tiers & Badge Colors]")
	check(DB.ENEMIES.size() == 50, "total enemies = 50 (got %d)" % DB.ENEMIES.size())
	var tier_power_avg := {}
	var tier_counts := {}
	var bad_enemies: Array = []
	for eid in DB.ENEMIES.keys():
		var e_id := str(eid)
		var t := DB.enemy_tier(e_id)
		var rng_e := DB.attack_range(e_id)
		var rl_e := DB.role_of(e_id)
		var st := DB.stats_for(e_id, 30, 3)
		var pw := DB.power_of(st)
		tier_power_avg[t] = float(tier_power_avg.get(t, 0.0)) + float(pw)
		tier_counts[t] = int(tier_counts.get(t, 0)) + 1
		var ok_e: bool = DB.ENEMY_TIER_ORDER.has(t) and valid_roles.has(rl_e) and rng_e in ["melee", "ranged"]
		ok_e = ok_e and DB.art(e_id, 0) != null and DB.sprite(e_id, 1) != null and DB.face(e_id) != null
		ok_e = ok_e and DB.PET_LINES.has(e_id) and (DB.PET_LINES[e_id] as Array).size() == 5
		ok_e = ok_e and DB.char_rig(DB.art(e_id, 0)).has("neck")
		if not ok_e:
			bad_enemies.append(e_id)
	check(bad_enemies.is_empty(), "all 50 enemies have tier, role, melee/ranged tag, art, sprite, face, 2.5D rig & pet lines (%s)" % str(bad_enemies))

	var active_tiers := ["EASY", "NORMAL", "MIDDLE", "HARD", "ULTRA_HARD", "DEVIL", "DEMON_LORD"]
	var monotonic := true
	var prev_avg := 0.0
	for at in active_tiers:
		var avg := float(tier_power_avg.get(at, 0.0)) / maxf(1.0, float(tier_counts.get(at, 1)))
		if avg <= prev_avg:
			monotonic = false
		prev_avg = avg
	check(monotonic, "enemy average combat power strictly increases with Difficulty Tier (EASY -> DEMON_LORD)")
	check(DB.enemy_tier_color("slime") == Color("#9aa0ab") and DB.enemy_tier_color("gru") == Color("#ff2f86") and DB.ENEMY_TIER_COLOR["EX_VOID"] == Color("#120a24"), "difficulty tier badge colours match 7 Dec spec")

	print("[4. Admin Mode Code DEUZMACHINA & Interactive Hero Dialogue Actions]")
	var adm_save: Dictionary = G.s.duplicate(true)
	G.s = G.new_state()
	G._check_day()
	var adm_res: Dictionary = G.redeem("deuz-machina")
	check(bool(adm_res.get("admin", false)) and G.s["heroes"].size() == 67, "DEUZMACHINA unlocks all 67 heroes")
	check(DB.wardrobe_entries().all(func(e): return G.skin_unlocked(str(e["hero"]), int(e["idx"]))), "DEUZMACHINA unlocks every special costume (incl. special2)")
	check(DB.ENEMIES.keys().all(func(e): return G.kills_of(str(e)) >= 1200 and G.form_unlocked(str(e), DB.art_list(str(e)).size() - 1)), "DEUZMACHINA unlocks all 50 enemies and all evolution forms")
	var l1: String = G.tap_hero("zara")
	var l2: String = G.tap_hero("zara")
	var dlg: Array = G.hero_interact_dialogue("zara")
	check(l1 != "" and l2 != "" and l1 != l2, "tapping Zara cycles through her unique interactive click lines")
	check(dlg.size() == 2 and str(dlg[1][0]) == "?" and (dlg[1][2] as Array).size() == 2, "hero_interact_dialogue builds Zara's 2-choice interactive dialogue")
	G.s = adm_save

	print("[5. Combat Overhaul: Melee vs Ranged Basic Attack + Skill Weaving & Visual Trails]")
	var allies := [
		{"id": "zara", "cell": Vector2i(2, 1), "level": 60, "star": 5},
		{"id": "bellona", "cell": Vector2i(0, 1), "level": 60, "star": 5},
		{"id": "helia", "cell": Vector2i(2, 0), "level": 60, "star": 5},
		{"id": "miyu", "cell": Vector2i(1, 2), "level": 60, "star": 5},
		{"id": "sora", "cell": Vector2i(0, 2), "level": 60, "star": 5},
	]
	var foes := [
		{"id": "gru", "cell": Vector2i(0, 1), "level": 78, "star": 6, "boss": true},
		{"id": "sol", "cell": Vector2i(0, 0), "level": 78, "star": 6},
		{"id": "pixie", "cell": Vector2i(2, 1), "level": 78, "star": 6},
		{"id": "wyrm", "cell": Vector2i(1, 2), "level": 78, "star": 6},
		{"id": "orbis_bunny", "cell": Vector2i(2, 0), "level": 78, "star": 6},
	]
	var sim := BattleSim.new()
	sim.setup(allies, foes, 712)
	sim.run()
	var saw_basic_melee := false
	var saw_basic_ranged := false
	var saw_skill_melee := false
	var saw_skill_ranged := false
	var saw_shield_team := false
	for ev in sim.events:
		if ev["t"] == "act":
			var is_b := bool(ev.get("basic", false))
			var rg := str(ev.get("range", ""))
			if is_b and rg == "melee":
				saw_basic_melee = true
			elif is_b and rg == "ranged":
				saw_basic_ranged = true
			elif not is_b and rg == "melee":
				saw_skill_melee = true
			elif not is_b and rg == "ranged":
				saw_skill_ranged = true
		elif ev["t"] == "status" and str(ev.get("kind", "")) == "SHIELD":
			saw_shield_team = true
	check(saw_basic_melee and saw_basic_ranged and saw_skill_melee and saw_skill_ranged, "BattleSim weaves melee & ranged Basic Attacks and Skills (bm=%s br=%s sm=%s sr=%s)" % [saw_basic_melee, saw_basic_ranged, saw_skill_melee, saw_skill_ranged])
	check(saw_shield_team, "Buffer/Tank team shields fire in combat")

	var fx_node := SkillFX.new()
	root.add_child(fx_node)
	fx_node.dash_trail(Vector2(200, 300), Vector2(680, 320), Color("#ff5c8a"), 28.0)
	fx_node.projectile_trail(Vector2(220, 260), Vector2(760, 300), Color("#7ef0ff"), 22.0, 36.0)
	check(fx_node.fx.size() == 2 and fx_node.fx[0]["kind"] == "dash_trail" and fx_node.fx[1]["kind"] == "proj_trail", "SkillFX registers melee dash_trail & ranged projectile_trail")
	fx_node._process(0.12)
	check(fx_node.fx.size() == 2, "SkillFX advances melee & ranged trails cleanly")
	fx_node.free()
