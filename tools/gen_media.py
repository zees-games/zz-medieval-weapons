#!/usr/bin/env python3
"""Turn the first-person frames of tools/media_shot.sh (screenshots/media/<id>/<clip>/NNNN.png) into the media of the
weapon pages (docs/media/<id>/): one GIF per action and two stills. Needs ffmpeg and ImageMagick (magick).

  tools/gen_media.py [--clips DIR] [--ids a,b]      then run tools/gen_readme.sh --text and look at every image
"""
import argparse
import glob
import os
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "docs/media")
LIMIT = 2 * 1000 * 1000
COLOURS = 128
SIZES = ((480, 15), (480, 12), (420, 12), (360, 12))  # (width, fps), tried until the GIF is under LIMIT
# page file name -> visual QA clip name (a weapon has only the clips its kind supports)
CLIPS = {"attack": "swing", "draw_loose": "draw_loose", "fire_reload": "fire_reload", "block": "block",
         "inspect": "inspect", "holster": "holster"}
# the close-up still: (clip, seconds into it) where each weapon shows best; default ("inspect", 1.0)
CLOSE_UP = {"dagger": ("block", 0.8), "double_axe": ("inspect", 0.8), "war_axe": ("inspect", 1.87)}
# stills and GIFs that do not look good enough to publish (judged on contact sheets): (weapon, page file name)
SKIP = tuple(("battle_axe", n) for n in ("attack", "block", "inspect", "holster", "idle", "close_up")) + (
    ("double_axe", "attack"), ("war_axe", "attack"), ("war_axe", "inspect"), ("longsword", "inspect"),
    ("longsword", "close_up"), ("longsword", "attack"), ("mace", "attack"), ("spear", "attack"),
    ("spear", "block"), ("spear", "holster"), ("spear", "inspect"), ("spear", "idle"),
    ("crossbow", "inspect"), ("crossbow", "close_up"))
FPS_IN = 15


def ffmpeg(*args):
    subprocess.run(["ffmpeg", "-nostdin", "-loglevel", "error", "-y", *args], check=True)


def gif(src, dst):
    for width, fps in SIZES:
        graph = ("[0:v]fps=%d,scale=%d:-2:flags=lanczos,split[a][b];"
                 "[a]palettegen=max_colors=%d:stats_mode=diff[p];"
                 "[b][p]paletteuse=dither=bayer:bayer_scale=4:diff_mode=rectangle" % (fps, width, COLOURS))
        ffmpeg("-framerate", str(FPS_IN), "-i", os.path.join(src, "%04d.png"), "-filter_complex", graph, "-loop", "0", dst)
        if os.path.getsize(dst) <= LIMIT:
            return
    sys.exit("gen_media: %s stays over %d bytes" % (dst, LIMIT))


def still(src, dst, seconds):
    png = os.path.join(src, "%04d.png" % int(seconds * FPS_IN))
    subprocess.run(["magick", png, "-strip", "-quality", "82", "-define", "webp:method=6", dst], check=True)


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n", 1)[0])
    ap.add_argument("--clips", default=os.path.join(ROOT, "screenshots/media"))
    ap.add_argument("--ids")
    args = ap.parse_args()
    ids = args.ids.split(",") if args.ids else sorted(
        os.path.basename(f)[:-5] for f in glob.glob(os.path.join(ROOT, "weapons/*.tres")))
    missing, total = [], 0
    # docs/media is for the README pages only: the Godot editor must not import it.
    os.makedirs(OUT, exist_ok=True)
    open(os.path.join(OUT, ".gdignore"), "a").close()
    for wid in ids:
        clips = os.path.join(args.clips, wid)
        idle = os.path.join(clips, "idle")
        if not os.path.exists(idle):
            missing.append(wid)
            continue
        out = os.path.join(OUT, wid)
        os.makedirs(out, exist_ok=True)
        for old in glob.glob(os.path.join(out, "*")):
            os.remove(old)
        for name, clip in CLIPS.items():
            src = os.path.join(clips, clip)
            if os.path.exists(src) and (wid, name) not in SKIP:
                gif(src, os.path.join(out, name + ".gif"))
        if (wid, "idle") not in SKIP:
            still(idle, os.path.join(out, "idle.webp"), 0.5)
        if (wid, "close_up") not in SKIP:
            clip, seconds = CLOSE_UP.get(wid, ("inspect", 1.0))
            still(os.path.join(clips, clip), os.path.join(out, "close_up.webp"), seconds)
        files = sorted(glob.glob(os.path.join(out, "*")))
        total += sum(os.path.getsize(f) for f in files)
        print("gen_media: %s: %s" % (wid, ", ".join(
            "%s %d kB" % (os.path.basename(f), os.path.getsize(f) // 1000) for f in files)))
    print("gen_media: %.1f MB written" % (total / 1e6))
    if missing:
        sys.exit("gen_media: no clips for %s" % ", ".join(missing))


if __name__ == "__main__":
    main()
