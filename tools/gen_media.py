#!/usr/bin/env python3
"""Turn the visual QA clips (screenshots/visual_qa/<id>/*.mp4) into the media of the weapon pages (docs/media/<id>/).

Each clip is three equal panels side by side: first person, behind-right and opponent. The GIFs are the first-person
panel; the stills are two first-person frames (idle, and the best moment of the inspect). The other two panels are not
used: their body is a placeholder. Needs ffmpeg and ImageMagick (magick).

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
SIZES = ((480, 12), (420, 12), (360, 12), (320, 10))  # (width, fps), tried until the GIF is under LIMIT
# page file name -> visual QA clip name (a weapon has only the clips its kind supports)
CLIPS = {"attack": "swing", "draw_loose": "draw_loose", "fire_reload": "fire_reload", "block": "block",
         "inspect": "inspect", "holster": "holster"}
# seconds into the inspect clip where each weapon fills the frame best
CLOSE_UP = {"battle_axe": 1.0, "bow": 0.6, "crossbow": 1.38, "dagger": 1.0, "longsword": 1.38,
            "mace": 1.0, "round_shield": 1.8, "spear": 2.18}
# the weapon is off screen while idle in these, so an idle still would show nothing
NO_IDLE = ("dagger", "mace")
# inspecting shows only the shaft of these, so their idle still is the one that shows the head
NO_CLOSE_UP = ("double_axe", "war_axe")
# the clips have the frame number burned into the bottom-left corner: cut that strip off
# GIFs that would show an almost empty screen (the weapon stays off screen for the whole clip)
SKIP = (("dagger", "attack"), ("dagger", "holster"), ("mace", "holster"))
PANEL_CROP = "crop=iw/3:ih-28:0:0"


def ffmpeg(*args):
    subprocess.run(["ffmpeg", "-nostdin", "-loglevel", "error", "-y", *args], check=True)


def gif(src, dst):
    for width, fps in SIZES:
        graph = ("[0:v]%s,fps=%d,scale=%d:-2:flags=lanczos,split[a][b];"
                 "[a]palettegen=max_colors=%d:stats_mode=diff[p];"
                 "[b][p]paletteuse=dither=bayer:bayer_scale=4:diff_mode=rectangle" % (PANEL_CROP, fps, width, COLOURS))
        ffmpeg("-i", src, "-filter_complex", graph, "-loop", "0", dst)
        if os.path.getsize(dst) <= LIMIT:
            return
    sys.exit("gen_media: %s stays over %d bytes" % (dst, LIMIT))


def still(src, dst, seconds):
    png = dst + ".png"
    ffmpeg("-ss", "%.2f" % seconds, "-i", src, "-vf", PANEL_CROP, "-frames:v", "1", png)
    subprocess.run(["magick", png, "-strip", "-quality", "82", "-define", "webp:method=6", dst], check=True)
    os.remove(png)


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n", 1)[0])
    ap.add_argument("--clips", default=os.path.join(ROOT, "screenshots/visual_qa"))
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
        idle = os.path.join(clips, "idle.mp4")
        if not os.path.exists(idle):
            missing.append(wid)
            continue
        out = os.path.join(OUT, wid)
        os.makedirs(out, exist_ok=True)
        for old in glob.glob(os.path.join(out, "*")):
            os.remove(old)
        for name, clip in CLIPS.items():
            src = os.path.join(clips, clip + ".mp4")
            if os.path.exists(src) and (wid, name) not in SKIP:
                gif(src, os.path.join(out, name + ".gif"))
        if wid not in NO_IDLE:
            still(idle, os.path.join(out, "idle.webp"), 0.5)
        if wid not in NO_CLOSE_UP:
            still(os.path.join(clips, "inspect.mp4"), os.path.join(out, "close_up.webp"), CLOSE_UP.get(wid, 1.0))
        files = sorted(glob.glob(os.path.join(out, "*")))
        total += sum(os.path.getsize(f) for f in files)
        print("gen_media: %s: %s" % (wid, ", ".join(
            "%s %d kB" % (os.path.basename(f), os.path.getsize(f) // 1000) for f in files)))
    print("gen_media: %.1f MB written" % (total / 1e6))
    if missing:
        sys.exit("gen_media: no clips for %s" % ", ".join(missing))


if __name__ == "__main__":
    main()
