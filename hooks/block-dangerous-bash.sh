#!/usr/bin/env bash
# PreToolUse hook (matcher: Bash): block only catastrophic, irreversible commands.
# Deliberately conservative — it does NOT touch everyday rm/git usage.
# stdin: JSON with .tool_input.command
# Exit 2 => Claude Code BLOCKS the command and shows stderr to the model.
# Exit 0 => the command proceeds normally.
payload=$(cat || true)

cmd=$(printf '%s' "$payload" | python3 -c '
import sys, json
try:
    d = json.load(sys.stdin)
except Exception:
    d = {}
print(d.get("tool_input", {}).get("command", ""))
' 2>/dev/null) || true

[ -n "$cmd" ] || exit 0

block() {
  echo "blocked by block-dangerous-bash: $1" >&2
  echo "  command: $cmd" >&2
  echo "  if you really need it, run it yourself in a terminal." >&2
  exit 2
}

# rm -r on root, home, or everything
echo "$cmd" | grep -Eq 'rm[[:space:]]+-[a-zA-Z]*r[a-zA-Z]*[[:space:]]+/([[:space:]]|$)'   && block "rm -r on / (would wipe the system)"
echo "$cmd" | grep -Eq 'rm[[:space:]]+-[a-zA-Z]*r[a-zA-Z]*[[:space:]]+/\*'                 && block "rm -r on /* (would wipe the system)"
echo "$cmd" | grep -Eq 'rm[[:space:]]+-[a-zA-Z]*r[a-zA-Z]*[[:space:]]+~([[:space:]/]|$)'   && block "rm -r on ~ (would wipe your home)"
echo "$cmd" | grep -Eq 'rm[[:space:]]+-[a-zA-Z]*r[a-zA-Z]*[[:space:]]+\$HOME'              && block "rm -r on \$HOME (would wipe your home)"

# fork bomb
echo "$cmd" | grep -Eq ':\(\)[[:space:]]*\{[[:space:]]*:\|:&[[:space:]]*\}[[:space:]]*;[[:space:]]*:' && block "fork bomb (would hang the machine)"

# format / overwrite a physical disk
echo "$cmd" | grep -Eq '\bmkfs(\.[a-z0-9]+)?\b'               && block "mkfs (formats a disk)"
echo "$cmd" | grep -Eq '\bdd\b.*of=/dev/(disk|sd|rdisk|nvme)' && block "dd onto a physical disk"

# recursive chmod 777 on root
echo "$cmd" | grep -Eq 'chmod[[:space:]]+-[a-zA-Z]*R[a-zA-Z]*[[:space:]]+777[[:space:]]+/([[:space:]]|$)' && block "chmod -R 777 / (breaks system permissions)"

# git push --force to a protected branch
if echo "$cmd" | grep -Eq 'git[[:space:]]+push' && echo "$cmd" | grep -Eq '(--force([[:space:]]|=|$)|[[:space:]]-f([[:space:]]|$))'; then
  echo "$cmd" | grep -Eq '\b(main|master|production|prod|release)\b' && block "git push --force to a protected branch"
fi

exit 0
