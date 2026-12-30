<div align="center">

<img src="assets/desktop.png" alt="niri desktop with the noctalia bar and fastfetch in ghostty" width="100%" />

# nixdots

**A flake-based NixOS + Home Manager setup for one laptop, built around mango and Gruvbox.**

<br />

[![NixOS](https://img.shields.io/badge/NixOS-unstable-458588?style=for-the-badge&logo=nixos&logoColor=ebdbb2&labelColor=282828)](https://nixos.org)
[![mango](https://img.shields.io/badge/WM-mango-b16286?style=for-the-badge&labelColor=282828)](https://github.com/mangowm/mango)
[![Home Manager](https://img.shields.io/badge/Home_Manager-flake-689d6a?style=for-the-badge&labelColor=282828)](https://github.com/nix-community/home-manager)
[![Theme](https://img.shields.io/badge/theme-gruvbox_dark-d79921?style=for-the-badge&labelColor=282828)](https://github.com/morhetz/gruvbox)
<br />
[![lint](https://img.shields.io/github/actions/workflow/status/Yasir-Zafar/nixdots/lint.yml?branch=main&style=for-the-badge&label=lint&labelColor=282828&color=98971a)](.github/workflows/lint.yml)
[![last commit](https://img.shields.io/github/last-commit/Yasir-Zafar/nixdots?style=for-the-badge&labelColor=282828&color=d65d0e)](https://github.com/Yasir-Zafar/nixdots/commits/main)
[![repo size](https://img.shields.io/github/repo-size/Yasir-Zafar/nixdots?style=for-the-badge&labelColor=282828&color=cc241d)](https://github.com/Yasir-Zafar/nixdots)

[Overview](#overview) · [Layout](#layout) · [Install](#install) · [nx](#nx) · [Greeters](#greeters) · [Credits](#credits) · [License](#license)

</div>

---

## Overview

| | |
| --- | --- |
| **OS** | NixOS `nixos-unstable`, latest kernel, systemd-boot |
| **Compositor** | [mango](https://github.com/mangowm/mango) (dwm-style tags and tiling, Wayland); [niri](https://github.com/YaLTeR/niri) as the second session, bspwm for X11-only apps |
| **Shell / bar** | [Noctalia](https://github.com/noctalia-dev/noctalia) |
| **Greeter** | [sysc-greet](https://github.com/Nomadcxx/sysc-greet) on greetd, Gruvbox + ASCII rain |
| **Terminal** | Ghostty, starship prompt, zellij, atuin, lazygit, yazi, fastfetch |
| **Shells** | fish (interactive, in Ghostty), zsh (login), bash |
| **Editor** | Neovim via [nixvim](https://github.com/nix-community/nixvim) (kickstart-style, nightly), Emacs 31 (fully declared, daemon), plus VS Code, Antigravity and JetBrains (PyCharm, CLion) |
| **Theming** | [Stylix](https://github.com/nix-community/stylix) with `gruvbox-dark-medium`, opt-in per target |
| **Fonts** | JetBrainsMono Nerd Font, Inter, Source Serif Pro |
| **GTK / icons / cursor** | Gruvbox-Green-Dark, Gruvbox-Plus-Dark, Bibata Modern Classic |
| **Browser** | [Zen](https://github.com/0xc000022070/zen-browser-flake), through its home-manager module (policies + extensions declared); [Helium](https://helium.computer) as the Chromium one, same extensions via Chromium policies |
| **Gaming** | Steam + Proton-GE + [Millennium](https://github.com/SteamClientHomebrew/Millennium), Lutris (all launchers in one library), Heroic, Prism Launcher, Dolphin, Sober (flatpak via [nix-flatpak](https://github.com/gmodena/nix-flatpak)), gamemode, MangoHud, ntsync |
| **Discord** | Vencord via [nixcord](https://github.com/FlameFlag/nixcord) |
| **Hardware** | HP OmniBook 5 16", Intel Core Ultra 7 255U, Intel graphics |

## Layout

The system and the user environment are **two independent flakes** with their own lock files, so a broken home config never blocks a system rebuild and the other way round. The flakes themselves are tiny; the modules they load live in the shared tree next to them.

```text
dots/
├── nix/                  NixOS flake         ->  nixosConfigurations.mntbnd (+ devshell templates)
│   └── flake.nix, flake.lock
├── hm/                   Home Manager flake  ->  homeConfigurations.boi
│   └── flake.nix, flake.lock
├── hosts/mntbnd/         the machine: hardware-configuration.nix, stateVersion
├── home/boi.nix          the user: username, home dir, stateVersion
├── modules/
│   ├── nixos/            system modules
│   │   ├── nix.nix        nix settings, gc, store optimise
│   │   ├── boot/          systemd-boot, kernel params (documented, test-first)
│   │   ├── hardware/      Intel graphics, swap, firmware, Mountain keyboard (BaseCamp)
│   │   ├── desktop/       mango, niri, bspwm (X11 session), fonts, flatpak, greeters/ (sysc-greet active + alternates), gnome
│   │   ├── services/      audio, bluetooth, networking, power, syncthing, backups, valent, waydroid
│   │   ├── gaming/        steam, gamemode, launchers, emulators
│   │   ├── development/   system-level toolchains, docker
│   │   ├── security/
│   │   └── users/
│   └── home/             home-manager modules
│       ├── desktop/       mango and niri config, bspwm session, noctalia, stylix, gtk/qt, gnome settings
│       ├── terminal/      ghostty, shells + aliases, prompt, tools
│       ├── development/   editors (nixvim: Neovim written in Nix, VS Code, JetBrains), languages, git
│       └── applications/  media, documents, network, utilities, games, zen, nixcord, easyeffects, default apps
├── pkgs/                 own packages, an overlay both flakes apply (pkgs.<name>)
│   ├── nx/                the nx CLI + TUI (Rust)
│   ├── nx-sh/             the old bash nx (fallback, one file per command)
│   └── …                  way-clicker, basecamp-linux, charge-grinder
├── lib/default.nix       values both flakes share (user, host, git, colors, assets)
├── secrets/              encrypted personal values (sops-nix); the key is not in the repo
├── templates/            per-project dev shells (rust, python, notebook, node, c)
├── assets/               wallpaper, avatar, GTK and icon themes
└── statix.toml           lint ignores
```

Every directory has a `default.nix` that only imports its siblings. To turn something off, comment out one import line.

## Install

> [!WARNING]
> This is a personal config. The user `boi` and the host `mntbnd` are set once in [`lib/default.nix`](lib/default.nix), personal values are encrypted in `secrets/` (sops-nix, with a key that isn't in the repo), and `hosts/mntbnd/` holds this laptop's `hardware-configuration.nix`. Read it and borrow pieces rather than applying it blind.

```sh
# 1. clone to ~/dots (nx expects that path; override with NX_DOTS)
git clone https://github.com/Yasir-Zafar/nixdots ~/dots
cd ~/dots

# 2. swap in your own hardware config
nixos-generate-config --show-hardware-config > hosts/mntbnd/hardware-configuration.nix

# 2b. restore the sops age key to ~/.config/sops/age/keys.txt (secrets/ needs it;
#     someone else's fork: replace secrets/ and .sops.yaml with your own)

# 3. build the system, then the home
sudo nixos-rebuild switch --flake ./nix#mntbnd
nix run home-manager -- switch --flake ./hm#boi
```

After the first switch, everything goes through `nx`. `Mod+Shift+/` lists the key binds.

## nx

`nx` is one command for the whole update lifecycle. It lives in [`pkgs/nx/`](pkgs/nx/) (Rust, with a TUI: `nx tui` or Mod+Shift+U; the old bash version is in `pkgs/nx-sh/`), wraps [`nh`](https://github.com/nix-community/nh), and ships zsh and fish completions.

| Command | What it does |
| --- | --- |
| `nx update [input…]` | update both `flake.lock`s, all inputs or only the ones named |
| `nx os [switch\|boot\|test\|build]` | rebuild the system |
| `nx home [switch\|build] [-b]` | rebuild the home, `-b` backs up conflicting files |
| `nx all` | update, then switch system, then switch home |
| `nx build` | build both without activating anything |
| `nx diff` | package changes since boot (`nvd`) |
| `nx status` | lock ages, nixpkgs revisions, git state, disk |
| `nx doctor` | checks env vars, stray flakes, failed units, core dumps, `.bak` files, pending reboot, nixpkgs drift between the two flakes |
| `nx rollback [os\|home] [N]` | list generations or go back |
| `nx clean` / `nx optimise` | garbage-collect (keep 7 days / 5 gens) and dedupe the store |
| `nx storage [report\|clean] [--hard]` | show what's eating disk and clear only caches that rebuild themselves; `--hard` also drops the nix fetch cache, unused docker images and every old generation |
| `nx firmware [check\|update\|…]` | firmware updates through fwupd / LVFS |
| `nx try <greeter>` | boot-test another greeter (see below) |
| `nx apps [--all]` | installed apps by the disk space only they use |
| `nx pkgs [list\|bump\|new]` | my own packages in `pkgs/`: versions, bump one to its newest release, start a new one |
| `nx loc` | lines of code in the repo, by category |
| `nx tui` | all of the above in one interactive view (Mod+Shift+U) |
| `nx lint` / `nx fmt` | statix + deadnix, and alejandra |

## Greeters

Every greeter has its own problems, so the alternatives stay in the repo next to the active one:

| Variant | File |
| --- | --- |
| **sysc-greet** (active) | [`greeters/sysc-greet.nix`](modules/nixos/desktop/greeters/sysc-greet.nix) |
| tuigreet | [`greeters/tuigreet.nix`](modules/nixos/desktop/greeters/tuigreet.nix) |
| LightDM | [`greeters/lightdm.nix`](modules/nixos/desktop/greeters/lightdm.nix) |
| GDM | [`greeters/gdm.nix`](modules/nixos/desktop/greeters/gdm.nix) |
| ly | [`greeters/ly.nix`](modules/nixos/desktop/greeters/ly.nix) |

What every greeter shares (desktop services, avatar, gnome utility apps, xdg dirs) is in [`greeters/common.nix`](modules/nixos/desktop/greeters/common.nix). The active one is picked by a single import line in [`modules/nixos/desktop/default.nix`](modules/nixos/desktop/default.nix).

`nx try lightdm` swaps that line, builds, and with your OK makes that variant the default boot entry. It restores `desktop/default.nix` afterwards and never touches the running session. Go back with `nx os boot`.

## Development

```sh
nix develop ./nix   # alejandra, statix, deadnix, nh
nx fmt && nx lint
```

New projects get their toolchain from a template instead of the global profile:

```sh
nix flake init -t ~/dots/nix#rust   # or python, notebook, node, c
direnv allow
```

CI runs the same statix, deadnix and alejandra checks on every push and pull request, plus rustfmt, clippy and the tests for `nx`. It also evaluates both flakes and builds the packages in `pkgs/`. Every Monday it opens a PR with updated lock files.

## Credits

- [mango](https://github.com/mangowm/mango)
- [niri](https://github.com/YaLTeR/niri) and [niri-flake](https://github.com/epireyn/niri-flake) (epireyn's fork of sodiboo's)
- [Noctalia](https://github.com/noctalia-dev/noctalia)
- [sysc-greet](https://github.com/Nomadcxx/sysc-greet)
- [Millennium](https://github.com/SteamClientHomebrew/Millennium), [Stylix](https://github.com/nix-community/stylix), [nixvim](https://github.com/nix-community/nixvim), [nixcord](https://github.com/FlameFlag/nixcord), [nh](https://github.com/nix-community/nh)
- [zen-browser-flake](https://github.com/0xc000022070/zen-browser-flake), [nix-flake-helium-browser](https://github.com/oxcl/nix-flake-helium-browser), [claude-code-nix](https://github.com/sadjow/claude-code-nix), [nix-flatpak](https://github.com/gmodena/nix-flatpak), [nix-index-database](https://github.com/nix-community/nix-index-database), [sops-nix](https://github.com/Mic92/sops-nix)
- [Gruvbox Plus icons](https://github.com/SylEleuth/gruvbox-plus-icon-pack) and [Gruvbox GTK theme](https://github.com/Fausto-Korpsvart/Gruvbox-GTK-Theme)

## License

My own code is [MIT](LICENSE). The themes, icons and wallpapers in [`assets/`](assets/README.md) belong to others and keep their own licenses.

<div align="center">
<br />
<sub>made with ❄️ and too many rebuilds</sub>
</div>
