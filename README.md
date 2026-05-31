# claude-code-statusline

A minimal status bar for [Claude Code](https://claude.ai/code) that shows context window fill and session rate-limit usage in real time — nothing more.

```
◕ 72% ctx  │  ████████░░ 82% limit  resets 43m
```

Color shifts green → yellow → red as usage climbs. When the context or limit data isn't available yet the indicators show `···` instead of stale numbers.

---

## Requirements

- Claude Code (CLI, desktop app, or IDE extension)
- `bash` 4+
- [`jq`](https://jqlang.org)
- `python3` (used only by the installer)

---

## Install

```bash
git clone https://github.com/GatoMonocromatico/claude-code-statusline.git
cd claude-code-statusline
bash install.sh
```

Restart Claude Code. The status bar appears at the bottom of every session.

The installer does two things:

1. Copies `statusline.sh` to `~/.claude/statusline-command.sh`
2. Adds a `statusLine` entry to `~/.claude/settings.json`

No daemons, no background processes, no telemetry.

---

## What it shows

| Segment | Source field | Description |
|---|---|---|
| `◕ 72% ctx` | `context_window.used_percentage` | How full the current context window is; arc icon steps ○ → ◔ → ◑ → ◕ → ● |
| `████████░░ 82% limit` | `rate_limits.five_hour.used_percentage` | Fraction of the 5-hour session limit used |
| `resets 43m` | `rate_limits.five_hour.resets_at` | Time until the rate-limit window resets |

---

<img width="578" height="43" alt="image" src="https://github.com/user-attachments/assets/412e51ad-2c39-485f-9f73-74ec3c862780" />

---
## Customization

### Accent color

Write a 6-digit hex color to `~/.claude/statusline-accent` to override the default green/yellow/red scheme with a fixed color:

```bash
echo "7c3aed" > ~/.claude/statusline-accent   # purple
echo "0ea5e9" > ~/.claude/statusline-accent   # sky blue
echo "f97316" > ~/.claude/statusline-accent   # orange
```

Remove the file to restore the traffic-light default.

### Refresh interval

The status bar polls every 30 seconds. Edit `~/.claude/settings.json` to change it:

```json
"statusLine": {
  "refreshInterval": 10
}
```

---

## Uninstall

```bash
bash uninstall.sh
```

---

## How it works

Claude Code's `statusLine.command` feature pipes a JSON payload to any shell command on each refresh tick. This script reads two fields from that payload and renders a compact ANSI string. No state is stored between ticks.

---

## License

MIT
