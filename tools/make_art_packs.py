#!/usr/bin/env python3
"""Deferred packs for the web build: a small first download, everything else streamed in after boot.

Left out of the main .pck and shipped as small extra packs that the game downloads in the background once it
is running (game/core/art_pack.gd), heroes the player owns first:
  art     evolution / later-stage art (*_evo* / *_stage2..9*, with their 2.5D depth maps and painted lids),
          the full-size art of every hero / enemy outside BOOT (the starter team), hero backdrops outside BOOT
  attack  animated attack frames (art/characters/*/*/attack/)
  voice   every voice clip (audio/voice/)
Nothing is downgraded: each file is the same imported file the desktop build uses. While one is still on its
way the game shows a stand-in (DB.tex / DB.stand_in): evolutions show the Lv1 form, base art shows a small
preview from art/_lo/ (written here, compiled into the main pck); a missing voice line or attack animation is
simply skipped and a backdrop falls back to the element map.

Writes:
  data/deferred_art.json      manifest compiled into the main pck (which files are deferred, which pack has them)
  builds/art_packs_plan.json  input for tools/make_art_packs.gd (target path -> source file pairs)
  builds/art_remap/...        exported-style .import remap files (only the [remap] section)
  art/_lo/...                 previews of deferred base art (imported by Godot here when new)
  export_presets.cfg          the Web preset's exclude_filter (auto part between the two sentinels)

Desktop / native builds use other presets and keep everything in their own pck.
Run by tools/publish_web.sh before the export.  Usage: python3 tools/make_art_packs.py
"""
import glob, hashlib, json, os, re, subprocess

CHUNK = 6_000_000          # bytes per pack (small packs = low peak memory on phones, progress survives reloads)
EVO = re.compile(r"_evo|_stage[2-9]")     # deferred forms: evolutions + stage 2..9 (matches *_evo* in export_presets.cfg)
ALT = re.compile(r"_[abc]\.png$")          # alternate expressions: not in the web build at all (export_presets.cfg)
LO_DIR = "art/_lo"
LO_SIDE = 400              # preview size (longest side, px); only shown for the seconds the full art takes to arrive
LO_QUALITY = "0.8"
HERO_BG_DIR = "backround image/new backround hero/hero_backgrounds"
GODOT = os.environ.get("GODOT", "/Users/apple/Downloads/Godot.app/Contents/MacOS/Godot")
SENT_A, SENT_B = "__deferred_auto_start__", "__deferred_auto_end__"
KINDS = ("art", "attack", "voice")


def boot_ids():
    """Characters whose art stays in the main pck: the new-save team, the lobby default, the banner fallback."""
    src = open("game/core/game.gd", encoding="utf-8").read()
    m = re.search(r'for id in \[([^\]]+)\]:\s*\n\s*st\["heroes"\]', src)
    ids = set(re.findall(r'"(\w+)"', m.group(1))) if m else set()
    m = re.search(r'"lobby_hero":\s*"(\w+)"', src)
    if m:
        ids.add(m.group(1))
    ids.add("cthollia")    # gacha.gd fallback banner art
    assert ids, "make_art_packs: starter team not found in game/core/game.gd"
    return ids


def remap_of(import_text):
    out = []
    for line in import_text.splitlines():
        if line.startswith("[") and line.strip() != "[remap]" and out:
            break
        out.append(line)
    return "\n".join(out).strip() + "\n"


def char_dirs():
    out = {}
    for d in glob.glob("art/characters/*/*/"):
        parts = d.rstrip("/").split("/")
        out[parts[3]] = parts[2] + "/" + parts[3]
    return out


