# Xiangyi's dotfiles repo (WIP)

This repo aims to provide a consistent terminal experience among different platforms (Linux, Windows and macOS).

## Installation
**WARNING:** This repo is a personal configuration archive and is publicly distributed on an "AS IS" basis. Although installation scripts under different platforms are provided, people who wants to have a try on these dotfiles are kindly suggested to fork this repo, have a brief review of the configurations and, backup corresponding configurations of their own.

### Linux
Clone this repo at your favorite place, say `~/code/dotfiles/`. The `install.sh` script detects Arch Linux or Ubuntu, installs the required packages, and symlinks configurations into `~/.config`.
```shell
git clone https://github.com/xymeng16/dotfiles && cd dotfiles && chmod +x install.sh && ./install.sh
```
On Arch Linux, run `./install.sh --desktop` to also install Chinese fonts and the Fcitx5/Rime input method and configure the IME environment. Ubuntu supports the default installation only; `--desktop` reports that desktop installation is unsupported and exits.

On Ubuntu releases without an APT package for `tree-sitter-cli`, the script installs version 0.22.6 with Cargo.

The Fish theme requires Fish 3.7 or newer. On Ubuntu, the installer downloads a compatible standalone Fish into `~/.local/bin` when needed. Other Ubuntu packages are still installed with APT.

If Fish was already installed but reports unsupported `$(...)` syntax or a missing `path` command, run the Fish-only installer from this checkout:

```shell
bash scripts/install_fish.sh
export PATH="$HOME/.local/bin:$PATH"
hash -r
fish
```

By default, the Fish-only installer writes beneath your home directory and does not use `sudo`. Add `~/.local/bin` to your Bash `PATH` for future sessions if your login profile does not already include it.

For a system installation, run:

```shell
bash scripts/install_fish.sh --system
chsh -s /usr/local/bin/fish
```

This installs Fish in `/usr/local/bin` using `sudo` when needed, adds its full executable path to `/etc/shells`, and leaves the APT-managed `/usr/bin/fish` in place. The `chsh` command changes your account's login shell; log out and back in afterward. Other users can also run the system-installed Fish. A home-directory Fish can also be used as a login shell if its full executable path is added to `/etc/shells` by an administrator.

*Please read the script carefully before executing it.*
