#!/usr/bin/env python3
"""Battle attack animations from the owner's animated GIF / APNG files.

Source: 'Karakter Euphoria Online/<hero|enemy>/.../<Name>/sprite attack/*.gif|*.png' (animated).
Godot cannot play GIF/APNG, so every animation is split into frames:

  art/characters/<heroes|enemies>/<id>/attack/<sprite_basename>_atk<N>.png

<sprite_basename> is the battle sprite (from data/character_database.json) the animation belongs to,
found by comparing the animation's first frame (the idle pose) with each of the character's sprites.
Evolution / later-stage frames keep "_evo" / "_stageN" in their name, so the web build defers them with the
rest of the evolution art (tools/make_art_packs.py).

All frames of one animation share one crop (union of their opaque areas) and are scaled so the character
in frame 0 has the same height in the game as the static sprite (see DB.attack_anim / UnitView.play_attack).

Writes data/attack_anims.json:
  { "<res sprite path>": {"frames": [res paths], "ms": [frame ms], "box": [x0, y0, x1, y1]} }
  box = the character's frame-0 bounding box inside the cropped frame, 0..1; sbox = the static sprite's
  opaque box, 0..1 (the two are lined up bottom-centre so the attack starts from the idle pose).

Usage: /Users/apple/opt/anaconda3/bin/python3 tools/import_attack_sprites.py [--dry]
Re-run whenever new 'sprite attack' files are dropped in; existing entries are rebuilt.
"""
import glob, json, os, sys
import numpy as np
from PIL import Image

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
K = os.path.join(ROOT, "Karakter Euphoria Online")
DRY = "--dry" in sys.argv
MAX_SIDE = 384          # frame size cap (a battle unit is drawn ~150-300 px tall; keeps the web build small)

# source file name -> sprite basename, where the pose match is ambiguous (near-identical sprite variants)
OVERRIDES = {"glytta_sprite_evo1a.gif": "glytta_sprite_evo1_a", "glytta_sprite_evo2.gif": "glytta_sprite_evo2"}

