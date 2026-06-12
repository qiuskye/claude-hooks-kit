#!/usr/bin/env bash
# Stop hook: sound + notification when Claude finishes responding.
notify-send -u low -i emblem-default "Claude Code" "Ha terminado de responder ✅" 2>/dev/null || true
paplay /usr/share/sounds/freedesktop/stereo/complete.oga 2>/dev/null || true