def collect(boot):
    """[(char key, kind, res path, needs preview)]"""
    chars = char_dirs()
    entries, evo_char = [], {}
    for imp in sorted(glob.glob("art/characters/**/*.import", recursive=True)):
        src = imp[: -len(".import")]
        parts = src.split("/")
        if len(parts) < 6 or ALT.search(src):
            continue
        key, cid, folder, base = parts[2] + "/" + parts[3], parts[3], parts[4], os.path.basename(src)
        if folder == "attack":
            entries.append((key, "attack", src, False))
        elif EVO.search(base):
            evo_char[base.rsplit(".", 1)[0]] = key
            entries.append((key, "art", src, False))
        elif folder == "char" and cid not in boot and src.endswith(".png"):
            entries.append((key, "art", src, True))
    for folder, suffix in (("art/depth", "_depth"), ("art/lids", "_lid")):
        for imp in sorted(glob.glob(f"{folder}/*.png.import")):
            src = imp[: -len(".import")]
            base = os.path.basename(src)[:-4]
            if base.endswith(suffix):
                art = base[: -len(suffix)]
                if EVO.search(art) and art in evo_char:
                    entries.append((evo_char[art], "art", src, False))
    for imp in sorted(glob.glob(f"{HERO_BG_DIR}/bg_*.import")):
        src = imp[: -len(".import")]
        hid = re.sub(r"_special_skin$", "", os.path.basename(src).rsplit(".", 1)[0][3:])
        if hid not in boot:
            entries.append((chars.get(hid, "heroes/" + hid), "art", src, False))
    ids = sorted(chars, key=len, reverse=True)
    for imp in sorted(glob.glob("audio/voice/*.import")):
        src = imp[: -len(".import")]
        name = os.path.basename(src)
        cid = next((i for i in ids if name.startswith(i + "_")), name.rsplit("_", 1)[0])
        entries.append((chars.get(cid, "voice/" + cid), "voice", src, False))
    return entries


def make_previews(entries):
    """Small previews of deferred base art in art/_lo/<path>; Godot imports new ones as lossy WebP."""
    from PIL import Image
    made, want = [], set()
    for _key, _kind, src, lo in entries:
        if not lo:
            continue
        dst = os.path.join(LO_DIR, src)
        want.add(dst)
        if os.path.exists(dst) and os.path.getmtime(dst) >= os.path.getmtime(src):
            continue
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        im = Image.open(src)
        im = im.convert("RGBA") if im.mode not in ("RGB", "RGBA") else im
        im.thumbnail((LO_SIDE, LO_SIDE), Image.LANCZOS)
        im.save(dst, optimize=True)
        made.append(dst)
    stale = [p for p in glob.glob(f"{LO_DIR}/**/*.png", recursive=True) if p not in want]
    for p in stale:   # art that is no longer deferred (now a starter, renamed, removed)
        os.remove(p)
        if os.path.exists(p + ".import"):
            os.remove(p + ".import")
    if made or any(not os.path.exists(p + ".import") for p in want):
        godot_import()
        changed = False
        for p in want:
            imp = p + ".import"
            if not os.path.exists(imp):
                raise SystemExit(f"make_art_packs: Godot did not import {p}")
            t = open(imp, encoding="utf-8").read()
            t2 = re.sub(r"compress/mode=\d", "compress/mode=1", t)
            t2 = re.sub(r"compress/lossy_quality=[\d.]+", "compress/lossy_quality=" + LO_QUALITY, t2)
            if t2 != t:
                open(imp, "w", encoding="utf-8").write(t2)
                changed = True
        if changed:
            godot_import()
    print(f"previews: {len(want)} ({len(made)} new, {len(stale)} removed)")


