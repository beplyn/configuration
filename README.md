# dotfiles

NixOS config for beacon (home server), anvil and shulker (desktops). Every host and theme is one
flake output, `<host>-<theme>`.

![The desktop in the catppuccin scheme](docs/showcase/screenshots/catppuccin.png)

## Showcase

**[Watch the one-minute video](docs/showcase/showcase.mp4)** of the setup, or compare the same
desktop in six colour schemes:

| catppuccin | gruvbox |
|------------|---------|
| ![catppuccin](docs/showcase/screenshots/catppuccin.png) | ![gruvbox](docs/showcase/screenshots/gruvbox.png) |
| **nord** | **rose-pine** |
| ![nord](docs/showcase/screenshots/nord.png) | ![rose-pine](docs/showcase/screenshots/rose-pine.png) |
| **tokyo-night** | **everforest** |
| ![tokyo-night](docs/showcase/screenshots/tokyo-night.png) | ![everforest](docs/showcase/screenshots/everforest.png) |

All thirty schemes are in [schemes.png](docs/showcase/screenshots/schemes.png). The
[showcase page](docs/showcase/README.md) says how the images are made.

## Hosts

| Host    | Role                                  |
|---------|---------------------------------------|
| beacon  | home server: k3s apps, auto-rebuild   |
| anvil   | desktop                               |
| shulker | desktop                               |

## Getting started

- New machine: [docs/install.md](docs/install.md)
- Where things are: [docs/layout.md](docs/layout.md)
- All guides: [docs/README.md](docs/README.md)

## Licence

See [LICENSE](LICENSE).