# source folder (relative to K, without "/sprite attack") -> candidate character ids
FOLDERS = {
    "hero/Cthollia": ["cthollia"], "hero/Eropatra": ["eropatra"], "hero/Eurnipha": ["eurnipha"],
    "hero/Fidelia": ["fidelia"], "hero/Furu": ["furu"], "hero/Gemora": ["gemora"], "hero/Glytta": ["glytta"],
    "hero/Hyeonxa": ["hyeonxa"], "hero/Lucidria": ["lucidria"], "hero/Lumeira": ["lumeira"],
    "hero/Micca Pandora": ["micca"], "hero/Mora": ["mora"], "hero/Rumi": ["rumi"], "hero/Scylla": ["scylla"],
    "hero/Shina": ["shina"], "hero/Valeria": ["valeria"], "hero/Xylia": ["xylia"],
    "hero/New Hero 4 nov part 2/Luby/sprite": ["luby"],
    "enemy/Eroghost": ["eroghost"], "enemy/Evy Blood Sage": ["evy_blood_sage"], "enemy/Gumi Wolf": ["gumi_wolf"],
    "enemy/Slarkoi": ["slarkoi"], "enemy/slime/Slime Bos": ["slime", "sl_013"],
    "enemy/New Enemy 4 November/Svormentis": ["svormentis"], "enemy/New Enemy 4 November/Dark": ["hairly"],
    "enemy/New Enemy 4 November/Ymir": ["ymir"],
    "enemy/New Enemy 4 november part2 /Snake Dragon": ["serpentia", "nagini"],
    "enemy/New Enemy 4 november part2 /liza morph": ["lizamorph"],
    "enemy/New Enemy 4 november part2 /Voodo Puppet ": ["voodoo"],
    "enemy/New Enemy 4 november part2 /Gru": ["gru"],
    "enemy/New Enemy 4 november part2 /Skelinch": ["skelinch"],
    "enemy/New Enemy 4 november part2 /Scomantis": ["scomantis"],
    "enemy/New Enemuy Update 8 Nov/Octra": ["octra"],
    # 15 Nov enemies + 7 Dec enemies (attack files added 20-21 Dec 2026)
    "enemy/New Enemy Update 15 nov /Amatera": ["amatera"], "enemy/New Enemy Update 15 nov /Anthis": ["anthis"],
    "enemy/New Enemy Update 15 nov /Cleara": ["cleara"], "enemy/New Enemy Update 15 nov /Code Zero": ["code_zero"],
    "enemy/New Enemy Update 15 nov /Cow Girl": ["cow_girl"], "enemy/New Enemy Update 15 nov /Graeae": ["graeae"],
    "enemy/New Enemy Update 15 nov /Kurenai": ["kurenai"], "enemy/New Enemy Update 15 nov /Lamia": ["lamia"],
    "enemy/New Enemy Update 15 nov /Lolth": ["lolth"], "enemy/New Enemy Update 15 nov /Nagini": ["nagini"],
    "enemy/New Enemy Update 15 nov /Nox": ["nox"], "enemy/New Enemy Update 15 nov /Octavia-Vex": ["octavia"],
    "enemy/New Enemy Update 15 nov /Rin": ["rin"], "enemy/New Enemy Update 15 nov /Roza Sha": ["roza"],
    "enemy/New Enemy Update 15 nov /Selene": ["selene"], "enemy/New Enemy Update 15 nov /Veyr-Nok": ["veyr_nok"],
    "enemy/New Enemy Update 15 nov /Xa'niyus": ["xaniyus"],
    "enemy/ENEMY UPDATE 7 DESEMBER/Aeko": ["aeko"], "enemy/ENEMY UPDATE 7 DESEMBER/Bona": ["bona"],
    "enemy/ENEMY UPDATE 7 DESEMBER/Dra": ["dra"], "enemy/ENEMY UPDATE 7 DESEMBER/Gilda": ["gilda"],
    # rest of the 7 Dec set (attack files added 21 Dec 2026)
    "enemy/ENEMY UPDATE 7 DESEMBER/Liewom": ["liewom"],
    "enemy/ENEMY UPDATE 7 DESEMBER/Orbis Bunny": ["orbis_bunny"],
    "enemy/ENEMY UPDATE 7 DESEMBER/Pixie": ["pixie"],
    "enemy/ENEMY UPDATE 7 DESEMBER/SL-013": ["sl_013"],
    "enemy/ENEMY UPDATE 7 DESEMBER/Snuki": ["snuki"],
    "enemy/ENEMY UPDATE 7 DESEMBER/Sol": ["sol"],
    "enemy/ENEMY UPDATE 7 DESEMBER/Tenchu": ["tenchu"],
    "enemy/ENEMY UPDATE 7 DESEMBER/Undying": ["undying"],
    "enemy/ENEMY UPDATE 7 DESEMBER/Vaelith Nova": ["vaelith_nova"],
    "enemy/ENEMY UPDATE 7 DESEMBER/Vespera": ["vespera"],
    "enemy/ENEMY UPDATE 7 DESEMBER/Wyrm": ["wyrm"],
    "enemy/ENEMY UPDATE 7 DESEMBER/Yvar": ["yvar"],
    # heroes of the Nov / 7 Dec updates (attack files added 22 Dec 2026)
    "hero/HERO UPDATE 7 DESEMBER/Helia": ["helia"],
    "hero/HERO UPDATE 7 DESEMBER/Kazumi": ["kazumi"],
    "hero/HERO UPDATE 7 DESEMBER/Lumina Cleave": ["lumina"],
    "hero/HERO UPDATE 7 DESEMBER/Lunar": ["lunar"],
    "hero/HERO UPDATE 7 DESEMBER/Mashiro": ["mashiro"],
    "hero/NEW HERO NOVEMBER 2026/Abadonia": ["abadonia"],
    "hero/NEW HERO NOVEMBER 2026/Aqua": ["aqua"],
    "hero/NEW HERO NOVEMBER 2026/Atalanta": ["atalanta"],
    "hero/NEW HERO NOVEMBER 2026/Kali": ["kali"],
    "hero/NEW HERO NOVEMBER 2026/Rubby": ["rubby"],
    "hero/NEW HERO NOVEMBER 2026/Schylua": ["schylua"],
    "hero/NEW HERO NOVEMBER 2026/Siv ": ["siv"],
    "hero/NEW HERO NOVEMBER 2026/Vexira": ["vexira"],
    "hero/NEW HERO NOVEMBER 2026/Zennyo Ryuo": ["zennyo"],
    "hero/NEW HERO NOVEMBER 2026/sven": ["sven"],
    "hero/New Hero 19 Nov 2026/Aura": ["aura"],
    "hero/New Hero 19 Nov 2026/Fuji": ["fuji"],
    "hero/New Hero 19 Nov 2026/Kyra": ["kyra"],
    "hero/New Hero 19 Nov 2026/Sharas": ["sharas"],
    "hero/New Hero 19 Nov 2026/Toka": ["toka"],
    "hero/New Hero 19 Nov 2026/Tsundae": ["tsundae"],
    "hero/New Hero 19 Nov 2026/Vila": ["vila"],
    "hero/New Hero 19 Nov 2026/Yumi": ["yumi"],
    "hero/New Hero 4 November/Angela": ["angela"],
    "hero/New Hero 4 November/Kara": ["kara"],
    "hero/New Hero 4 November/Mei": ["mei"],
    "hero/New Hero 4 November/Ning Er": ["ninger"],
    "hero/New Hero 4 November/Spimei": ["spimei"],
    "hero/New Hero Update 8 Nov/Gala": ["gala"],
    "hero/New Hero Update 8 Nov/Morana": ["morana"],
    "hero/New Hero Update 8 Nov/Seraph": ["seraph"],
    "hero/New Hero Update 8 Nov/Tamo": ["tamo"],
    # rest of the 7 Dec heroes + Tora (attack files added 23 Dec 2026)
    "hero/HERO UPDATE 7 DESEMBER/Maxima": ["maxima"], "hero/HERO UPDATE 7 DESEMBER/Miyu": ["miyu"],
    "hero/HERO UPDATE 7 DESEMBER/Mona": ["mona"], "hero/HERO UPDATE 7 DESEMBER/Noel": ["noel"],
    "hero/HERO UPDATE 7 DESEMBER/Osuri": ["osuri"], "hero/HERO UPDATE 7 DESEMBER/Ru": ["ru"],
    "hero/HERO UPDATE 7 DESEMBER/Scarlet Imperia": ["scarlet"], "hero/HERO UPDATE 7 DESEMBER/Sirenna": ["sirenna"],
    "hero/HERO UPDATE 7 DESEMBER/Sora Nightfall": ["sora"], "hero/HERO UPDATE 7 DESEMBER/Stella Aegis": ["stella"],
    "hero/HERO UPDATE 7 DESEMBER/Yume": ["yume"], "hero/HERO UPDATE 7 DESEMBER/Zara": ["zara"],
    "hero/New Hero 19 Nov 2026/Tora": ["tora"],
    # costumes: "<id>:special" = the hero's *_sprite_special* sprites, "<id>:special2" = her second costume
    "Costume/Hero/Angela Flaminggo Skin": ["angela:special"],
    "Costume/Hero/NEW SKIN UPDATE 7 DESEMBER/Angela Skin Lingerie": ["angela:special2"],
    "Costume/Hero/Eropatra Halloween Skin": ["eropatra:special"],
    "Costume/Hero/Mei Surfing Skin": ["mei:special"],
    "Costume/Hero/NEW SKIN UPDATE 7 DESEMBER/Aqua Skin Orange": ["aqua:special"],
    "Costume/Hero/NEW SKIN UPDATE 7 DESEMBER/Tamo Skin Artist": ["tamo:special"],
    "Costume/Hero/micca pandora candy": ["micca:special"],
    "Special Event/Hyeonxa Skin Christmash": ["hyeonxa:special"],
}


