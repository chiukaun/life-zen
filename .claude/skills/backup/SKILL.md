---
name: backup
description: 幫使用者把筆記盒備份到他自己的私人 GitHub repo：開私人 repo、決定記帳要加密還是不上傳、裝每小時自動備份。預設不備份，使用者開口才做。Use when the user says 「幫我設定備份」「備份到 GitHub」「我的資料有沒有備份」「停掉備份」, or asks how to back up the vault.
---

# 備份（backup）

## 這支在做什麼

筆記盒預設只住在使用者的電腦上，不會自己上傳到任何地方。電腦壞了、被偷了，資料就沒了。

使用者想要有備份，這支幫他把筆記盒推到他自己的私人 GitHub repo（GitHub 是存程式碼的雲端服務，私人 repo 只有他自己看得到），再裝一個每小時自動備份一次的排程。

⛔ 預設不做。使用者開口說要備份才做。上傳到雲端是他的決定，特助不替他決定。

## 開始之前，先跟使用者講清楚三件事

一次講完，問他要不要繼續：

1. 資料會放到 GitHub 的伺服器上。GitHub 會把資料加密存放、傳輸時也加密，但解開的鑰匙在 GitHub 手上，不是只有你解得開
2. 記帳要選一種：
	- 加密後再上傳（git-crypt）：記帳檔在 GitHub 上是亂碼，只有你的電腦解得開。要另外保管一把鑰匙檔，鑰匙丟了，備份裡的記帳就救不回來
	- 不上傳：記帳只留在你的電腦上，備份裡沒有記帳
3. 要有一個 GitHub 帳號（免費的就可以）

## 步驟

1. 確認工具：`command -v git gh`。沒有 `gh` 就請使用者裝（macOS：`brew install gh`）；`gh auth status` 沒登入就請他跑 `gh auth login`，照畫面登入。這兩步只有他能做，其他特助做
2. 記帳選「加密」：
	- 確認有 git-crypt：`command -v git-crypt`，沒有就請他裝（`brew install git-crypt`）
	- `git-crypt init`
	- `.gitattributes` 加一行：`005[[:space:]]記帳/** filter=git-crypt diff=git-crypt`
	- 匯出鑰匙：`git-crypt export-key ~/Desktop/生活禪-記帳鑰匙.key`，請使用者把這個檔放進密碼管理工具或隨身碟，放好之後從桌面刪掉。⚠️ 這把鑰匙不能放進筆記盒、不能上傳
	- 記帳選「不上傳」：`.gitignore` 裡 `# 005 記帳/` 那行前面的 `#` 拿掉
3. 換成使用者自己的 repo：
	- 先看 `git rev-parse --is-inside-work-tree`：使用者是下載 ZIP 的，這裡還不是 git repo，先跑 `git init -b main`、`git add -A`、`git commit -m "第一次備份"`（`.gitattributes`、`.gitignore` 要在 `git add` 之前改好）
	- 是 clone 下來的：原本的 `origin` 是範本的網址，改名留著之後拿更新：`git remote rename origin template`
	- 開私人 repo 並推上去：`gh repo create <使用者取的名字> --private --source . --push`
	- ⛔ 一定是 `--private`
4. 驗證：
	- `gh repo view --json visibility` 要是 `PRIVATE`
	- 選加密的：挑一份記帳檔跑 `git show "HEAD:005 記帳/記帳 YYYY-MM.md" | head -c 10`，開頭要是 `GITCRYPT`；不是就停下來，跟使用者講，不要繼續推
	- 選不上傳的：`git ls-files "005 記帳"` 要是空的
5. 裝每小時自動備份（macOS）：
	- 把 `scripts/backup.plist` 複製到 `~/Library/LaunchAgents/com.life-zen.backup.plist`，把裡面的 `__REPO__` 換成這個 repo 的完整路徑
	- `launchctl load ~/Library/LaunchAgents/com.life-zen.backup.plist`
	- 跟使用者說：之後每小時整點，有改過的檔會自動備份上去；電腦要開著才會跑
6. 回報：repo 的網址、記帳選了哪一種、鑰匙放好了沒、自動備份裝好了沒

## 使用者想停掉備份

- `launchctl unload ~/Library/LaunchAgents/com.life-zen.backup.plist`，停掉自動備份
- 雲端那份要不要刪，是他的決定（刪掉 GitHub repo 救不回來）。要刪的話把步驟準備好，讓他自己按

## 使用者問「我的資料有沒有備份」

- 看 `git remote -v` 有沒有他自己的 repo、`git log -1` 最後一次備份是什麼時候、`launchctl list | grep life-zen.backup` 排程還在不在，照實回報
