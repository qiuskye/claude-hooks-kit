#!/usr/bin/env bash
# PostToolUse hook (matcher: Bash): append every executed command to an audit log.
# Never blocks (always exit 0). Handy to review what actually ran in a session.
# stdin: JSON with .tool_input.command, .session_id, .cwd
# Output: ~/.claude/audit.log, one line: timestamp | session_id | cwd | command
payload=$(cat || true)

log_file="$HOME/.claude/audit.log"
mkdir -p "$(dirname "$log_file")" 2>/dev/null || true

line=$(printf '%s' "$payload" | python3 -c '
import sys, json, datetime
try:
    d = json.load(sys.stdin)
except Exception:
    d = {}
cmd = d.get("tool_input", {}).get("command", "")
if cmd:
    ts = datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    sid = str(d.get("session_id", "?")).replace("\n", " ")
    cwd = str(d.get("cwd", "?")).replace("\n", " ")
    cmd = str(cmd).replace("\n", " ")
    print(f"{ts} | {sid} | {cwd} | {cmd}")
' 2>/dev/null) || true

[ -n "$line" ] && printf '%s\n' "$line" >> "$log_file" 2>/dev/null || true

exit 0