def costume_sprites(cid, skin):
    """Battle sprites of a costume: <id>_sprite_special*.png ("special") or <id>_sprite_special2*.png ("special2")."""
    out = []
    for f in sorted(glob.glob(os.path.join(ROOT, f"art/characters/heroes/{cid}/sprite/{cid}_sprite_{skin}*.png"))):
        rest = os.path.basename(f)[len(f"{cid}_sprite_{skin}"):]
        if rest == ".png" or rest.startswith("_"):   # "special" must not pick up "special2"
            out.append("res://" + os.path.relpath(f, ROOT))
    return out


def res_to_fs(p):
    return os.path.join(ROOT, p[len("res://"):])


def frames_of(path):
    im = Image.open(path)
    out, ms = [], []
    for i in range(getattr(im, "n_frames", 1)):
        im.seek(i)
        out.append(im.convert("RGBA"))
        ms.append(int(round(float(im.info.get("duration", 120) or 120))))
    return out, ms


def signature(img):
    """Small alpha-weighted colour thumbnail of the opaque area, for matching poses."""
    a = np.asarray(img)[:, :, 3]
    ys, xs = np.nonzero(a > 40)
    if len(xs) == 0:
        return None
    c = img.crop((xs.min(), ys.min(), xs.max() + 1, ys.max() + 1))
    bg = Image.new("RGBA", c.size, (128, 128, 128, 255))
    bg.alpha_composite(c)
    return np.asarray(bg.convert("RGB").resize((24, 30), Image.Resampling.BILINEAR), dtype=np.float32) / 255.0


def diff(a, b):
    return float(np.mean(np.abs(a - b))) if a is not None and b is not None else 9.0


