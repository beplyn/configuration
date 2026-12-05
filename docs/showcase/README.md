# Showcase

A one-minute video of the setup and the same desktop in six colour schemes, plus a gallery of all of
them.

| File                       | About                                                    |
|----------------------------|----------------------------------------------------------|
| [showcase.mp4](showcase.mp4) | 1920×1080, 30 fps, 60 s, no audio                      |
| [screenshots/](screenshots)  | One desktop per scheme, and `schemes.png` for all 30   |

The desktop is drawn from the real palettes: `build.py` reads the scheme names and primary colours
from `lib/themes.nix` and the colours from the base16 scheme files in nixpkgs. The window, bar and
text are a mock-up, not a capture: the scheme is a NixOS build-time setting, so a live desktop can
only show one scheme at a time.

## Rebuild

```sh
python3 docs/showcase/build.py            # everything
python3 docs/showcase/build.py palettes   # only palettes.js, after a theme change
```

It uses `nix build` for chromium, ffmpeg and the base16 schemes, so nothing needs installing. Frames
go to a scratch directory (`--work DIR` to choose it), about 1800 of them, and take a few minutes.
