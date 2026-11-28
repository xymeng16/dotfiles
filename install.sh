#!/usr/bin/env bash

INSTALL_DESKTOP=false
for arg in "$@"; do
  case "$arg" in
    --desktop)
      INSTALL_DESKTOP=true
      ;;
    *)
      printf 'Unknown option: %s\nUsage: %s [--desktop]\n' "$arg" "$0" >&2
      exit 1
      ;;
  esac
done

if [ ! -r /etc/os-release ]; then
  echo "Unable to detect the Linux distribution: /etc/os-release is missing." >&2
  exit 1
fi
. /etc/os-release

case "${ID:-}" in
  arch)
    PKGS=(fish tmux neovim tree-sitter tree-sitter-cli ripgrep fzf rust keychain unzip)
    if $INSTALL_DESKTOP; then
      PKGS+=(
        adobe-source-han-sans-cn-fonts adobe-source-han-serif-cn-fonts noto-fonts-cjk
        wqy-microhei wqy-microhei-lite wqy-bitmapfont wqy-zenhei
        ttf-arphic-ukai ttf-arphic-uming
        fcitx5-im fcitx5-lua fcitx5-chinese-addons fcitx5-rime librime
      )
    fi
    UPDATE_CMD=(sudo pacman -Syy)
    INSTALL_CMD=(sudo pacman -S)
    ;;
  ubuntu)
    if $INSTALL_DESKTOP; then
      echo "Desktop installation (--desktop) is not supported on Ubuntu." >&2
      exit 1
    fi
    PKGS=(tmux neovim libtree-sitter-dev ripgrep fzf rustc cargo build-essential keychain unzip curl xz-utils)
    UPDATE_CMD=(sudo apt-get update)
    INSTALL_CMD=(sudo apt-get install -y)
    ;;
  *)
    printf 'Unsupported distribution: %s. Supported distributions: Arch Linux and Ubuntu.\n' "${ID:-unknown}" >&2
    exit 1
    ;;
esac

if git submodule status | grep --quiet '^-'; then
  echo "Please initialize submodules first."
  exit 1
fi

SCRIPT=$(readlink -f "$0")
SCRIPT_DIR=$(dirname "$SCRIPT")
FCITX5_DIR="$HOME/.local/share/fcitx5/"
CONFIG_DIR="$HOME/.config/"

CONFIGS_TO_BE_INSTALLED="fish gdb nvim tex wezterm starship"

# Install the necessary packages using the distribution's package manager.
"${UPDATE_CMD[@]}" || exit 1

if [ "$ID" = ubuntu ] && apt-cache show tree-sitter-cli >/dev/null 2>&1; then
  PKGS+=(tree-sitter-cli)
fi

"${INSTALL_CMD[@]}" "${PKGS[@]}" || exit 1

if [ "$ID" = ubuntu ]; then
  bash "$SCRIPT_DIR/scripts/install_fish.sh" || exit 1
  export PATH="$HOME/.local/bin:${CARGO_HOME:-$HOME/.cargo}/bin:$PATH"
  if ! command -v tree-sitter >/dev/null 2>&1; then
    # This version supports the Rust compiler packaged with Ubuntu 22.04.
    cargo install --locked --version 0.22.6 tree-sitter-cli || exit 1
  fi
fi

if $INSTALL_DESKTOP; then
  # TODO: Check if those environments exist
  sudo tee -a /etc/environment >/dev/null <<'EOF'
GTK_IM_MODULE=fcitx
QT_IM_MODULE=fcitx
SDL_IM_MODULE=fcitx
XMODIFIERS=@im=fcitx
EOF

  mkdir -p "$FCITX5_DIR"
  ln -s "$SCRIPT_DIR/rime" "$FCITX5_DIR"
fi

mkdir -p "$CONFIG_DIR"
for dir in $CONFIGS_TO_BE_INSTALLED; do
  if [ -d "$CONFIG_DIR/$dir" ]; then
    echo "$CONFIG_DIR/$dir exists"
  else
    ln -s "$SCRIPT_DIR/$dir" "$CONFIG_DIR"
    echo "$CONFIG_DIR/$dir copied"
  fi
done

# Install tmux related files
mkdir -p "$CONFIG_DIR/tmux"
ln -s "$SCRIPT_DIR/tmux/.tmux.conf" "$CONFIG_DIR/tmux/tmux.conf"
ln -s "$SCRIPT_DIR/tmux/.tmux.conf.local" "$CONFIG_DIR/tmux/tmux.conf.local"
