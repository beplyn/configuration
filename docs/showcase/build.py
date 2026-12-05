#!/usr/bin/env python3
# Rebuilds the showcase: palettes.js from lib/themes.nix, the screenshots and showcase.mp4.
# usage: python3 docs/showcase/build.py [palettes|stills|video|all] [--work DIR]
import argparse
import concurrent.futures as cf
import json
import pathlib
import re
import subprocess
import tempfile

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parents[1]
FPS = 30
TOTAL = 60
WORKERS = 8
STILLS = ["catppuccin", "gruvbox", "rose-pine", "nord", "tokyo-night", "everforest"]


def nix_out(attr, binary=None):
    paths = subprocess.check_output(["nix", "build", "--no-link", "--print-out-paths", attr], text=True).split()
    # some packages have several outputs (ffmpeg: bin and man); keep the one with the binary
    return next(p for p in paths if binary is None or (pathlib.Path(p) / "bin" / binary).exists())


def palettes():
    themes = json.loads(subprocess.check_output(
        ["nix", "eval", "--json", "--file", str(ROOT / "lib/themes.nix")], text=True))
    schemes = pathlib.Path(nix_out("nixpkgs#base16-schemes")) / "share/themes"
    out = {}
    for name, theme in themes.items():
        text = (schemes / f"{theme['scheme']}.yaml").read_text()
        pal = {k: "#" + v for k, v in re.findall(r'(base0[0-9A-F]):\s*"#?([0-9a-fA-F]{6})"', text)}
        assert len(pal) == 16, name
        # same rule as lib/themes.nix: primary replaces blue and the accent
        if "primary" in theme:
            pal["base0D"] = pal["base0E"] = "#" + theme["primary"]
        out[name] = pal
    data = {"order": list(themes), "themes": out}
    (HERE / "palettes.js").write_text("window.PALETTES = " + json.dumps(data, indent=1) + ";\n")
    print(f"palettes.js: {len(out)} schemes")


def shot(chromium, profile, out, query):
    url = (HERE / "showcase.html").as_uri() + "?" + query
    subprocess.run([
        chromium, "--headless", "--no-sandbox", "--disable-gpu", "--hide-scrollbars",
        "--force-device-scale-factor=1", "--window-size=1920,1080", "--virtual-time-budget=500",
        f"--user-data-dir={profile}", f"--screenshot={out}", url,
    ], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def stills(chromium, work):
    out = HERE / "screenshots"
    out.mkdir(exist_ok=True)
    profile = work / "profile-stills"
    for name in STILLS:
        shot(chromium, profile, out / f"{name}.png", f"shot={name}")
        print("screenshot", name)
    shot(chromium, profile, out / "schemes.png", "gallery=1")
    print("screenshot schemes")


def frames(chromium, work):
    d = work / "frames"
    d.mkdir(exist_ok=True)
    total = TOTAL * FPS
    jobs = list(range(total))

    def run(w):
        profile = work / f"profile-{w}"
        for i in jobs[w::WORKERS]:
            out = d / f"frame_{i:05d}.png"
            if not out.exists():
                shot(chromium, profile, out, f"t={i / FPS:.4f}")

    with cf.ThreadPoolExecutor(WORKERS) as ex:
        list(ex.map(run, range(WORKERS)))
    print(f"frames: {total} in {d}")
    return d


def video(ffmpeg, frame_dir):
    subprocess.run([
        ffmpeg, "-y", "-loglevel", "error", "-framerate", str(FPS),
        "-i", str(frame_dir / "frame_%05d.png"),
        "-c:v", "libx264", "-preset", "slow", "-crf", "20", "-pix_fmt", "yuv420p",
        "-movflags", "+faststart", str(HERE / "showcase.mp4"),
    ], check=True)
    print("showcase.mp4")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("step", nargs="?", default="all", choices=["palettes", "stills", "video", "all"])
    ap.add_argument("--work", help="scratch directory for frames and browser profiles")
    args = ap.parse_args()
    work = pathlib.Path(args.work or tempfile.mkdtemp(prefix="showcase-"))
    work.mkdir(parents=True, exist_ok=True)

    if args.step in ("palettes", "all"):
        palettes()
    if args.step in ("stills", "all", "video"):
        chromium = nix_out("nixpkgs#chromium", "chromium") + "/bin/chromium"
    if args.step in ("stills", "all"):
        stills(chromium, work)
    if args.step in ("video", "all"):
        frame_dir = frames(chromium, work)
        video(nix_out("nixpkgs#ffmpeg", "ffmpeg") + "/bin/ffmpeg", frame_dir)


if __name__ == "__main__":
    main()
