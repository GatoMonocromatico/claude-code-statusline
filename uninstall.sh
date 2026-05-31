#!/usr/bin/env bash
set -euo pipefail

INSTALL_DIR="$HOME/.claude"
SCRIPT_DST="$INSTALL_DIR/statusline-command.sh"
SETTINGS="$INSTALL_DIR/settings.json"

bold()  { printf '\033[1m%s\033[0m' "$*"; }
green() { printf '\033[32m%s\033[0m' "$*"; }

echo
echo "$(bold 'Uninstalling claude-code-statusline...')"
echo

if [ -f "$SCRIPT_DST" ]; then
  rm "$SCRIPT_DST"
  echo "$(green '✓') Removed $SCRIPT_DST"
fi

if [ -f "$SETTINGS" ] && command -v python3 >/dev/null 2>&1; then
  python3 - "$SETTINGS" <<'PYEOF'
import json, sys

path = sys.argv[1]
with open(path) as f:
    cfg = json.load(f)
cfg.pop("statusLine", None)
with open(path, "w") as f:
    json.dump(cfg, f, indent=2)
    f.write("\n")
PYEOF
  echo "$(green '✓') Removed statusLine entry from $SETTINGS"
fi

echo
echo "$(bold 'Done!') The status bar will be gone on next Claude Code start."
echo
