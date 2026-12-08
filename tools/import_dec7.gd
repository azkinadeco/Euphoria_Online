extends SceneTree
## Headless C++-speed importer for the 7 December 2026 update:
## - 21 New Heroes (Karakter Euphoria Online/hero/HERO UPDATE 7 DESEMBER)
## - 3 New Costumes (Karakter Euphoria Online/Costume/Hero/NEW SKIN UPDATE 7 DESEMBER)
## - 17 New Enemies (ENEMY UPDATE 7 DESEMBER + Gru)
## Cuts out stray white backgrounds, crops alpha bounds, resizes (1200px art / 512px sprites),
## generates 2.5D depth maps (art/depth/*_depth.png), measures 2.5D pivot rigs (data/char_rigs.json)
## and head face crops (data/face_crops.json), and updates data/character_database.json.

const HERO_SPECS := [
	# [folder, id, display_name, title, element, class, type, theme_color]
	["Zara", "zara", "Zara", "VOID EMPRESS OF ETERNITY", "CHAOS", "ASSASSIN", "BURST", "#9b5cff"],
	["Bellona Bulwark", "bellona", "Bellona Bulwark", "AEGIS OF THE IRON CITADEL", "EARTH", "TANK", "DEFENSE", "#e0b45c"],
	["Helia", "helia", "Helia", "SOLAR DAWN VALKYRIE", "LIGHT", "WARRIOR", "BURST", "#ffb84d"],
	["Sirenna", "sirenna", "Sirenna", "ABYSSAL TIDAL DIVA", "WATER", "WARRIOR", "AOE", "#4ad4ff"],
	["Asmodea", "asmodea", "Asmodea", "CRIMSON SIN SOVEREIGN", "FIRE", "WARRIOR", "AOE", "#ff3b6b"],
	["Azazela", "azazela", "Azazela", "FALLENSTAR REAPER", "DARK", "WARRIOR", "BURST", "#b86bff"],
	["Cassia", "cassia", "Cassia", "PHANTOM ROSE DUELIST", "WIND", "ASSASSIN", "BURST", "#ff6fa8"],
	["Lumina Cleave", "lumina", "Lumina Cleave", "STARLIGHT GREATSWORD", "LIGHT", "ASSASSIN", "BURST", "#ffe47a"],
	["Mashiro", "mashiro", "Mashiro", "FROSTBLOSSOM SPELLBLADE", "ICE", "MAGE", "BURST", "#a8e6ff"],
	["Ru", "ru", "Ru", "SHADOWFANG KUNOICHI", "DARK", "ASSASSIN", "BURST", "#9d7aff"],
	["Stella Aegis", "stella", "Stella Aegis", "CELESTIAL BASTION KNIGHT", "LIGHT", "TANK", "DEFENSE", "#ffd97d"],
	["Yume", "yume", "Yume", "DREAMWEAVER BLADE", "CHAOS", "ASSASSIN", "BURST", "#ff8ad8"],
	["Kazumi", "kazumi", "Kazumi", "STORMWIND GUNBLADE", "WIND", "WARRIOR", "AOE", "#6be3a8"],
	["Lunar", "lunar", "Lunar", "CRESCENT ECLIPSE HUNTER", "DARK", "ASSASSIN", "BURST", "#8fa8ff"],
	["Noel", "noel", "Noel", "WINTER RUNE ENCHANTRESS", "ICE", "MAGE", "AOE", "#8fe0ff"],
	["Osuri", "osuri", "Osuri", "JADE LOTUS ASSASSIN", "WIND", "ASSASSIN", "BURST", "#5ce0a0"],
	["Scarlet Imperia", "scarlet", "Scarlet Imperia", "IMPERIAL CRIMSON SNIPER", "FIRE", "ASSASSIN", "BURST", "#ff4757"],
	["Sora Nightfall", "sora", "Sora Nightfall", "DUSKWING NIGHTBLADE", "LIGHTNING", "ASSASSIN", "BURST", "#a78bfa"],
	["Maxima", "maxima", "Maxima", "TITANIUM FORTRESS GUARD", "EARTH", "TANK", "DEFENSE", "#d9a05b"],
	["Miyu", "miyu", "Miyu", "STARSONG HARMONIST", "LIGHT", "BUFFER", "SUPPORT", "#ffb8e0"],
	["Mona", "mona", "Mona", "ASTRAL MIRROR WITCH", "WATER", "MAGE", "AOE", "#6bb8ff"],
]

