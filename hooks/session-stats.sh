#!/usr/bin/env bash
# PostToolUse hook: append one CSV line per tool use to ~/.claude/stats.csv for usage analytics.
# stdin: JSON with .session_id and .tool_name
# Output format: timestamp,session_id,tool_name
payload=$(cat || true)

stats_file="$HOME/.claude/stats.csv"
mkdir -p "$(dirname "$stats_file")" 2>/dev/null || true

# Create header on first run
[ -f "$stats_file" ] || printf 'timestamp,session_id,tool_name\n' > "$stats_file" 2>/dev/null || true

line=$(printf '%s' "$payload" | python3 -c '
import sys, json, datetime
try:
    d = json.load(sys.stdin)
except Exception:
    d = {}
ts = datetime.datetime.now().isoformat(timespec="seconds")
sid = str(d.get("session_id", "")).replace(",", "_")
tool = str(d.get("tool_name", "")).replace(",", "_")
if sid or tool:  # skip malformed/empty events
    print(f"{ts},{sid},{tool}")
' 2>/dev/null) || true

[ -n "$line" ] && printf '%s\n' "$line" >> "$stats_file" 2>/dev/null || true

exit 0
