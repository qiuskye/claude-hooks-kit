#!/usr/bin/env bash
# Notification hook: desktop notification when Claude needs you.
# stdin: JSON with .message and .session_id
payload=$(cat)
msg=$(printf '%s' "$payload" | python3 -c 'import sys,json;print(json.load(sys.stdin).get("message","Claude te necesita"))' 2>/dev/null)
notify-send -u normal -i dialog-information "Claude Code" "${msg:-Claude te necesita}" 2>/dev/null || true