const SKIN_SPECS := [
	# [folder, hero_id, state_key ("special" or "special2")]
	["Aqua Skin Orange", "aqua", "special"],
	["Tamo Skin Artist", "tamo", "special"],
	["Angela Skin Lingerie", "angela", "special2"],
]

const ENEMY_SPECS := [
	# [rel_folder, id, display_name, title, element, class]
	["New Enemy 4 november part2 /Gru", "gru", "Gru", "DREADBONE DEMON LORD", "DARK", "ASSASSIN"],
	["ENEMY UPDATE 7 DESEMBER/Aeko", "aeko", "Aeko", "CRIMSON HORN FIEND", "FIRE", "WARRIOR"],
	["ENEMY UPDATE 7 DESEMBER/Orbis Bunny", "orbis_bunny", "Orbis Bunny", "ORBITAL CANNON HARBINGER", "LIGHTNING", "ASSASSIN"],
	["ENEMY UPDATE 7 DESEMBER/Tenchu", "tenchu", "Tenchu", "BLOODMOON TENGU BLADE", "WIND", "ASSASSIN"],
	["ENEMY UPDATE 7 DESEMBER/Undying", "undying", "Undying", "LICH QUEEN OF ASH", "DARK", "MAGE"],
	["ENEMY UPDATE 7 DESEMBER/Vespera", "vespera", "Vespera", "NIGHTSTING MATRIARCH", "CHAOS", "ASSASSIN"],
	["ENEMY UPDATE 7 DESEMBER/Bona", "bona", "Bona", "CURSED MARIONETTE IDOL", "DARK", "BUFFER"],
	["ENEMY UPDATE 7 DESEMBER/Gilda", "gilda", "Gilda", "GILDED VALKYRIE HERETIC", "LIGHT", "WARRIOR"],
	["ENEMY UPDATE 7 DESEMBER/Sol", "sol", "Sol", "SUNFORGED COLOSSUS", "FIRE", "TANK"],
	["ENEMY UPDATE 7 DESEMBER/Vaelith Nova", "vaelith_nova", "Vaelith Nova", "SUPERNOVA STARBREAKER", "CHAOS", "WARRIOR"],
	["ENEMY UPDATE 7 DESEMBER/Wyrm", "wyrm", "Wyrm", "ABYSSAL RUNE WYRM", "ICE", "BUFFER"],
	["ENEMY UPDATE 7 DESEMBER/Yvar", "yvar", "Yvar", "FROSTPYRE RUNEMAGE", "ICE", "MAGE"],
	["ENEMY UPDATE 7 DESEMBER/Dra", "dra", "Dra", "SCALED DRAKE BRAWLER", "FIRE", "WARRIOR"],
	["ENEMY UPDATE 7 DESEMBER/Snuki", "snuki", "Snuki", "SNOWTAIL ILLUSIONIST", "ICE", "MAGE"],
	["ENEMY UPDATE 7 DESEMBER/Liewom", "liewom", "Liewom", "SPOREBLOOM TRICKSTER", "EARTH", "BUFFER"],
	["ENEMY UPDATE 7 DESEMBER/Pixie", "pixie", "Pixie", "DEWDROP FAIRY MENDER", "WIND", "HEALER"],
	["ENEMY UPDATE 7 DESEMBER/SL-013", "sl_013", "SL-013", "PROTOTYPE SENTINEL DOLL", "LIGHTNING", "TANK"],
]

var _root := ""
var _rigs: Dictionary = {}
var _crops: Dictionary = {}
var _depth_count := 0
var _rig_count := 0

