# 🪝 claude-hooks-kit

Small, copy-paste-ready hooks for [Claude Code](https://claude.com/claude-code). Each hook is a tiny shell script you wire into `~/.claude/settings.json` — no dependencies beyond standard Linux tools.

## Hooks

| Hook | Event | What it does |
|------|-------|--------------|
| `notify-desktop.sh` | Notification | Desktop notification when Claude needs your permission or input |
| `stop-sound.sh` | Stop | Plays a sound + notification when Claude finishes responding |
| `auto-backup.sh` | PostToolUse | Keeps a timestamped copy of every file Claude edits, in `~/.claude/backups` |
| `agent-office.sh` | Notification / Stop | Feeds your live session events to [Agent Office](https://github.com/qiuskye/agent-office) 🏢 |

## Install

```bash
git clone https://github.com/qiuskye/claude-hooks-kit ~/.claude/hooks-kit
chmod +x ~/.claude/hooks-kit/hooks/*.sh
```

Then add the hooks you want to `~/.claude/settings.json` (see `settings-example.json`), or configure them interactively with the `/hooks` command inside Claude Code.

## Why hooks?

Claude Code emits JSON events (on stdin) at key moments — when it needs permission, finishes a reply, or uses a tool. Hooks let you react: notify, log, back up, or pipe the event anywhere. These scripts are minimal starting points — fork and tweak.

## License

MIT
