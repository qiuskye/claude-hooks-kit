#!/usr/bin/env bash
# PreToolUse hook (matcher: Edit|Write): block edits to sensitive files.
# stdin: JSON with .tool_input.file_path
# Exit 2 => Claude Code BLOCKS the tool call and shows stderr to the model.
# Exit 0 => the edit proceeds normally.
#
# >>> Edit this list to suit your project (shell glob patterns, matched <<<
# >>> case-insensitively against the full path AND the basename).      <<<
PATTERNS=(
  "*.env"
  ".env*"
  "*secret*"
  "*credential*"
  "*id_rsa*"
  "*.pem"
)

payload=$(cat || true)

fp=$(printf '%s' "$payload" | python3 -c '
import sys, json
try:
    d = json.load(sys.stdin)
except Exception:
    d = {}
print(d.get("tool_input", {}).get("file_path", ""))
' 2>/dev/null) || true

# Nothing to check -> allow
[ -n "$fp" ] || exit 0

# Case-insensitive glob matching
shopt -s nocasematch 2>/dev/null || true
base=$(basename "$fp" 2>/dev/null) || base="$fp"

for pat in "${PATTERNS[@]}"; do
  # shellcheck disable=SC2254
  case_match=0
  [[ "$fp" == $pat || "$base" == $pat ]] && case_match=1
  if [ "$case_match" -eq 1 ]; then
    echo "bloqueado por protect-paths: '$fp' coincide con el patrón protegido '$pat'" >&2
    exit 2
  fi
done

exit 0
