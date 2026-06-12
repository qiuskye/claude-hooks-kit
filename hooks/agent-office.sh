#!/usr/bin/env bash
# Notification/Stop hook: feed session events to Agent Office (https://github.com/qiuskye/agent-office).
curl -s -X POST http://localhost:8741/hook -H 'Content-Type: application/json' -d @- >/dev/null 2>&1 || true
