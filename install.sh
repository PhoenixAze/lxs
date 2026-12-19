#!/usr/bin/env bash
# Universal installer for lxs (Linux System)
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_BIN="${SCRIPT_DIR}/lxs"

MODE="system"
TARGET_DIR="/usr/local/bin"

usage() {
  cat <<'EOF'
Usage: ./install.sh [options]

Options:
  --system       Install to /usr/local/bin/lxs (default, uses sudo if needed)
  --user         Install to ~/.local/bin/lxs (no root required)
  --uninstall    Remove installed lxs binary
  -h, --help     Show this help message
EOF
}

for arg in "$@"; do
  case "$arg" in
    --user)
      MODE="user"
      TARGET_DIR="${HOME}/.local/bin"
      ;;
    --system)
      MODE="system"
      TARGET_DIR="/usr/local/bin"
      ;;
    --uninstall)
      MODE="uninstall"
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      usage
      exit 1
      ;;
  esac
done

if [ "$MODE" = "uninstall" ]; then
  removed=0
  if [ -e "/usr/local/bin/lxs" ]; then
    if [ "${EUID:-$(id -u)}" -eq 0 ]; then
      rm -f /usr/local/bin/lxs
    elif command -v sudo >/dev/null 2>&1; then
      sudo rm -f /usr/local/bin/lxs
    else
      echo "Error: root privileges required to remove /usr/local/bin/lxs (sudo not found)." >&2
      exit 1
    fi
    echo "Removed /usr/local/bin/lxs"
    removed=1
  fi
  if [ -e "${HOME}/.local/bin/lxs" ]; then
    rm -f "${HOME}/.local/bin/lxs"
    echo "Removed ${HOME}/.local/bin/lxs"
    removed=1
  fi
  if [ "$removed" -eq 0 ]; then
    echo "lxs is not installed in /usr/local/bin or ~/.local/bin."
  fi
  exit 0
fi

if [ ! -f "$SOURCE_BIN" ]; then
  echo "Error: cannot find 'lxs' next to install.sh." >&2
  exit 1
fi

TARGET_BIN="${TARGET_DIR}/lxs"

if [ "$MODE" = "system" ]; then
  if [ "${EUID:-$(id -u)}" -eq 0 ]; then
    install -d -m 0755 "$TARGET_DIR"
    install -m 0755 "$SOURCE_BIN" "$TARGET_BIN"
  elif command -v sudo >/dev/null 2>&1; then
    sudo install -d -m 0755 "$TARGET_DIR"
    sudo install -m 0755 "$SOURCE_BIN" "$TARGET_BIN"
  else
    echo "Error: root privileges required to install to ${TARGET_DIR} (sudo not found). Try: ./install.sh --user" >&2
    exit 1
  fi
else
  install -d -m 0755 "$TARGET_DIR"
  install -m 0755 "$SOURCE_BIN" "$TARGET_BIN"
  if [[ ":${PATH}:" != *":${TARGET_DIR}:"* ]]; then
    echo "Note: add ${TARGET_DIR} to your PATH to run 'lxs' from anywhere:"
    echo "  export PATH=\"${TARGET_DIR}:\$PATH\""
  fi
fi

echo "Installed lxs -> ${TARGET_BIN}"
echo "Try running: lxs status"