func _initialize() -> void:
	_root = ProjectSettings.globalize_path("res://")
	DirAccess.make_dir_recursive_absolute(_root + "art/depth")
	var db: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/character_database.json"))
	_rigs = JSON.parse_string(FileAccess.get_file_as_string("res://data/char_rigs.json"))
	_crops = JSON.parse_string(FileAccess.get_file_as_string("res://data/face_crops.json"))

	# 1. Import 21 New Heroes
	for s in HERO_SPECS:
		var folder := _root + "Karakter Euphoria Online/hero/HERO UPDATE 7 DESEMBER/" + str(s[0])
		var hid := str(s[1])
		var res := _import_character(folder, hid, "heroes", str(s[7]))
		db["heroes"][hid] = {
			"id": hid,
			"display_name": s[2],
			"title": s[3],
			"element": s[4],
			"class": s[5],
			"type": s[6],
			"theme_color": s[7],
			"portrait": res["states"]["stage1"]["base"],
			"char_states": res["states"],
			"sprites": res["sprites"],
		}
		print("HERO %-10s states=%d sprites=%d" % [hid, res["states"].size(), res["sprites"].size()])

	# 2. Import 3 New Costumes
	for s in SKIN_SPECS:
		var folder := _root + "Karakter Euphoria Online/Costume/Hero/NEW SKIN UPDATE 7 DESEMBER/" + str(s[0])
		var hid := str(s[1])
		var skey := str(s[2])
		var h: Dictionary = db["heroes"][hid]
		var col := str(h.get("theme_color", "#ffd479"))
		_import_skin(folder, hid, skey, h, col)

	# 3. Import 17 New Enemies
	for s in ENEMY_SPECS:
		var folder := _root + "Karakter Euphoria Online/enemy/" + str(s[0])
		var eid := str(s[1])
		var res := _import_character(folder, eid, "enemies", "#b072ff")
		db["enemies"][eid] = {
			"id": eid,
			"display_name": s[2],
			"title": s[3],
			"element": s[4],
			"class": s[5],
			"portrait": res["states"]["stage1"]["base"],
			"char_states": res["states"],
			"sprites": res["sprites"],
		}
		print("ENEMY %-12s states=%d sprites=%d" % [eid, res["states"].size(), res["sprites"].size()])

	_write_json("res://data/character_database.json", db, " ")
	_write_json("res://data/char_rigs.json", _rigs, "")
	_write_json("res://data/face_crops.json", _crops, "")
	print("DONE: depth_maps=%d new_rigs=%d total_heroes=%d total_enemies=%d" % [_depth_count, _rig_count, (db["heroes"] as Dictionary).size(), (db["enemies"] as Dictionary).size()])
	quit(0)

func _write_json(res_path: String, data: Variant, indent: String) -> void:
	var f := FileAccess.open(res_path, FileAccess.WRITE)
	f.store_string(JSON.stringify(data, indent, true))
	f.close()

func _list_pngs(dir_path: String) -> Array:
	var out: Array = []
	var d := DirAccess.open(dir_path)
	if d == null:
		push_error("Missing directory: " + dir_path)
		return out
	d.list_dir_begin()
	while true:
		var fn := d.get_next()
		if fn == "":
			break
		if fn.begins_with("."):
			continue
		var full := dir_path.path_join(fn)
		if d.current_is_dir():
			out.append_array(_list_pngs(full))
		elif fn.to_lower().ends_with(".png"):
			out.append(full)
	d.list_dir_end()
	return out

func _is_sprite_file(p: String) -> bool:
	var parent := p.get_base_dir().get_file().to_lower()
	var fn := p.get_file().to_lower()
	return parent == "sprite" or fn.contains("_sprite_")

func _tail(p: String) -> String:
	var b := p.get_file().get_basename().to_lower()
	var parts := b.split("_")
	return parts[parts.size() - 1]

## Parses tail like "1", "2a", "evo", "evo1", "evo2b", "9" -> [is_evo(0/1), num(int), letters(String), raw_tail]
func _parse_tail(p: String) -> Array:
	var t := _tail(p)
	var re := RegEx.new()
	re.compile("^(evo)?(\\d*)([a-z]*)$")
	var m := re.search(t)
	if m == null:
		return [0, 99, "", t]
	var evo := 1 if m.get_string(1) != "" else 0
	var num := int(m.get_string(2)) if m.get_string(2) != "" else 1
	var let := m.get_string(3)
	return [evo, num, let, t]

func _cmp_tail(a: String, b: String) -> bool:
	var ka := _parse_tail(a)
	var kb := _parse_tail(b)
	if int(ka[0]) != int(kb[0]):
		return int(ka[0]) < int(kb[0])
	if int(ka[1]) != int(kb[1]):
		return int(ka[1]) < int(kb[1])
	if str(ka[2]) != str(kb[2]):
		return str(ka[2]) < str(kb[2])
	return a < b

