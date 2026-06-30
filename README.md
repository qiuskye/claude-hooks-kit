# 🪝 claude-hooks-kit

Small, copy-paste-ready hooks for [Claude Code](https://claude.com/claude-code). Each hook is a tiny shell script you wire into `~/.claude/settings.json` — no dependencies beyond standard Linux/macOS tools and `python3` for JSON parsing.

## Hooks

| Hook | Event | What it does |
|------|-------|--------------|
| `notify-desktop.sh` | Notification | Desktop notification (Linux, `notify-send`) when Claude needs your permission or input |
| `notify-macos.sh` | Notification | Same thing on macOS, via `osascript display notification` 🍎 |
| `stop-sound.sh` | Stop | Plays a sound + notification when Claude finishes responding |
| `auto-backup.sh` | PostToolUse | Keeps a timestamped copy of every file Claude edits, in `~/.claude/backups` |
| `session-stats.sh` | PostToolUse | Appends `timestamp,session_id,tool_name` to `~/.claude/stats.csv` — free usage analytics |
| `protect-paths.sh` | PreToolUse | Blocks edits to sensitive files (`.env`, `*secret*`, `*credential*`, `id_rsa`, `*.pem`) before they happen 🛡️ |
| `protect-secrets.sh` | PreToolUse | Blocks **reading** *and* editing secret files (so they never enter context), while allowing safe templates like `.env.example` and covering `~/.ssh`, `~/.aws/credentials`, … 🔒 |
| `block-dangerous-bash.sh` | PreToolUse | Blocks only catastrophic Bash commands (`rm -rf /`, `mkfs`, `dd of=/dev/…`, fork bombs, `git push --force` to `main`) — conservative, never touches everyday commands 🛑 |
| `audit-log.sh` | PostToolUse | Appends every executed Bash command to `~/.claude/audit.log` (`timestamp | session_id | cwd | command`) — never blocks 📜 |
| `agent-office.sh` | Notification / Stop | Feeds your live session events to [Agent Office](https://github.com/qiuskye/agent-office) 🏢 |

## How Claude Code hooks work

Claude Code fires events at key moments of a session and runs your configured commands, piping a JSON payload to each hook's **stdin**:

- **Notification** — Claude needs your permission or input. Payload includes `.message` and `.session_id`.
- **Stop** — Claude finished responding.
- **PreToolUse** — fires *before* a tool runs. Payload includes `.tool_name` and `.tool_input` (e.g. `.tool_input.file_path` for Edit/Write). **Exit code 2 blocks the tool call** — Claude never executes it, and your stderr is fed back to the model as the reason. Exit 0 lets it through.
- **PostToolUse** — fires *after* a tool ran, same payload shape plus the tool's response.

A `matcher` in `settings.json` (e.g. `"Edit|Write"`) restricts Pre/PostToolUse hooks to specific tools; omit it to catch everything. All scripts here parse stdin with `python3 -c` and end every fallible command with `|| true`, so a broken notifier or a missing file never breaks your Claude session — the only intentional non-zero exits are the blocking `exit 2` of the guard hooks (`protect-paths.sh`, `protect-secrets.sh`, `block-dangerous-bash.sh`).

## Install

```bash
git clone https://github.com/qiuskye/claude-hooks-kit ~/.claude/hooks-kit
chmod +x ~/.claude/hooks-kit/hooks/*.sh
```

Then add the hooks you want to `~/.claude/settings.json` (see `settings-example.json`), or configure them interactively with the `/hooks` command inside Claude Code.

## Linux / macOS

- **Linux**: `notify-desktop.sh` uses `notify-send` (libnotify) and `stop-sound.sh` uses `paplay` with the freedesktop sound theme — both ship with most desktop distros.
- **macOS**: use `notify-macos.sh` instead of `notify-desktop.sh`; it relies only on the built-in `osascript`. For the Stop sound, swap `paplay ...` for `afplay /System/Library/Sounds/Glass.aiff` in `stop-sound.sh`.
- Everything else (`auto-backup.sh`, `session-stats.sh`, `protect-paths.sh`, `protect-secrets.sh`, `block-dangerous-bash.sh`, `audit-log.sh`, `agent-office.sh`) is portable as-is.

## Customizing protect-paths

The blocklist lives in the `PATTERNS=( ... )` array at the top of `hooks/protect-paths.sh` — plain shell globs, matched case-insensitively against both the full path and the basename. Add your own (`*.key`, `terraform.tfstate`, …) and they take effect immediately.

## Troubleshooting

- **Hook does nothing?** Check it's executable: `chmod +x ~/.claude/hooks-kit/hooks/*.sh`.
- **Test a hook by hand** — every hook just reads JSON from stdin, so you can fake an event:

  ```bash
  echo '{}' | ./hooks/notify-desktop.sh
  echo '{"tool_input":{"file_path":"/tmp/.env"}}' | ./hooks/protect-paths.sh; echo "exit=$?"   # expect exit=2
  ```

- **Still stuck?** Run `claude --debug` and watch the hook execution logs, or re-check the JSON you merged into `~/.claude/settings.json` (`python3 -m json.tool ~/.claude/settings.json`).

## License

MIT