def main():
    db = json.load(open(os.path.join(ROOT, "data/character_database.json"), encoding="utf-8"))
    ents = {**db["enemies"], **db["heroes"]}
    manifest_path = os.path.join(ROOT, "data/attack_anims.json")
    manifest = {}
    if os.path.exists(manifest_path):
        manifest = json.load(open(manifest_path, encoding="utf-8"))
    report = []
    for folder, ids in FOLDERS.items():
        files = sorted(f for sub in ("sprite attack", "attack sprite") for f in glob.glob(os.path.join(K, folder, sub, "*"))
                       if f.lower().endswith((".gif", ".png", ".webp")))
        if not files:
            continue
        cands = []   # (id, res sprite path, signature)
        for cid in ids:
            cid, _, skin = cid.partition(":")
            for sp in costume_sprites(cid, skin) if skin else ents.get(cid, {}).get("sprites", []):
                fs = res_to_fs(sp)
                if os.path.exists(fs):
                    cands.append((cid, sp, signature(Image.open(fs).convert("RGBA"))))
        if not cands:
            report.append(f"!! no sprites for {folder}")
            continue
        anims = []
        for f in files:
            fr, ms = frames_of(f)
            if len(fr) < 2:
                report.append(f"!! not animated, skipped: {f}")
                continue
            s0 = signature(fr[0])
            sm = signature(fr[0].transpose(Image.Transpose.FLIP_LEFT_RIGHT))
            scored = sorted((min(diff(s0, c[2]), diff(sm, c[2])), c[0], c[1], diff(sm, c[2]) < diff(s0, c[2]) - 0.02) for c in cands)
            ov = OVERRIDES.get(os.path.basename(f))
            if ov:
                scored = [s for s in scored if os.path.basename(s[2]).startswith(ov + ".")] + scored
            anims.append({"src": f, "frames": fr, "ms": ms, "scored": scored})
        # one animation per sprite: assign best matches first
        used = set()
        for a in sorted(anims, key=lambda a: a["scored"][0][0]):
            pick = next((s for s in a["scored"] if s[2] not in used), None)
            if pick is None:
                report.append(f"!! no free sprite for {a['src']}")
                continue
            used.add(pick[2])
            a["sprite"], a["id"], a["score"], a["mirror"] = pick[2], pick[1], pick[0], pick[3]
        for a in anims:
            if "sprite" not in a:
                continue
            sp = a["sprite"]
            base = os.path.splitext(os.path.basename(sp))[0]
            kind = "heroes" if a["id"] in db["heroes"] else "enemies"
            out_dir = f"art/characters/{kind}/{a['id']}/attack"
            fr = a["frames"]
            if a["mirror"]:   # drawn facing the other way than the static sprite
                fr = [f.transpose(Image.Transpose.FLIP_LEFT_RIGHT) for f in fr]
            st = Image.open(res_to_fs(sp)).convert("RGBA")
            sb = st.getchannel("A").point(lambda v: 255 if v > 40 else 0).getbbox()
            sbox = [round(sb[0] / st.width, 4), round(sb[1] / st.height, 4), round(sb[2] / st.width, 4), round(sb[3] / st.height, 4)]
            # shared crop over all frames
            boxes = [f.getchannel("A").point(lambda v: 255 if v > 8 else 0).getbbox() for f in fr]
            boxes = [b for b in boxes if b]
            ux0, uy0 = min(b[0] for b in boxes), min(b[1] for b in boxes)
            ux1, uy1 = max(b[2] for b in boxes), max(b[3] for b in boxes)
            pad = 2
            ux0, uy0 = max(0, ux0 - pad), max(0, uy0 - pad)
            ux1, uy1 = min(fr[0].width, ux1 + pad), min(fr[0].height, uy1 + pad)
            cw, ch = ux1 - ux0, uy1 - uy0
            b0 = fr[0].getchannel("A").point(lambda v: 255 if v > 40 else 0).getbbox()
            box = [round((b0[0] - ux0) / cw, 4), round((b0[1] - uy0) / ch, 4),
                   round((b0[2] - ux0) / cw, 4), round((b0[3] - uy0) / ch, 4)]
            k = min(1.0, MAX_SIDE / max(cw, ch))
            size = (max(1, round(cw * k)), max(1, round(ch * k)))
            paths = []
            for i, f in enumerate(fr):
                rel = f"{out_dir}/{base}_atk{i}.png"
                paths.append("res://" + rel)
                if not DRY:
                    os.makedirs(os.path.join(ROOT, out_dir), exist_ok=True)
                    f.crop((ux0, uy0, ux1, uy1)).resize(size, Image.Resampling.LANCZOS).save(os.path.join(ROOT, rel), optimize=True)
            if not DRY:
                for old in glob.glob(os.path.join(ROOT, out_dir, f"{base}_atk*.png")):
                    if "res://" + os.path.relpath(old, ROOT) not in paths:
                        os.remove(old)
            manifest[sp] = {"frames": paths, "ms": a["ms"], "box": box, "sbox": sbox}
            report.append(f"{a['score']:.3f}{' M' if a['mirror'] else '  '} {os.path.relpath(a['src'], K)}  ->  {sp}  ({len(fr)}f {size[0]}x{size[1]})")
    for line in report:
        print(line)
    if not DRY:
        with open(manifest_path, "w", encoding="utf-8") as fh:
            json.dump(dict(sorted(manifest.items())), fh, indent=1)
        print(f"wrote {manifest_path}: {len(manifest)} animations")


if __name__ == "__main__":
    main()
