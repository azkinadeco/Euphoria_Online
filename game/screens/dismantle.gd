extends Screen
## Dismantle: turn duplicate hero cards (Game.copies) into Evo Crystals + Gold, and manage the hero inventory
## size. Tap a card to pick one more copy (tapping past the last copy clears it). Quick picks never take UR+
## cards; dismantling UR+ asks first. params: {"id": hero} preselects that hero's duplicates.

var _pick := {}            # hero id -> copies picked
static var _filt := "ALL"   # rarity filter of the grid (remembered for the session)
var _grid: HFlowContainer
var _side: VBoxContainer

func build() -> void:
	set_bg("hell", 0.62)
	ambient(Color(0.85, 0.7, 1.0), 18)
	header("DISMANTLE", ["gold", "star_stone"])
	tutorial("dismantle")
	if params.has("id") and Game.copies(str(params["id"])) > 0:
		_pick[str(params["id"])] = Game.copies(str(params["id"]))
	var b := body(76)
	var lp := UI.panel()
	lp.anchor_right = 0.63
	lp.anchor_bottom = 1.0
	b.add_child(lp)
	var sc := DragScroll.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	lp.add_child(sc)
	_grid = HFlowContainer.new()
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid.add_theme_constant_override("h_separation", 10)
	_grid.add_theme_constant_override("v_separation", 10)
	sc.add_child(_grid)
	var rp := UI.panel()
	rp.anchor_left = 0.645
	rp.anchor_right = 1.0
	rp.anchor_bottom = 1.0
	b.add_child(rp)
	var rsc := DragScroll.new()
	rsc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rp.add_child(rsc)
	_side = UI.vbox(10)
	_side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rsc.add_child(_side)
	_render()

func refresh() -> void:
	super.refresh()

func _ids() -> Array:
	var ids: Array = Game.s["copies"].keys().filter(func(k): return Game.copies(str(k)) > 0)
	ids.sort_custom(func(a, b):
		var ra := DB.rarity_rank(DB.rarity_of(str(a)))
		var rb := DB.rarity_rank(DB.rarity_of(str(b)))
		return ra < rb if ra != rb else str(a) < str(b))
	return ids

func _render() -> void:
	for c in _grid.get_children():
		c.queue_free()
	for c in _side.get_children():
		c.queue_free()
	var ids := _ids()
	if ids.is_empty():
		_grid.add_child(_empty_state())
	for id in ids:
		var r := DB.rarity_of(str(id))
		if _filt == "N & R" and not r in ["N", "R"]:
			continue
		if _filt == "SR" and r != "SR":
			continue
		if _filt == "SSR+" and DB.rarity_rank(r) < DB.rarity_rank("SSR"):
			continue
		_grid.add_child(_card(str(id)))
	_side_panel()

