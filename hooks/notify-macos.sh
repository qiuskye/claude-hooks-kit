#!/usr/bin/env bash
# Notification hook (macOS): native notification via osascript when Claude needs you.
# stdin: JSON with .message and .session_id
# macOS counterpart of notify-desktop.sh (which uses notify-send on Linux).
payload=$(cat || true)

msg=$(printf '%s' "$payload" | python3 -c '
import sys, json
try:
    d = json.load(sys.stdin)
except Exception:
    d = {}
print(d.get("message", "Claude te necesita"))
' 2>/dev/null) || true
msg=${msg:-"Claude te necesita"}

# Escape backslashes and double quotes for AppleScript string literal
esc=$(printf '%s' "$msg" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g') || esc="Claude te necesita"

osascript -e "display notification \"$esc\" with title \"Claude Code\" sound name \"Glass\"" 2>/dev/null || true

exit 0
