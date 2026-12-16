#!/bin/bash
# 每小時把筆記盒有改過的檔備份到使用者自己的私人 GitHub repo。
# 由 launchd 呼叫。沒有改動就什麼都不做。
set -euo pipefail
REPO="$(cd "$(dirname "$0")/.." && pwd)"
cd "$REPO"

# 還沒設定使用者自己的 repo（origin 還是範本）就不推
url="$(git remote get-url origin 2>/dev/null || true)"
if [ -z "$url" ] || echo "$url" | grep -q "chiukaun/life-zen"; then
  echo "還沒設定自己的備份 repo，跳過"; exit 0
fi

git add -A
if git diff --cached --quiet; then
  exit 0
fi
git commit -q -m "自動備份 $(date '+%Y-%m-%d %H:%M')"
git push -q origin HEAD