## No duplicates yet: show where they come from, what they are worth, and a way to go get some
## (instead of one line of text in a big empty panel).
func _empty_state() -> Control:
	var em := UI.vbox(14)
	# a flow container gives children only their minimum width: fill the panel's width
	var fit := func():
		if is_instance_valid(em):
			em.custom_minimum_size = Vector2(maxf(480.0, _grid.size.x - 4.0), 0)
	fit.call()
	_grid.resized.connect(fit)
	var top := UI.hbox(14)
	var ic := UI.tex_rect(DB.icon("icon_gacha"), Vector2(64, 64))
	top.add_child(ic)
	var tv := UI.vbox(2)
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tv.add_child(UI.label("NO DUPLICATE CARDS YET", 20, UI.GOLD, 3))
	tv.add_child(UI.wrap_label("Duplicates are not waste: they raise Stars and Evolution, or turn into Evo Crystals here.", 14, UI.MUTED))
	top.add_child(tv)
	em.add_child(top)
	# how a duplicate travels: summon -> card -> star up / dismantle
	var flow := UI.hbox(8)
	var steps := [["icon_gacha", "SUMMON", "Pull a hero you already own"], ["item_star_stone", "DUPLICATE CARD", "It waits here in your inventory"],
		["icon_awakening", "STAR UP  or  DISMANTLE", "Raise her Stars, or melt it for Evo Crystals + Gold"]]
	for i in steps.size():
		var st: Array = steps[i]
		var sp := UI.styled_panel(Color(1, 1, 1, 0.04), Color(UI.GOLD, 0.35), 12, 1, 10)
		sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sp.custom_minimum_size = Vector2(150, 0)
		var sv := UI.vbox(4)
		sv.alignment = BoxContainer.ALIGNMENT_CENTER
		var si := UI.tex_rect(DB.icon(str(st[0])), Vector2(0, 40))
		sv.add_child(si)
		var sl := UI.label(str(st[1]), 14, UI.GOLD, 2)
		sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sv.add_child(sl)
		var sd := UI.wrap_label(str(st[2]), 13, UI.MUTED)
		sd.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sv.add_child(sd)
		sp.add_child(sv)
		flow.add_child(sp)
		if i < steps.size() - 1:
			var ar := UI.label("▶", 18, Color(UI.GOLD, 0.7))
			ar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			flow.add_child(ar)
	em.add_child(flow)
	# what one card is worth, per rarity
	em.add_child(UI.label("ONE DUPLICATE IS WORTH", 14, UI.GOLD, 2))
	var worth := HFlowContainer.new()
	worth.add_theme_constant_override("h_separation", 8)
	worth.add_theme_constant_override("v_separation", 8)
	for r in ["N", "R", "SR", "SSR", "UR"]:
		var wp := UI.styled_panel(Color(0, 0, 0, 0.3), Color(DB.RARITY_COLOR[r], 0.6), 10, 1, 6)
		var wh := UI.hbox(6)
		wh.add_child(UI.rarity_tag(r, 13))
		wh.add_child(UI.tex_rect(DB.icon("item_star_stone"), Vector2(20, 20)))
		wh.add_child(UI.label("x%d" % DB.dismantle_crystals(r), 14, Color.WHITE))
		wp.add_child(wh)
		worth.add_child(wp)
	em.add_child(worth)
	var btns := UI.hbox(10)
	var g := UI.button("GO TO SUMMON", func(): main.go("gacha"), "GoldButton", Vector2(200, 46))
	btns.add_child(g)
	btns.add_child(UI.button("STAR UP HEROES", func(): main.go("heroes"), "", Vector2(200, 46)))
	em.add_child(btns)
	return em

func _card(id: String) -> Control:
	var have := Game.copies(id)
	var picked := int(_pick.get(id, 0))
	var b := Button.new()
	b.theme_type_variation = "FlatButton"
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(118, 178)
	var card := HeroCard.new(id, Vector2(118, 150), {"copy": true, "lazy": true, "show_level": false})
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(card)
	var cnt := UI.label("x%d" % have, 16, Color.WHITE, 4)
	cnt.position = Vector2(8, 6)
	b.add_child(cnt)
	var sel := UI.label("PICKED %d / %d" % [picked, have] if picked > 0 else "tap to pick", 13, UI.GOLD if picked > 0 else UI.MUTED, 3)
	sel.position = Vector2(0, 154)
	sel.size = Vector2(118, 20)
	sel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.add_child(sel)
	if picked > 0:
		card.set_selected(true)
	b.pressed.connect(func():
		var n := int(_pick.get(id, 0)) + 1
		if n > Game.copies(id):
			_pick.erase(id)
		else:
			_pick[id] = n
		Game.sfx("ui_click")
		_render())
	return b