func _import_character(folder: String, cid: String, group: String, theme_hex: String) -> Dictionary:
	var files := _list_pngs(folder)
	var chars: Array = []
	var sprites: Array = []
	for f_var in files:
		var f := str(f_var)
		var fn := f.get_file().to_lower()
		if fn.contains("private") or _tail(f) == "banner":
			continue
		if _is_sprite_file(f):
			var kt := _parse_tail(f)
			if str(kt[2]) == "":   # skip alternate-expression sprites
				sprites.append(f)
		else:
			chars.append(f)
	chars.sort_custom(_cmp_tail)
	sprites.sort_custom(_cmp_tail)

	var base_dir := "art/characters/%s/%s" % [group, cid]
	var states := {}
	var seen := {}
	var n_stage := 0
	var n_evo := 0
	for f in chars:
		var kt := _parse_tail(f)
		var grp_key := "%d:%d" % [int(kt[0]), int(kt[1])]
		if seen.has(grp_key):
			var prev := str(seen[grp_key])
			var alt_idx: int = (states[prev]["interactions"] as Array).size() + 1
			var rel := "%s/char/%s_char_%s_alt%d.png" % [base_dir, cid, prev, alt_idx]
			var saved := _process_and_save(f, rel, 1200, true, theme_hex)
			(states[prev]["interactions"] as Array).append(saved)
			continue
		var sname := ""
		if int(kt[0]) == 1:
			n_evo += 1
			sname = "evo%d" % n_evo
		else:
			n_stage += 1
			sname = "stage%d" % n_stage
		var rel_base := "%s/char/%s_char_%s.png" % [base_dir, cid, sname]
		var saved_base := _process_and_save(f, rel_base, 1200, true, theme_hex)
		states[sname] = {"base": saved_base, "interactions": []}
		seen[grp_key] = sname

	var sp_out: Array = []
	var ns := 0
	var ne := 0
	for idx in sprites.size():
		var f: String = sprites[idx]
		var kt := _parse_tail(f)
		# Special case: Dra has 1.png..5.png in sprite/ (3 stages + 2 evos)
		var is_evo := int(kt[0]) == 1 or (cid == "dra" and int(kt[1]) >= 4)
		var rel_sp := ""
		if is_evo:
			ne += 1
			rel_sp = "%s/sprite/%s_sprite_evo%d.png" % [base_dir, cid, ne]
		else:
			ns += 1
			rel_sp = "%s/sprite/%s_sprite_stage%d.png" % [base_dir, cid, ns]
		sp_out.append(_process_and_save(f, rel_sp, 512, false, theme_hex))

	return {"states": states, "sprites": sp_out}

func _import_skin(folder: String, hid: String, skey: String, h: Dictionary, theme_hex: String) -> void:
	var files := _list_pngs(folder)
	var chars: Array = []
	var sprites: Array = []
	var base_dir := "art/characters/heroes/%s" % hid
	for f_var in files:
		var f := str(f_var)
		var fn := f.get_file().to_lower()
		if fn.contains("private"):
			var pv_rel := "%s/char/%s_char_private.png" % [base_dir, hid]
			h["private_art"] = _process_and_save(f, pv_rel, 1200, true, theme_hex)
			print("PRIVATE ART ", hid, " -> ", h["private_art"])
			continue
		if _is_sprite_file(f):
			sprites.append(f)
		else:
			chars.append(f)
	chars.sort_custom(_cmp_tail)
	sprites.sort_custom(func(a, b):
		var ea := 1 if (a.get_file().to_lower().contains("evo") or _tail(a) == "3") else 0
		var eb := 1 if (b.get_file().to_lower().contains("evo") or _tail(b) == "3") else 0
		return a < b if ea == eb else ea < eb)

	var arts: Array = []
	var forms: Array = []
	var by := {}
	for i in chars.size():
		var f: String = chars[i]
		var suffix := "" if i == 0 else "_alt%d" % i
		var rel := "%s/char/%s_char_%s%s.png" % [base_dir, hid, skey, suffix]
		var res_path := _process_and_save(f, rel, 1200, true, theme_hex)
		arts.append(res_path)
		var kt := _parse_tail(f)
		var evo := int(kt[0])
		var num := int(kt[1])
		# Angela Skin Lingerie has 9.png -> treat as evo3
		if f.get_file() == "9.png":
			evo = 1
			num = 3
		var fkey := "%d:%d" % [evo, num]
		if not by.has(fkey):
			var fm := {"base": res_path, "interactions": [], "kind": "evo" if evo == 1 else "stage", "n": num}
			by[fkey] = fm
			forms.append(fm)
		else:
			(by[fkey]["interactions"] as Array).append(res_path)

	forms.sort_custom(func(a, b):
		var ea := 1 if str(a["kind"]) == "evo" else 0
		var eb := 1 if str(b["kind"]) == "evo" else 0
		return int(a["n"]) < int(b["n"]) if ea == eb else ea < eb)

	var sp_out: Array = []
	for i in sprites.size():
		var suffix := "" if i == 0 else "_%d" % (i + 1)
		var rel_sp := "%s/sprite/%s_sprite_%s%s.png" % [base_dir, hid, skey, suffix]
		sp_out.append(_process_and_save(sprites[i], rel_sp, 512, false, theme_hex))

	h["char_states"][skey] = {"base": arts[0], "interactions": arts.slice(1)}
	var forms_key := "special_forms" if skey == "special" else (skey + "_forms")
	var sp_key := "special_sprite" if skey == "special" else (skey + "_sprite")
	var spe_key := "special_sprite_evo" if skey == "special" else (skey + "_sprite_evo")
	h[forms_key] = forms
	if not sp_out.is_empty():
		h[sp_key] = sp_out[0]
		if sp_out.size() > 1:
			h[spe_key] = sp_out[sp_out.size() - 1]
	print("SKIN %-8s (%s) arts=%d forms=%d sprites=%d" % [hid, skey, arts.size(), forms.size(), sp_out.size()])

