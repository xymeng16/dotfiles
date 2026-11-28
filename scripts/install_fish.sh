#!/usr/bin/env bash
set -euo pipefail

# The Damin theme requires Fish >= 3.7. Use the official standalone Linux
# binary; --system installs it in /usr/local without replacing packaged Fish.
FISH_VERSION=4.9.3
SYSTEM_INSTALL=false
for arg in "$@"; do
  case "$arg" in
    --system)
      SYSTEM_INSTALL=true
      ;;
    *)
      printf 'Unknown option: %s\nUsage: %s [--system]\n' "$arg" "$0" >&2
      exit 1
      ;;
  esac
done

BIN_DIR="$HOME/.local/bin"
PRIVILEGED_CMD=()
if $SYSTEM_INSTALL; then
  BIN_DIR=/usr/local/bin
  if (( EUID != 0 )); then
    PRIVILEGED_CMD=(sudo)
  fi
fi

fish_is_compatible() {
  local version major minor remainder
  version=$("$1" --version 2>/dev/null) || return 1
  version=${version##* }
  IFS=. read -r major minor remainder <<<"$version"
  [[ "$major" =~ ^[0-9]+$ && "$minor" =~ ^[0-9]+$ ]] || return 1
  (( major > 3 || (major == 3 && minor >= 7) ))
}

finish_install() {
  if $SYSTEM_INSTALL; then
    if ! grep -Fxq -- "$BIN_DIR/fish" /etc/shells 2>/dev/null; then
      printf '%s\n' "$BIN_DIR/fish" | "${PRIVILEGED_CMD[@]}" tee -a /etc/shells >/dev/null
    fi
    printf 'Set Fish as your login shell:\n  chsh -s %s/fish\nThen log out and log back in.\n' "$BIN_DIR"
  else
    printf 'To use Fish in your current Bash session:\n  export PATH="$HOME/.local/bin:$PATH"\n  hash -r\n  fish\n'
  fi
}

if [[ $(uname -s) != Linux ]]; then
  echo "This installer supports Linux only." >&2
  exit 1
fi

if $SYSTEM_INSTALL && (( EUID != 0 )) && ! command -v sudo >/dev/null 2>&1; then
  echo "System installation requires sudo or running this installer as root." >&2
  exit 1
fi

if [[ -x "$BIN_DIR/fish" ]] && fish_is_compatible "$BIN_DIR/fish"; then
  printf 'Compatible Fish already installed at %s.\n' "$BIN_DIR/fish"
  finish_install
  exit 0
fi

existing_fish=$(command -v fish || true)
if ! $SYSTEM_INSTALL && [[ ! -e "$BIN_DIR/fish" && ! -L "$BIN_DIR/fish" && -n "$existing_fish" ]] && fish_is_compatible "$existing_fish"; then
  printf 'Compatible Fish already available at %s.\n' "$existing_fish"
  finish_install
  exit 0
fi

case $(uname -m) in
  x86_64)
    ARCH=x86_64
    CHECKSUM=8f643d10ad1abb0ef7072764c01ceb5cf61b2d373fda400cf60f0bad69b7e095
    ;;
  aarch64|arm64)
    ARCH=aarch64
    CHECKSUM=57349f0111728c64b703a84e611aa97ff4d1fa8466385d64e67bd5bc3ffa49fc
    ;;
  *)
    printf 'Unsupported architecture for the standalone Fish binary: %s.\n' "$(uname -m)" >&2
    exit 1
    ;;
esac

for dependency in curl tar xz sha256sum install mktemp; do
  if ! command -v "$dependency" >/dev/null 2>&1; then
    printf 'Missing download/extraction tool: %s.\n' "$dependency" >&2
    exit 1
  fi
done

mkdir -p "$HOME/.cache"
stage_dir=$(mktemp -d "$HOME/.cache/dotfiles-fish.XXXXXX")
trap 'rm -rf -- "$stage_dir"' EXIT
archive="$stage_dir/fish.tar.xz"
url="https://github.com/fish-shell/fish-shell/releases/download/$FISH_VERSION/fish-$FISH_VERSION-linux-$ARCH.tar.xz"

printf 'Installing Fish %s in %s...\n' "$FISH_VERSION" "$BIN_DIR"
curl --fail --location --silent --show-error --retry 3 --proto '=https' --tlsv1.2 --output "$archive" "$url"
if ! printf '%s  %s\n' "$CHECKSUM" "$archive" | sha256sum --check --status; then
  echo "Fish archive checksum verification failed." >&2
  exit 1
fi
tar -xJf "$archive" -C "$stage_dir" -- fish
if ! fish_is_compatible "$stage_dir/fish"; then
  echo "Downloaded Fish does not meet the theme's Fish >= 3.7 requirement." >&2
  exit 1
fi
"${PRIVILEGED_CMD[@]}" install -D -m 755 "$stage_dir/fish" "$BIN_DIR/fish"
"$BIN_DIR/fish" --version
finish_install