func _side_panel() -> void:
	var cap := UI.hbox(8)
	cap.add_child(UI.label("HERO INVENTORY", 16, UI.GOLD, 3))
	_side.add_child(cap)
	_side.add_child(UI.label("%d / %d cards  (heroes %d + duplicates %d)" % [Game.hero_cards(), Game.hero_slots(), Game.s["heroes"].size(), Game.total_copies()], 14, Color.WHITE))
	var bar := UI.bar(Game.hero_cards(), Game.hero_slots(), "GoldBar", 10)
	_side.add_child(bar)
	var ex := UI.button("+%d SLOTS  (%d Gems)" % [DB.HERO_SLOTS_STEP, DB.HERO_SLOTS_PRICE] if Game.hero_slots() < DB.HERO_SLOTS_MAX else "MAX SIZE", func():
		var err := Game.expand_hero_slots()
		main.toast(err if err != "" else "Hero inventory: %d slots" % Game.hero_slots(), UI.RED if err != "" else UI.GREEN)
		_render(), "", Vector2(0, 42))
	ex.disabled = Game.hero_slots() >= DB.HERO_SLOTS_MAX
	_side.add_child(ex)
	var ad := CheckButton.new()
	ad.text = "Auto-dismantle N & R duplicates"
	ad.button_pressed = bool(Game.s["settings"].get("auto_dismantle", false))
	ad.focus_mode = Control.FOCUS_NONE
	ad.add_theme_font_size_override("font_size", 14)
	ad.tooltip_text = "New N and R duplicates from summons become Evo Crystals at once and never fill the inventory."
	ad.toggled.connect(func(on):
		Game.s["settings"]["auto_dismantle"] = on
		Game.mark_dirty()
		Game.sfx("ui_click"))
	_side.add_child(ad)
	var fr := UI.hbox(5)
	for f in ["ALL", "N & R", "SR", "SSR+"]:
		var fk: String = f
		var fb := UI.button(fk, func(): _filt = fk; _render(), "TabButton", Vector2(0, 34))
		fb.toggle_mode = true
		fb.button_pressed = _filt == fk
		fb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fb.add_theme_font_size_override("font_size", 13)
		fr.add_child(fb)
	_side.add_child(fr)
	var smart := UI.button("SMART PICK  (keep cards for each next Star Up)", func():
		var plan := Game.dismantle_smart_plan()
		_pick = plan
		if plan.is_empty():
			main.toast("No spare cards: every duplicate is needed for a next Star Up / Evolution.", UI.MUTED)
		_render(), "GoldButton", Vector2(0, 40))
	smart.add_theme_font_size_override("font_size", 13)
	_side.add_child(smart)
	_side.add_child(UI.label("QUICK PICK", 15, UI.GOLD, 3))
	var qa := UI.hbox(8)
	for q in [["N & R", ["N", "R"]], ["SR", ["SR"]], ["SSR", ["SSR"]]]:
		var rar: Array = q[1]
		var qb := UI.button(str(q[0]), func():
			var plan := Game.dismantle_plan(rar)
			for k in plan.keys():
				_pick[k] = plan[k]
			if plan.is_empty():
				main.toast("No %s duplicates." % str(q[0]), UI.MUTED)
			_render(), "", Vector2(0, 40))
		qb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		qa.add_child(qb)
	_side.add_child(qa)
	_side.add_child(UI.wrap_label("Quick picks never take UR or rarer cards — tap those yourself.", 12, UI.MUTED))
	# reward preview
	var n := 0
	var crystals := 0
	var gold := 0
	var rare := false
	for id in _pick.keys():
		var k := int(_pick[id])
		n += k
		crystals += DB.dismantle_crystals(DB.rarity_of(str(id))) * k
		gold += 1000 * (DB.rarity_rank(DB.rarity_of(str(id))) + 1) * k
		if DB.rarity_rank(DB.rarity_of(str(id))) >= DB.rarity_rank("UR"):
			rare = true
	var rv := UI.styled_panel(Color(0.1, 0.05, 0.18, 0.85), Color("#d8b4ff", 0.5), 10, 1, 10)
	var rvv := UI.vbox(6)
	rv.add_child(rvv)
	rvv.add_child(UI.label("%d card(s) picked" % n, 16, Color.WHITE, 2))
	var rr := UI.hbox(10)
	rr.add_child(UI.tex_rect(DB.icon("item_star_stone"), Vector2(30, 30)))
	rr.add_child(UI.label("+%s Evo Crystals" % Game.fmt(crystals), 16, Color("#9fd0ff"), 2))
	rvv.add_child(rr)
	var gr := UI.hbox(10)
	gr.add_child(UI.tex_rect(DB.icon("icon_gold"), Vector2(30, 30)))
	gr.add_child(UI.label("+%s Gold" % Game.fmt(gold), 16, UI.GOLD, 2))
	rvv.add_child(gr)
	_side.add_child(rv)
	var row := UI.hbox(8)
	var go := UI.button("DISMANTLE", func():
		if rare:
			main.confirm("Dismantle UR-or-rarer duplicate cards? They are hard to get and also raise that hero's stars.", _do, "DISMANTLE")
		else:
			_do(), "GoldButton", Vector2(0, 48))
	go.disabled = n == 0
	go.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(go)
	var cl := UI.button("CLEAR", func(): _pick.clear(); _render(), "", Vector2(110, 48))
	cl.disabled = n == 0
	row.add_child(cl)
	_side.add_child(row)

func _do() -> void:
	var r := Game.dismantle_many(_pick)
	_pick.clear()
	if r.is_empty():
		return
	Game.sfx("awakening")
	main.show_rewards("DISMANTLED", r)
	_render()
