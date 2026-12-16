#!/bin/bash
# 每天早上九點，讓特助挑三題寫進今天的行程檔，再跳一則通知。
# 由 launchd 呼叫：morning-questions.sh <claude 指令的完整路徑>
set -euo pipefail
CLAUDE_BIN="${1:-claude}"
REPO="$(cd "$(dirname "$0")/.." && pwd)"
cd "$REPO"

"$CLAUDE_BIN" -p "現在是早上九點的排程。讀 .claude/skills/get-to-know/SKILL.md，照〈早上九點出題（選配）〉的〈九點被叫起來的時候〉做：挑三題寫進今天的行程檔。只做這件事，做完回一句「題目寫好了」。" \
  --permission-mode acceptEdits \
  --allowedTools "Read,Glob,Grep,Edit,Write"

osascript -e 'display notification "今天想認識你三件事，找特助的時候回答就好" with title "特助"' || true