## Loads PNG, cuts out stray opaque white background if needed, crops alpha bbox, resizes, saves PNG,
## and (for character illustrations) generates 2.5D depth map + pivot rig + face crop.
func _process_and_save(src_abs: String, rel_out: String, max_side: int, is_char_art: bool, theme_hex: String) -> String:
	var im := Image.load_from_file(src_abs)
	if im == null or im.is_empty():
		push_error("Failed to load image: " + src_abs)
		return "res://" + rel_out
	if im.get_format() != Image.FORMAT_RGBA8:
		im.convert(Image.FORMAT_RGBA8)

	# If top-left corner is opaque & bright, flood-remove solid white/light backdrop from corners
	if im.get_pixel(2, 2).a > 0.8:
		_cutout_white_bg(im)

	# Crop to non-transparent bounding box (+8px padding)
	var bbox := _alpha_bbox(im, 16)
	if bbox.size.x > 8 and bbox.size.y > 8:
		var pad := 8
		var x0 := maxi(0, bbox.position.x - pad)
		var y0 := maxi(0, bbox.position.y - pad)
		var x1 := mini(im.get_width(), bbox.position.x + bbox.size.x + pad)
		var y1 := mini(im.get_height(), bbox.position.y + bbox.size.y + pad)
		im = im.get_region(Rect2i(x0, y0, x1 - x0, y1 - y0))

	# Thumbnail resize preserving aspect ratio
	var w := im.get_width()
	var h := im.get_height()
	if w > max_side or h > max_side:
		if w >= h:
			var nh := maxi(8, int(round(float(h) * float(max_side) / float(w))))
			im.resize(max_side, nh, Image.INTERPOLATE_LANCZOS)
		else:
			var nw := maxi(8, int(round(float(w) * float(max_side) / float(h))))
			im.resize(nw, max_side, Image.INTERPOLATE_LANCZOS)

	var abs_out := _root + rel_out
	DirAccess.make_dir_recursive_absolute(abs_out.get_base_dir())
	im.save_png(abs_out)
	var res_path := "res://" + rel_out

	if is_char_art:
		_make_depth_and_rig(im, res_path, Color(theme_hex))
	return res_path

func _alpha_bbox(im: Image, thresh: int) -> Rect2i:
	var w := im.get_width()
	var h := im.get_height()
	var data := im.get_data()
	var min_x := w
	var min_y := h
	var max_x := -1
	var max_y := -1
	var idx := 3
	for y in h:
		for x in w:
			if data[idx] > thresh:
				if x < min_x: min_x = x
				if x > max_x: max_x = x
				if y < min_y: min_y = y
				if y > max_y: max_y = y
			idx += 4
	if max_x < min_x:
		return Rect2i(0, 0, w, h)
	return Rect2i(min_x, min_y, max_x - min_x + 1, max_y - min_y + 1)