def godot_import():
    subprocess.run([GODOT, "--headless", "--path", ".", "--import"], check=True,
                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def patch_export_filter(files):
    """Web preset: exclude every deferred file (patterns for whole folders, paths for the rest)."""
    pats = ["audio/voice/*", "art/characters/*/attack/*"]
    rest = sorted(f for f in files if not f.startswith("audio/voice/") and "/attack/" not in f
                  and not (f.startswith(("art/characters/", "art/depth/", "art/lids/")) and EVO.search(os.path.basename(f))))
    auto = ", ".join([SENT_A] + pats + rest + [SENT_B])
    cfg = open("export_presets.cfg", encoding="utf-8").read()
    sec = re.search(r'\[preset\.\d+\]\n\nname="Web"\n.*?(?=\n\[preset\.\d+\]\n|\Z)', cfg, re.S)
    assert sec, "make_art_packs: Web preset not found in export_presets.cfg"
    m = re.search(r'^exclude_filter="(.*)"$', sec.group(0), re.M)
    cur = re.sub(r",?\s*" + SENT_A + r".*?" + SENT_B, "", m.group(1))
    new_sec = sec.group(0).replace(m.group(0), f'exclude_filter="{cur}, {auto}"', 1)
    open("export_presets.cfg", "w", encoding="utf-8").write(cfg.replace(sec.group(0), new_sec, 1))


def main():
    root = os.getcwd()
    boot = boot_ids()
    entries = collect(boot)
    make_previews(entries)
    files = []
    for key, kind, src, _lo in entries:
        text = open(src + ".import", encoding="utf-8").read()
        m = re.search(r'path="res://(\.godot/imported/[^"]+)"', text)
        if not m or not os.path.exists(m.group(1)):
            print(f"skip (not imported yet): {src}")
            continue
        files.append({"key": key, "kind": kind, "src": src, "remap": remap_of(text),
                      "imported": m.group(1), "size": os.path.getsize(m.group(1))})
    # one pack holds one kind; inside a kind, group by character (heroes first) into ~CHUNK sized packs
    chunks = []   # (kind, [char keys], [files])
    for kind in KINDS:
        by_key = {}
        for f in sorted((f for f in files if f["kind"] == kind), key=lambda f: f["src"]):
            by_key.setdefault(f["key"], []).append(f)
        cur_k, cur_f = [], []
        for k in sorted(by_key, key=lambda k: (not k.startswith("heroes/"), k)):
            if cur_f and sum(f["size"] for f in cur_f) + sum(f["size"] for f in by_key[k]) > CHUNK:
                chunks.append((kind, cur_k, cur_f)); cur_k, cur_f = [], []
            cur_k.append(k); cur_f += by_key[k]
        if cur_f:
            chunks.append((kind, cur_k, cur_f))
    digest = hashlib.md5("".join(sorted(f["imported"] for f in files)).encode()).hexdigest()[:8]
    manifest = {"v": digest, "packs": []}
    plan = {"out_dir": "builds/art_packs", "packs": []}
    os.makedirs("builds/art_remap", exist_ok=True)
    for i, (kind, ks, pf) in enumerate(chunks):
        name = f"art_{digest}_{i:02d}.pck"
        pairs = []
        for f in pf:
            rp = os.path.join("builds/art_remap", f["src"] + ".import")
            os.makedirs(os.path.dirname(rp), exist_ok=True)
            open(rp, "w", encoding="utf-8").write(f["remap"])
            pairs.append(["res://" + f["src"] + ".import", os.path.join(root, rp)])
            pairs.append(["res://" + f["imported"], os.path.join(root, f["imported"])])
        manifest["packs"].append({"file": name, "kind": kind, "bytes": sum(f["size"] for f in pf),
                                  "ids": [k.split("/")[1] for k in ks], "files": ["res://" + f["src"] for f in pf]})
        plan["packs"].append({"file": name, "pairs": pairs})
    json.dump(manifest, open("data/deferred_art.json", "w"), indent=1)
    json.dump(plan, open("builds/art_packs_plan.json", "w"))
    patch_export_filter([f["src"] for f in files])
    for kind in KINDS:
        ps = [p for p in manifest["packs"] if p["kind"] == kind]
        print(f"deferred {kind}: {sum(len(p['files']) for p in ps)} files, {sum(p['bytes'] for p in ps) / 1e6:.1f} MB in {len(ps)} packs")
    print(f"deferred total: {len(manifest['packs'])} packs (v {digest}); starters kept in the main pck: {', '.join(sorted(boot))}")


if __name__ == "__main__":
    main()
