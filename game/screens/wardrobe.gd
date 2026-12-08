extends Screen
## Wardrobe: Special Skins — exclusive outfits bought with a Skin Ticket or Gems.

var _sel_key := ""

func _find_entry(entries: Array, key: String, idx_hint: int = -1) -> Dictionary:
	if idx_hint >= 0:
		for e in entries:
			if str(e["hero"]) == key and int(e["idx"]) == idx_hint:
				return e
	for e in entries:
		if str(e["key"]) == key:
			return e
	for e in entries:
		if str(e["hero"]) == key:
			return e
	return entries[0] if not entries.is_empty() else {}

func build() -> void:
	var entries: Array = DB.wardrobe_entries()
	var want := str(params.get("key", params.get("hero", entries[0]["key"] if not entries.is_empty() else "")))
	var cur_e := _find_entry(entries, want, int(params.get("idx", -1)))
	_sel_key = str(cur_e.get("key", ""))
	set_bg("blackmarket", 0.55)
	var fx := FestivalFX.new("firefly", Color("#ffd479"), 34)
	add_child(fx)
	move_child(fx, mini(2, get_child_count() - 1))
	header("WARDROBE", ["gems", "skin_ticket"])
	var b := body(76)
	# ---- left: skin list
	var lp := UI.panel()
	lp.anchor_right = 0.26
	lp.anchor_bottom = 1.0
	b.add_child(lp)
	var lv := UI.vbox(8)
	lp.add_child(UI.scroll(lv))
	var owned_n := 0
	for e in entries:
		if Game.skin_unlocked(str(e["hero"]), int(e["idx"])):
			owned_n += 1
	var th := UI.hbox(6)
	lv.add_child(th)
	var tl := UI.label("SPECIAL SKINS", 15, UI.GOLD, 3)
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	th.add_child(tl)
	th.add_child(UI.label("%d / %d owned" % [owned_n, entries.size()], 12, UI.MUTED, 0))
	var cb := UI.bar(owned_n, maxi(1, entries.size()), "", 5)
	cb.add_theme_stylebox_override("fill", UI.style(Color("#ff8fb8"), Color.TRANSPARENT, 3, 0, 0))
	lv.add_child(cb)
	for e in entries:
		var ekey := str(e["key"])
		var hid := str(e["hero"])
		var eidx := int(e["idx"])
		var ename := str(e["name"])
		var owned := Game.skin_unlocked(hid, eidx)
		var btn := Button.new()
		btn.theme_type_variation = "FlatButton"
		btn.focus_mode = Control.FOCUS_NONE
		btn.custom_minimum_size = Vector2(0, 84)
		var fr := Panel.new()
		fr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		fr.add_theme_stylebox_override("panel", UI.style(Color(0.08, 0.05, 0.14, 0.95), UI.GOLD if ekey == _sel_key else Color("#4a3a6e"), 10, 3 if ekey == _sel_key else 1, 0))
		fr.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
		fr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(fr)
		var face := UI.face_rect(hid, Vector2(72, 72), eidx)
		face.position = Vector2(6, 6)
		face.size = Vector2(72, 72)
		fr.add_child(face)
		var nm := UI.label(ename, 13, Color.WHITE, 3)
		nm.position = Vector2(86, 10)
		nm.size = Vector2(200, 20)
		fr.add_child(nm)
		fr.add_child(_tag(DB.name_of(hid), Vector2(86, 32), Color("#d4b8ff")))
		fr.add_child(_tag("OWNED" if owned else "NEW", Vector2(86, 52), UI.GREEN if owned else Color("#ff8fb8")))
		btn.pressed.connect(func():
			Game.sfx("ui_click")
			main.replace("wardrobe", {"key": ekey, "hero": hid, "idx": eidx}))
		lv.add_child(btn)
	if cur_e.is_empty():
		return
	var _sel := str(cur_e["hero"])
	var idx := int(cur_e["idx"])
	var skin_title := str(cur_e["name"])
	var is_event_skin := bool(cur_e.get("event", false))
	# ---- centre: big animated preview
	var glow := TextureRect.new()
	glow.texture = load("res://art/ui/rays.png")
	glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	glow.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	glow.anchor_left = 0.27
	glow.anchor_right = 0.7
	glow.anchor_bottom = 1.0
	glow.modulate = Color(1, 0.85, 0.6, 0.5)
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE   # it spins: its corners sweep over the skin list and buttons
	var gm := CanvasItemMaterial.new()
	gm.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	glow.material = gm
	b.add_child(glow)
	glow.resized.connect(func(): glow.pivot_offset = glow.size * 0.5)
	glow.create_tween().set_loops().tween_property(glow, "rotation", TAU, 50.0).from(0.0)
	var art := UI.tex_rect(DB.art(_sel, idx))
	art.anchor_left = 0.27
	art.anchor_right = 0.7
	art.anchor_bottom = 1.0
	UI.live(art, Color("#ffe6a3"))
	b.add_child(art)
	UI.fade_in(art, 0.5, Vector2(0, 30))
	# ---- right: details & purchase
	var rp := UI.panel()
	rp.anchor_left = 0.71
	rp.anchor_right = 1.0
	rp.anchor_bottom = 1.0
	b.add_child(rp)
	var v := UI.vbox(10)
	rp.add_child(v)
	v.add_child(UI.label("✦ SPECIAL SKIN ✦", 14, UI.GOLD, 3))
	v.add_child(UI.wrap_label(skin_title, 24, Color.WHITE))
	var who := UI.label(DB.name_of(_sel) + "  •  " + DB.title_of(_sel), 13, Color("#d4b8ff"), 2)
	who.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	who.custom_minimum_size.x = 120
	v.add_child(who)
	v.add_child(UI.wrap_label("Exclusive outfit — not available from Star Up or Bond.", 13, UI.MUTED))
	var bon := UI.hbox(6)
	v.add_child(bon)
	for t in ["+10% ATK", "+10% HP", "LIVE ART"]:
		var bp := UI.styled_panel(Color(UI.GREEN, 0.14) if t != "LIVE ART" else Color(1, 0.8, 0.4, 0.14), UI.GREEN if t != "LIVE ART" else UI.GOLD, 8, 1, 4.0)
		bp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var bl := UI.label(t, 12, UI.GREEN if t != "LIVE ART" else UI.GOLD, 2)
		bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		bp.add_child(bl)
		bon.add_child(bp)
	# outfit line-up: every outfit of this hero, the special one framed in gold
	v.add_child(UI.label("OUTFIT LINE-UP", 12, UI.GOLD, 2))
	var lu := HFlowContainer.new()
	lu.add_theme_constant_override("h_separation", 5)
	lu.add_theme_constant_override("v_separation", 5)
	v.add_child(lu)
	var n_art := DB.art_list(_sel).size()
	for k in n_art:
		var sp := k == idx
		var un := Game.owns(_sel) and Game.skin_unlocked(_sel, k)
		var cell := Control.new()
		cell.custom_minimum_size = Vector2(38, 38)
		var ft := UI.face_rect(_sel, Vector2.ZERO, k)
		ft.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		if not un:
			ft.modulate = Color(0.35, 0.35, 0.4)
		cell.add_child(ft)
		var ring := Panel.new()
		ring.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ring.add_theme_stylebox_override("panel", UI.style(Color.TRANSPARENT, UI.GOLD if sp else Color(1, 1, 1, 0.2), 6, 2 if sp else 1, 0))
		cell.add_child(ring)
		cell.tooltip_text = DB.special_skin_name(_sel, k) if DB.is_special_skin(_sel, k) else "Outfit %d" % (k + 1)
		lu.add_child(cell)
	# the costume grows with the hero: preview every stage / evolution and the rank it needs
	var forms := DB.special_forms(_sel, idx)
	if not forms.is_empty():
		v.add_child(UI.label("COSTUME STAGES  (%d)" % forms.size(), 12, Color("#ffb8d6"), 2))
		var fl := HFlowContainer.new()
		fl.add_theme_constant_override("h_separation", 5)
		fl.add_theme_constant_override("v_separation", 5)
		v.add_child(fl)
		for k in forms.size():
			var fm: Dictionary = forms[k]
			var open := Game.costume_form_unlocked(_sel, k, idx)
			var cell := Control.new()
			cell.custom_minimum_size = Vector2(44, 56)
			var ft := UI.tex_rect(DB.bust_tex(DB.tex(str(fm["base"])), 1.25), Vector2.ZERO, true)
			ft.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			if not open:
				ft.modulate = Color(0.45, 0.45, 0.5)
			cell.add_child(ft)
			var ring := Panel.new()
			ring.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ring.add_theme_stylebox_override("panel", UI.style(Color.TRANSPARENT, Color("#b96bff") if str(fm["kind"]) == "evo" else Color(1, 1, 1, 0.3), 6, 1, 0))
			cell.add_child(ring)
			cell.tooltip_text = "%s  •  %s" % [DB.costume_form_label(fm), "open" if open else "needs " + str(Game.costume_form_req(_sel, k, idx)["label"])]
			fl.add_child(cell)
		v.add_child(UI.wrap_label("Stages open at 4★ / 5★, evolutions at 6★ and with each Evolution tier. Change it in the Private Room or Hero Detail > OUTFITS.", 11, UI.MUTED))
	var owned2 := Game.skin_unlocked(_sel, idx)
	if not Game.owns(_sel):
		var np := UI.styled_panel(Color(1, 0.4, 0.5, 0.1), Color("#ff8a9a", 0.6), 10, 1, 8.0)
		v.add_child(np)
		var nv := UI.vbox(6)
		np.add_child(nv)
		nv.add_child(UI.wrap_label("Recruit %s to wear this skin." % DB.name_of(_sel), 14, Color("#ff8a9a")))
		nv.add_child(UI.button("FIND HER IN SUMMON", func(): main.go("gacha"), "", Vector2(0, 42)))
	elif owned2:
		var eq := int(Game.hero(_sel).get("skin", 0)) == idx
		v.add_child(UI.button("EQUIPPED" if eq else "WEAR NOW", func():
			Game.set_skin(_sel, idx)
			Game.sfx("star_up")
			main.toast("%s is wearing %s!" % [DB.name_of(_sel).split(" ")[0], skin_title], Color("#ff8fb8"))
			main.replace("wardrobe", {"key": _sel_key, "hero": _sel, "idx": idx}), "" if eq else "GoldButton", Vector2(0, 52)))
	elif is_event_skin:
		var live := str(DB.EVENT.get("skin", "")) == _sel
		var ep := UI.styled_panel(Color(1, 0.35, 0.43, 0.14), Color("#ff5a6e"), 12, 1, 10)
		var ev := UI.vbox(2)
		ep.add_child(ev)
		ev.add_child(UI.label("EVENT EXCLUSIVE", 13, Color("#ff9aa8"), 2))
		ev.add_child(UI.wrap_label("Earn it in the %s event exchange." % DB.EVENT_SKINS[_sel], 14, Color.WHITE))
		v.add_child(ep)
		var gb := UI.button("GO TO EVENT ▶" if live else "EVENT ENDED", func(): main.go("event"), "GoldButton", Vector2(0, 52))
		gb.disabled = not live
		v.add_child(gb)
	else:
		var tickets := Game.amount("skin_ticket")
		var tb := UI.button("USE SKIN TICKET  (%d)" % tickets, func(): _buy(_sel, idx, skin_title), "GoldButton", Vector2(0, 52))
		tb.icon = DB.icon("item_skin_ticket")
		tb.add_theme_constant_override("icon_max_width", 30)
		tb.disabled = tickets <= 0
		v.add_child(tb)
		var gb := UI.button(Game.fmt(DB.SPECIAL_PRICE), func(): _buy(_sel, idx, skin_title), "", Vector2(0, 48))
		gb.icon = DB.icon("icon_gem")
		gb.add_theme_constant_override("icon_max_width", 26)
		if Game.amount("gems") < DB.SPECIAL_PRICE:
			gb.add_theme_color_override("font_color", Color("#ff7a7a"))
		v.add_child(gb)
		v.add_child(UI.wrap_label("Skin Tickets: Mailbox gifts and Commander Road (Lv.50 & Lv.100).", 12, UI.MUTED))
	v.add_child(UI.spacer(false))
	v.add_child(UI.button("VIEW HERO", func(): main.go("hero_detail", {"id": _sel}), "", Vector2(0, 42)))

func _tag(text: String, pos: Vector2, col: Color) -> Label:
	var l := UI.label(text, 11, col, 2)
	l.position = pos
	return l

func _buy(hid: String, idx: int, skin_title: String) -> void:
	var use_ticket := Game.amount("skin_ticket") > 0
	main.confirm("Unlock %s for %s?" % [skin_title, "1 Skin Ticket" if use_ticket else "%s Gems" % Game.fmt(DB.SPECIAL_PRICE)], func():
		var err := Game.buy_costume(hid, idx)
		if err != "":
			main.toast(err, UI.RED)
			return
		Game.set_skin(hid, idx)
		Game.sfx("awakening")
		Game.voice(hid, "bond")
		main.dialogue([[hid, "...Do you like it? I wore it just for you, Commander."]], func(): main.replace("wardrobe", {"key": _sel_key, "hero": hid, "idx": idx}), "", false, hid, "%s_special_%d" % [hid, idx]), "UNLOCK")