func _cutout_white_bg(im: Image) -> void:
	var w := im.get_width()
	var h := im.get_height()
	var c0 := im.get_pixel(2, 2)
	if c0.r < 0.82 or c0.g < 0.82 or c0.b < 0.82:
		return
	var data := im.get_data()
	var vis := PackedByteArray()
	vis.resize(w * h)
	var q := PackedInt32Array()
	for seed_pt in [0, w - 1, (h - 1) * w, (h - 1) * w + w - 1]:
		vis[seed_pt] = 1
		q.append(seed_pt)
	var head := 0
	while head < q.size():
		var cur := q[head]
		head += 1
		var base := cur * 4
		var r := data[base]
		var g := data[base + 1]
		var b := data[base + 2]
		if r < 228 or g < 228 or b < 228:
			continue
		data[base + 3] = 0
		var cx := cur % w
		var cy := cur / w
		if cx > 0 and vis[cur - 1] == 0:
			vis[cur - 1] = 1; q.append(cur - 1)
		if cx + 1 < w and vis[cur + 1] == 0:
			vis[cur + 1] = 1; q.append(cur + 1)
		if cy > 0 and vis[cur - w] == 0:
			vis[cur - w] = 1; q.append(cur - w)
		if cy + 1 < h and vis[cur + w] == 0:
			vis[cur + w] = 1; q.append(cur + w)
	var clean := Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, data)
	im.copy_from(clean)

