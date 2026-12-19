extends SceneTree
## Dev tool: checks the battle attack animations (data/attack_anims.json) line up with the static sprites.
## Per row: the static sprite, then 4 moments of the attack as an ally (facing right), then 2 as an enemy (flipped).
## Usage: Godot --path . -s res://tools/attack_anim_preview.gd -- <out.png> [sprite path filter] [first row]
var frame := 0
var views: Array = []
var out := ""
const TIMES := [0.0, 0.2, 0.45, 0.7, 0.9]

func _process(_d: float) -> bool:
	frame += 1
	if frame == 2:
		var g: Node = load("res://game/core/game.gd").new()
		g.name = "Game"
		root.add_child(g)
		var args := OS.get_cmdline_user_args()
		out = args[0] if args.size() > 0 else "user://attack_preview.png"
		var filt := args[1] if args.size() > 1 else ""
		var first := int(args[2]) if args.size() > 2 else 0
		var dbs = load("res://game/core/db.gd")
		var uv = load("res://game/ui/unit_view.gd")
		var m: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/attack_anims.json"))
		var keys: Array = (m as Dictionary).keys().filter(func(k): return filt == "" or str(k).contains(filt))
		keys = keys.slice(first, first + 6)
		var bg := ColorRect.new()
		bg.color = Color(0.22, 0.24, 0.3)
		bg.size = Vector2(1280, 720)
		root.add_child(bg)
		for i in keys.size():
			var sp := str(keys[i])
			var cols := [[false, -1], [false, 1], [false, 2], [false, 3], [false, 4], [true, 2], [true, 3]]
			for j in cols.size():
				var enemy: bool = cols[j][0]
				var v = uv.new("", enemy, dbs.tex(sp), Vector2(110, 110), -1, false)
				v.position = Vector2(10 + j * 180, 5 + i * 118)
				bg.add_child(v)
				v.attack_anim = dbs.attack_anim(sp)
				views.append([v, int(cols[j][1])])
			var l := Label.new()
			l.text = sp.get_file().get_basename() + ("" if not dbs.attack_anim(sp).is_empty() else "  (NO ANIM)")
			l.position = Vector2(1270 - 300, 40 + i * 118)
			l.add_theme_font_size_override("font_size", 13)
			bg.add_child(l)
	if frame == 6:
		for p in views:
			if p[1] >= 0:
				p[0].play_attack(10.0)
				if p[0]._atk_tw:
					p[0]._atk_tw.custom_step(10.0 * TIMES[p[1]])
					p[0]._atk_tw.pause()
	if frame == 12:
		RenderingServer.force_draw(false)
		root.get_viewport().get_texture().get_image().save_png(out)
		print("saved ", out)
		quit(0)
	return false
