#!/usr/bin/env bash
set -euo pipefail
TARGET="${1:---target=agents}"
REPO_DIR="$(cd "$(dirname "$0")" && pwd)"

install_into() {
  local dest="$1"
  mkdir -p "$dest"
  for s in "$REPO_DIR"/skills/*/; do
    local name
    name="$(basename "$s")"
    if [ -e "$dest/$name" ]; then
      echo "skip existing: $dest/$name"
    else
      cp -R "$s" "$dest/$name"
      echo "installed: $dest/$name"
    fi
  done
}

case "$TARGET" in
  --target=claude) install_into "$HOME/.claude/skills" ;;
  --target=codex)  install_into "$HOME/.codex/skills" ;;
  --target=cursor) install_into "$HOME/.cursor/skills" ;;
  --target=agents|--target=all)
    install_into "$HOME/.agents/skills"
    [ "$TARGET" = "--target=all" ] && install_into "$HOME/.claude/skills"
    ;;
  --dry-run)
    python3 "$REPO_DIR/bin/skill-lint.py"
    ;;
  *)
    echo "Usage: ./install.sh [--target=agents|claude|codex|cursor|all | --dry-run]"
    exit 2
    ;;
esac