## Generates art/depth/<basename>_depth.png AND measures a clean 2.5D pivot rig + face crop.
func _make_depth_and_rig(im: Image, res_path: String, theme_col: Color) -> void:
	var H := 320
	var W := maxi(16, int(round(float(im.get_width()) * float(H) / float(im.get_height()))))
	var sm: Image = im.duplicate() as Image
	sm.resize(W, H, Image.INTERPOLATE_BILINEAR)
	var data: PackedByteArray = sm.get_data()
	var n := W * H

	var alpha := PackedFloat32Array()
	alpha.resize(n)
	var dist := PackedFloat32Array()
	dist.resize(n)
	var inf := 9999.0
	for i in n:
		var a := float(data[i * 4 + 3]) / 255.0
		alpha[i] = a
		dist[i] = inf if a > 0.4 else 0.0

	# 2-pass Chamfer Euclidean distance transform
	for y in H:
		var row := y * W
		for x in W:
			var i := row + x
			var d := dist[i]
			if d == 0.0:
				continue
			if x > 0:
				d = minf(d, dist[i - 1] + 1.0)
			if y > 0:
				d = minf(d, dist[i - W] + 1.0)
				if x > 0:
					d = minf(d, dist[i - W - 1] + 1.4142)
				if x + 1 < W:
					d = minf(d, dist[i - W + 1] + 1.4142)
			dist[i] = d
	var max_d := 0.001
	for y in range(H - 1, -1, -1):
		var row := y * W
		for x in range(W - 1, -1, -1):
			var i := row + x
			var d := dist[i]
			if d == 0.0:
				continue
			if x + 1 < W:
				d = minf(d, dist[i + 1] + 1.0)
			if y + 1 < H:
				d = minf(d, dist[i + W] + 1.0)
				if x + 1 < W:
					d = minf(d, dist[i + W + 1] + 1.4142)
				if x > 0:
					d = minf(d, dist[i + W - 1] + 1.4142)
			dist[i] = d
			if d > max_d:
				max_d = d

	var depth := PackedFloat32Array()
	depth.resize(n)
	for y in H:
		var grad := lerpf(0.08, -0.06, float(y) / float(maxi(1, H - 1)))
		var row := y * W
		for x in W:
			var i := row + x
			var a := alpha[i]
			var solid := 1.0 if a > 0.4 else 0.0
			var pillow := sqrt(clampf(dist[i] / max_d, 0.0, 1.0))
			depth[i] = clampf(0.18 + 0.72 * pillow + grad * solid, 0.0, 1.0) * clampf(a * 1.4, 0.0, 1.0)

	# Separable 5-tap Gaussian blur (radius ~3)
	var tmp := PackedFloat32Array()
	tmp.resize(n)
	var kw := [0.06136, 0.24477, 0.38774, 0.24477, 0.06136]
	for y in H:
		var row := y * W
		for x in W:
			var acc := 0.0
			for k in range(-2, 3):
				acc += depth[row + clampi(x + k * 2, 0, W - 1)] * kw[k + 2]
			tmp[row + x] = acc
	var out_bytes := PackedByteArray()
	out_bytes.resize(n)
	for y in H:
		for x in W:
			var acc := 0.0
			for k in range(-2, 3):
				acc += tmp[clampi(y + k * 2, 0, H - 1) * W + x] * kw[k + 2]
			out_bytes[y * W + x] = clampi(int(round(acc * 255.0)), 0, 255)

	var dim := Image.create_from_data(W, H, false, Image.FORMAT_L8, out_bytes)
	var depth_name := res_path.get_file().get_basename() + "_depth.png"
	dim.save_png(_root + "art/depth/" + depth_name)
	_depth_count += 1

	# ---- Measure silhouette anatomy for 2.5D CharRig + face_crops.json ----
	var top_y := H
	var bot_y := 0
	var row_w := PackedInt32Array()
	row_w.resize(H)
	var row_xsum := PackedFloat32Array()
	row_xsum.resize(H)
	var row_xmin := PackedInt32Array()
	row_xmin.resize(H)
	var row_xmax := PackedInt32Array()
	row_xmax.resize(H)
	for y in H:
		var cnt := 0
		var xs := 0.0
		var xmn := W
		var xmx := -1
		var row := y * W
		for x in W:
			if alpha[row + x] > 0.45:
				cnt += 1
				xs += float(x)
				if x < xmn: xmn = x
				if x > xmx: xmx = x
		row_w[y] = cnt
		row_xsum[y] = xs
		row_xmin[y] = xmn if cnt > 0 else W / 2
		row_xmax[y] = xmx if cnt > 0 else W / 2
		if cnt > 2:
			if y < top_y: top_y = y
			if y > bot_y: bot_y = y
	if bot_y <= top_y + 10:
		top_y = 0
		bot_y = H - 1
	var fh := float(bot_y - top_y)

	# Locate the head core in the upper 10%..34% of the silhouette using thickest internal distance-transform ridge
	var h_y0 := clampi(int(top_y + fh * 0.06), 0, H - 1)
	var h_y1 := clampi(int(top_y + fh * 0.34), h_y0 + 1, H)
	var best_d := -1.0
	var head_px := Vector2(W * 0.5, top_y + fh * 0.16)
	# Weight slightly toward horizontal center and upper-head height so raised weapons on the side don't steal the head
	for y in range(h_y0, h_y1):
		var wy := 1.0 - 0.35 * absf((float(y - top_y) / fh - 0.16) / 0.18)
		var row := y * W
		for x in W:
			var d := dist[row + x]
			if d > 3.0:
				var wx := 1.0 - 0.30 * absf((float(x) / float(W) - 0.5) * 2.0)
				var score := d * wy * wx
				if score > best_d:
					best_d = score
					head_px = Vector2(x, y)

	var hx := clampf(head_px.x / float(W), 0.18, 0.82)
	var hy := clampf(head_px.y / float(H), 0.08, 0.42)
	var hr := clampf(maxf(dist[int(head_px.y) * W + int(head_px.x)] * 1.35 / float(H), 0.055), 0.052, 0.095)

	var neck_y := clampf(hy + hr * 1.18, 0.14, 0.56)
	var chest_y := clampf(neck_y + hr * 1.35, 0.20, 0.66)
	var hips_y := clampf(chest_y + maxf(0.16, fh / float(H) * 0.22), 0.34, 0.84)

	var cy_idx := clampi(int(chest_y * H), 0, H - 1)
	var hy_idx := clampi(int(hips_y * H), 0, H - 1)
	var body_cx := (row_xsum[cy_idx] / float(row_w[cy_idx]) / float(W)) if row_w[cy_idx] > 4 else hx
	var hips_cx := (row_xsum[hy_idx] / float(row_w[hy_idx]) / float(W)) if row_w[hy_idx] > 4 else body_cx
	body_cx = clampf(lerpf(hx, body_cx, 0.6), 0.2, 0.8)
	hips_cx = clampf(lerpf(body_cx, hips_cx, 0.6), 0.2, 0.8)
	var chest_w := clampf(hr * 1.15, 0.06, 0.11)

	# Build 4..6 secondary sway bones (left/right hair/wings/weapons + left/right lower coat/skirt/tail)
	var bones: Array = []
	var u_mid := clampi(int(lerpf(hy * H, cy_idx, 0.65)), 0, H - 1)
	var l_mid := clampi(int(lerpf(hy_idx, bot_y, 0.55)), 0, H - 1)
	var lx_u := clampf(float(row_xmin[u_mid]) / float(W) + 0.03, 0.04, body_cx - 0.05)
	var rx_u := clampf(float(row_xmax[u_mid]) / float(W) - 0.03, body_cx + 0.05, 0.96)
	var lx_l := clampf(float(row_xmin[l_mid]) / float(W) + 0.04, 0.04, hips_cx - 0.04)
	var rx_l := clampf(float(row_xmax[l_mid]) / float(W) - 0.04, hips_cx + 0.04, 0.96)

	bones.append([_r4(hx - 0.07), _r4(hy + 0.02), _r4(lx_u), _r4(clampf(chest_y + 0.16, 0.25, 0.92)), 0.065, 0.026, 0.95, 0.0])
	bones.append([_r4(hx + 0.07), _r4(hy + 0.02), _r4(rx_u), _r4(clampf(chest_y + 0.16, 0.25, 0.92)), 0.065, 0.026, 1.05, 1.2])
	bones.append([_r4(hips_cx - 0.08), _r4(hips_y), _r4(lx_l), _r4(clampf(float(bot_y) / float(H) - 0.04, hips_y + 0.08, 0.96)), 0.08, 0.022, 0.82, 2.4])
	bones.append([_r4(hips_cx + 0.08), _r4(hips_y), _r4(rx_l), _r4(clampf(float(bot_y) / float(H) - 0.04, hips_y + 0.08, 0.96)), 0.08, 0.022, 0.86, 3.6])

	# Detect up to 2 bright saturated magic/weapon glow hotspots
	var glows: Array = []
	var best_g1 := 0.0
	var gp1 := Vector2.ZERO
	for y in range(4, H - 4, 3):
		var row := y * W
		for x in range(4, W - 4, 3):
			var i := row + x
			if alpha[i] < 0.5:
				continue
			# Skip the face area for glows
			if Vector2(float(x) / float(W), float(y) / float(H)).distance_to(Vector2(hx, hy)) < hr * 1.5:
				continue
			var r := float(data[i * 4]) / 255.0
			var g := float(data[i * 4 + 1]) / 255.0
			var b := float(data[i * 4 + 2]) / 255.0
			var mx := maxf(r, maxf(g, b))
			var mn := minf(r, minf(g, b))
			var score := mx * (mx - mn)
			if score > 0.42 and score > best_g1:
				best_g1 = score
				gp1 = Vector2(float(x) / float(W), float(y) / float(H))
	if best_g1 > 0.42:
		glows.append([_r4(gp1.x), _r4(gp1.y), 0.045])

	var rig := {
		"head": [_r4(hx), _r4(hy), _r4(hr)],
		"neck": [_r4(lerpf(hx, body_cx, 0.5)), _r4(neck_y)],
		"chest": [_r4(body_cx), _r4(chest_y)],
		"hips": [_r4(hips_cx), _r4(hips_y)],
		"chest_w": _r4(chest_w),
		"eyes": [],
		"bones": bones,
		"volume": 1.05,
	}
	if not glows.is_empty():
		rig["glows"] = glows
		rig["glow_color"] = [_r4(theme_col.r), _r4(theme_col.g), _r4(theme_col.b)]
	_rigs[res_path] = rig
	_rig_count += 1

	# Face crop centered on the measured head circle (same formula as tools/merge_dev_rigs.py)
	var aspect_hw := float(im.get_height()) / float(maxi(1, im.get_width()))
	var fw := minf(1.0, 2.5 * hr * aspect_hw)
	var fh_crop := minf(1.0, 2.5 * hr * 1.12)
	var fx := clampf(hx - fw * 0.5, 0.0, 1.0 - fw)
	var fy := clampf(hy - fh_crop * 0.5 - hr * 0.1, 0.0, 1.0 - fh_crop)
	_crops[res_path] = [_r4(fx), _r4(fy), _r4(fw), _r4(fh_crop)]

func _r4(v: float) -> float:
	return round(v * 10000.0) / 10000.0
