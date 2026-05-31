#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INSTALL_DIR="$HOME/.claude"
SCRIPT_DST="$INSTALL_DIR/statusline-command.sh"
SETTINGS="$INSTALL_DIR/settings.json"

bold()  { printf '\033[1m%s\033[0m' "$*"; }
green() { printf '\033[32m%s\033[0m' "$*"; }
red()   { printf '\033[31m%s\033[0m' "$*"; }

echo
echo "$(bold 'Installing claude-code-statusline...')"
echo

if ! command -v python3 >/dev/null 2>&1; then
  echo "$(red '✗') python3 is required but not found. Install it and re-run."
  exit 1
fi

if ! command -v jq >/dev/null 2>&1; then
  echo "$(red '✗') jq is required but not found."
  echo "  Ubuntu/Debian: sudo apt install jq"
  echo "  macOS:         brew install jq"
  exit 1
fi

mkdir -p "$INSTALL_DIR"

cp "$SCRIPT_DIR/statusline.sh" "$SCRIPT_DST"
chmod +x "$SCRIPT_DST"
echo "$(green '✓') Copied statusline.sh → $SCRIPT_DST"

python3 - "$SETTINGS" "$SCRIPT_DST" <<'PYEOF'
import json, sys, os

settings_path = sys.argv[1]
script_path   = sys.argv[2]

cfg = {}
if os.path.isfile(settings_path):
    with open(settings_path) as f:
        cfg = json.load(f)

cfg["statusLine"] = {
    "type": "command",
    "command": f"bash {script_path}",
    "refreshInterval": 30,
}

with open(settings_path, "w") as f:
    json.dump(cfg, f, indent=2)
    f.write("\n")
PYEOF

echo "$(green '✓') Updated $SETTINGS"
echo
echo "$(bold 'Done!') Restart Claude Code to activate the status bar."
echo
echo "  Optional: set a custom accent color"
echo "    echo '7c3aed' > ~/.claude/statusline-accent   # purple"
echo "    echo '0ea5e9' > ~/.claude/statusline-accent   # sky blue"
echo
