# nixtape

![The desktop: Hyprland with quickshell widgets over a wallpaper](docs/screenshots/desktop.png)

[15-second clip of the desktop](docs/screenshots/desktop.mp4), with a terminal in the repo.

NixOS config for hoststop (home server), chonktop (desktop) and larptop (laptop). Every host and theme is one
flake output, `<host>-<theme>`. NixOS builds the system and installs the programs; their config is
plain files in [dotfiles/](dotfiles), stowed into `~`, so it moves to any Linux with
`dotfiles/install.sh` ([docs/dotfiles.md](docs/dotfiles.md)).

Hyprland, quickshell and waybar on the desktop, wezterm and fish in the terminal. A base16 scheme
colours every app: Stylix for the system, `theme` for the dotfiles.

## Hosts

| Host     | Role                                |
|----------|-------------------------------------|
| hoststop | home server: k3s apps, auto-rebuild |
| chonktop | desktop                             |
| larptop  | laptop                              |

## Colour schemes

Each theme is one entry in [theme/themes.toml](theme/themes.toml). A theme sets the base16 scheme,
and optionally a primary colour that replaces blue and the accent.

| Theme                | Base16 scheme          | Primary |
|----------------------|------------------------|---------|
| catppuccin           | catppuccin-mocha       |         |
| catppuccin-blue      | catppuccin-mocha       | 89b4fa  |
| catppuccin-flamingo  | catppuccin-mocha       | f2cdcd  |
| catppuccin-green     | catppuccin-mocha       | a6e3a1  |
| catppuccin-lavender  | catppuccin-mocha       | b4befe  |
| catppuccin-maroon    | catppuccin-mocha       | eba0ac  |
| catppuccin-mauve     | catppuccin-mocha       | cba6f7  |
| catppuccin-peach     | catppuccin-mocha       | fab387  |
| catppuccin-pink      | catppuccin-mocha       | f5c2e7  |
| catppuccin-red       | catppuccin-mocha       | f38ba8  |
| catppuccin-rosewater | catppuccin-mocha       | f5e0dc  |
| catppuccin-sapphire  | catppuccin-mocha       | 74c7ec  |
| catppuccin-sky       | catppuccin-mocha       | 89dceb  |
| catppuccin-teal      | catppuccin-mocha       | 94e2d5  |
| catppuccin-yellow    | catppuccin-mocha       | f9e2af  |
| ayu-dark             | ayu-dark               |         |
| dracula              | dracula                |         |
| everforest           | everforest-dark-hard   |         |
| gruvbox              | gruvbox-dark-hard      | fe8019  |
| gruvbox-soft         | gruvbox-dark-soft      | fe8019  |
| kanagawa             | kanagawa               |         |
| material             | material               |         |
| monokai              | monokai                |         |
| nord                 | nord                   |         |
| onedark              | onedark                |         |
| oxocarbon-dark       | oxocarbon-dark         |         |
| rose-pine            | rose-pine              |         |
| rose-pine-moon       | rose-pine-moon         |         |
| tokyo-night          | tokyo-night-dark       |         |
| tomorrow-night       | tomorrow-night         |         |

## Getting started

- New machine: [docs/install.md](docs/install.md)
- Where things are: [docs/layout.md](docs/layout.md)
- All guides: [docs/README.md](docs/README.md)

## Licence

See [LICENSE](LICENSE).
