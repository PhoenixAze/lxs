#!/usr/bin/env bash
# Universal installer for mypc
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_BIN="${SCRIPT_DIR}/mypc"

MODE="system"
TARGET_DIR="/usr/local/bin"

usage() {
  cat <<'EOF'
Usage: ./install.sh [options]

Options:
  --system       Install to /usr/local/bin/mypc (default, uses sudo if needed)
  --user         Install to ~/.local/bin/mypc (no root required)
  --uninstall    Remove installed mypc binary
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
  if [ -e "/usr/local/bin/mypc" ]; then
    if [ "${EUID}" -eq 0 ]; then
      rm -f /usr/local/bin/mypc
    else
      sudo rm -f /usr/local/bin/mypc
    fi
    echo "Removed /usr/local/bin/mypc"
    removed=1
  fi
  if [ -e "${HOME}/.local/bin/mypc" ]; then
    rm -f "${HOME}/.local/bin/mypc"
    echo "Removed ${HOME}/.local/bin/mypc"
    removed=1
  fi
  if [ "$removed" -eq 0 ]; then
    echo "mypc is not installed in /usr/local/bin or ~/.local/bin."
  fi
  exit 0
fi

if [ ! -f "$SOURCE_BIN" ]; then
  echo "Error: cannot find 'mypc' next to install.sh." >&2
  exit 1
fi

TARGET_BIN="${TARGET_DIR}/mypc"

if [ "$MODE" = "system" ]; then
  if [ "${EUID}" -eq 0 ]; then
    install -d -m 0755 "$TARGET_DIR"
    install -m 0755 "$SOURCE_BIN" "$TARGET_BIN"
  else
    sudo install -d -m 0755 "$TARGET_DIR"
    sudo install -m 0755 "$SOURCE_BIN" "$TARGET_BIN"
  fi
else
  install -d -m 0755 "$TARGET_DIR"
  install -m 0755 "$SOURCE_BIN" "$TARGET_BIN"
  if [[ ":${PATH}:" != *":${TARGET_DIR}:"* ]]; then
    echo "Note: add ${TARGET_DIR} to your PATH to run 'mypc' from anywhere:"
    echo "  export PATH=\"${TARGET_DIR}:\$PATH\""
  fi
fi

echo "Installed mypc -> ${TARGET_BIN}"
echo "Try running: mypc status"
