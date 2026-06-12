#!/usr/bin/env bash
# PostToolUse hook (matcher: Edit|Write): timestamped backup of every file Claude edits.
# stdin: JSON with .tool_input.file_path
payload=$(cat)
fp=$(printf '%s' "$payload" | python3 -c 'import sys,json;print(json.load(sys.stdin).get("tool_input",{}).get("file_path",""))' 2>/dev/null)
[ -f "$fp" ] || exit 0
dst="$HOME/.claude/backups/$(date +%Y%m%d)"
mkdir -p "$dst"
cp "$fp" "$dst/$(date +%H%M%S)_$(basename "$fp")" 2>/dev/null || true
