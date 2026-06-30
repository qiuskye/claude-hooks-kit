#!/usr/bin/env bash
# PreToolUse hook (matcher: Read|Edit|Write): block reading/editing secret files
# so their contents never land in the model context. Complements protect-paths.sh
# (which only blocks EDITS): this one also guards READS, allows safe templates
# (.env.example, ...), and covers system credential directories.
# stdin: JSON with .tool_input.file_path
# Exit 2 => Claude Code BLOCKS the call and shows stderr to the model.
# Exit 0 => the call proceeds normally.
payload=$(cat || true)

file=$(printf '%s' "$payload" | python3 -c '
import sys, json
try:
    d = json.load(sys.stdin)
except Exception:
    d = {}
print(d.get("tool_input", {}).get("file_path", ""))
' 2>/dev/null) || true

[ -n "$file" ] || exit 0
base=$(basename "$file" 2>/dev/null) || base="$file"

block() {
  echo "blocked by protect-secrets: sensitive file ($1)" >&2
  echo "  file: $file" >&2
  echo "  secrets are kept out of the context. Open it yourself if needed." >&2
  exit 2
}

case "$base" in
  # Templates WITHOUT real secrets -> allowed
  .env.example|.env.sample|.env.template|.env.dist|.env.test) exit 0 ;;
  # Env files with real secrets
  .env|.env.*) block "an .env file" ;;
  # Keys and certificates
  *.pem|*.key|*.p12|*.pfx|id_rsa|id_dsa|id_ecdsa|id_ed25519) block "a key/certificate" ;;
esac

# Typical system credential paths
echo "$file" | grep -Eq '/\.ssh/|/\.aws/credentials|/\.gnupg/|/\.config/gcloud/' && block "a credentials path"

exit 0
