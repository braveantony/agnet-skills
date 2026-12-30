# astack

給 AI coding agent 用的 skills。可以裝在 Claude Code、Codex CLI、OpenCode、Antigravity CLI（agy）。

## Skills

Skill 是寫給 AI 的工作說明，AI 遇到對應的工作就會照著做。astack 有五個：

- **準備工具**：[setup](plugins/astack/skills/setup/)
  - 檢查 astack 要用的工具有沒有裝、版本對不對，你同意後幫你裝好。
  - 用法見下方的[準備工具](#準備工具setup)。
- **錄下操作過程**：[recorded-runs](plugins/astack/skills/recorded-runs/)
  - 在主機上裝服務、改設定或查問題時，把終端機畫面錄下來並轉成文字檔，事後查得到做了什麼、有沒有成功。
  - 重跑時另存新檔，失敗的紀錄也會留著。
- **寫文件**：[writing-documentation](plugins/astack/skills/writing-documentation/)
  - 寫手冊、SOP、README、文件網站或架構圖時，讓 AI 每次都照同一套規則：用字淺顯、每個指令都說明用途、附上實際執行的結果。
  - 文件怎麼分類，參考 [Diátaxis](https://diataxis.fr/) 這套方法，內容取自 [joshuadavidthomas/agent-skills](https://github.com/joshuadavidthomas/agent-skills)（MIT 授權）。
- **畫 Kubernetes 網路圖**：[k8s-network-diagram](plugins/astack/skills/k8s-network-diagram/)
  - 依你的實際環境，畫出封包經過哪些節點、Pod 和網卡。
  - 可以畫成平面圖，或能旋轉、逐步播放的 3D 網頁。
- **用 Podman 部署應用**：[podman-quadlet-deploy](plugins/astack/skills/podman-quadlet-deploy/)
  - 說「用 podman 建立一個 grafana」，AI 就照同一套規格產生 YAML、建置步驟與維運步驟。
  - 每個應用用自己的帳號執行，不使用 root，並由 systemd 在開機時自動啟動。
  - 也可以拿來檢查既有的 Podman 部署是否符合規格。

## 安裝

以下指令都在實機或 container 裡實際執行過，測試版本：Claude Code 2.1.346、Codex CLI 0.179.0、OpenCode 1.18.3、Antigravity CLI 1.6.1。

### Claude Code

在 Claude Code 裡執行：

```text
/plugin install astack --marketplace braveantony/agnet-skills
```

或在終端機執行：

```bash
claude plugin marketplace add braveantony/agnet-skills
claude plugin install astack@astack
```

- 開新的對話後，skill 以 `astack:` 開頭呼叫，例如 `/astack:writing-documentation`。
- 開場提醒：每次對話開始、恢復、清空或壓縮後，plugin 會自動提醒 Claude「寫文件前先載入 `astack:writing-documentation`；在主機上建置、改設定、驗證前先載入 `astack:recorded-runs`」，不用另外寫進 CLAUDE.md。要關閉時，啟動 Claude Code 前設定環境變數 `ASTACK_SESSION_HOOK=off`。
- 更新：

  ```bash
  claude plugin marketplace update astack
  claude plugin update astack@astack
  ```

### 其他工具共用：下載 repo

Codex CLI、OpenCode、Antigravity CLI 都從本機的 repo 副本安裝，先下載一次：

```bash
git clone https://github.com/braveantony/agnet-skills.git ~/.local/share/astack
```

更新時，先拉新版，再照各工具的「更新」做：

```bash
git -C ~/.local/share/astack pull
```

### Codex CLI

把 skill 連結到 `~/.agents/skills`：

```bash
mkdir -p ~/.agents/skills
ln -s ~/.local/share/astack/plugins/astack/skills/* ~/.agents/skills/
```

- 呼叫：輸入 `$writing-documentation`，或用 `/skills` 列出全部 skill。
- 更新：`git pull` 後就生效，連結不用重做。沒出現時重開 Codex。

### OpenCode

OpenCode 也讀 `~/.agents/skills`。已經照 Codex CLI 做過，就不用再做；沒有的話執行同樣的指令：

```bash
mkdir -p ~/.agents/skills
ln -s ~/.local/share/astack/plugins/astack/skills/* ~/.agents/skills/
```

- 確認：`opencode debug skill` 的輸出裡有 `writing-documentation`、`recorded-runs`、`setup`、`k8s-network-diagram` 與 `podman-quadlet-deploy`。
- 呼叫：OpenCode 依 skill 的說明自動載入。
- 更新：`git pull` 後重開 OpenCode。

### Antigravity CLI

把 repo 裡的 plugin 目錄安裝成 agy plugin：

```bash
agy plugin install ~/.local/share/astack/plugins/astack
agy plugin list
```

- `agy plugin list` 應顯示 `astack`。
- 呼叫：在 agy 裡用 `/skills` 列出 skill。
- 更新：`git pull` 後重新執行 `agy plugin install`。
- 不支援用 marketplace 安裝：agy 1.6.1 讀不懂這個 repo 的 `marketplace.json` 格式。

## 搭配 pstack

同時裝了 [pstack](https://github.com/michael-denyer/pstack-claude) 時，加裝兩份 playbook，讓 pstack 的 `poteto-mode` 把對應的工作交給 astack：

```bash
mkdir -p ~/.agents/playbooks
for p in writing-docs recorded-runs; do
  curl -fsSL -o ~/.agents/playbooks/$p.md \
    https://raw.githubusercontent.com/braveantony/agnet-skills/main/plugins/astack/playbooks/$p.md
done
```

- `writing-docs.md`：中文文件用 `astack:writing-documentation`；英文的 commit message、PR 描述，照 pstack 原本的規則用 `technical-writing` 加 `unslop`。
- `recorded-runs.md`：在主機上建置、改設定、驗證時，用 `astack:recorded-runs` 錄影存證，當作完成的證據。
- 要放實體檔案，不能用符號連結：Claude Code 找檔案時不會跟著符號連結，pstack 會讀不到這份 playbook。
- 更新：重新執行同一個 `curl` 指令。
- 沒裝 pstack 時不需要這一步。

## 準備工具：setup

astack 的其他 skill 會用到 asciinema、Node.js、Docusaurus、Playwright，版本全部定在 [`versions.env`](plugins/astack/skills/setup/versions.env)。第一次在一台主機上使用 astack、換主機，或工具找不到、版本不對時，先用 `setup` 檢查。

工具分兩類：

- **單一執行檔**：asciinema。下載官方執行檔到 `~/.local/bin`，核對 sha256。
- **整套工具**：Node.js、Docusaurus、Playwright。不裝在主機上，每次用暫時的 container 執行，主機只需要 podman 或 docker。

### 讓 Claude 處理

在 Claude Code 輸入：

```text
/astack:setup
```

Claude 會先檢查，把缺少的工具列出來，你同意後才安裝。開場提醒也會在新主機上自動叫用它。

### 自己執行

先進入 setup 的資料夾：

```bash
cd ~/.claude/plugins/cache/astack/astack/<版本>/skills/setup
```

- Claude Code 裝的 plugin 在上面這個位置，`<版本>` 例如 `0.6.0`。
- Codex CLI、OpenCode、agy 用 clone 下來的 repo：`~/.local/share/astack/plugins/astack/skills/setup`。

#### 1. 檢查工具

```bash
scripts/setup.sh check
```

只讀取，不改任何東西。每一行是一個工具，依序是狀態、名稱、版本、說明，全部可用時結束碼為 0。乾淨的 Rocky Linux 9 上的結果：

```text
狀態    工具      版本    說明
OK      bash      5.1.8   系統工具
OK      git       2.52.1  系統工具
OK      curl      7.76.1  系統工具
OK      ssh       9.9     系統工具
OK      sudo      1.9.17  系統工具
OK      python3   3.9.25  系統工具
缺少    asciinema -       定版 3.2.1，執行 setup.sh install
OK      PATH      -       包含 /home/user/.local/bin
缺少    引擎      -       需要 podman 或 docker
```

- `缺少` 或 `版本不符` 的 asciinema、PATH：執行下一步的 `install`。
- `缺少` 的系統工具或引擎：用套件管理員安裝，例如 `sudo dnf install podman`。setup 不安裝系統套件。
- `未下載` 的 image：不用處理，第一次使用時會自動下載，也可以先執行 `pull`。

#### 2. 安裝缺少的工具

```bash
scripts/setup.sh install
```

- 下載定版的 asciinema 到 `~/.local/bin`，sha256 不符就不安裝。
- PATH 上已經有定版的版本時，不論裝在哪裡都不重裝，可以重複執行。
- PATH 裡沒有 `~/.local/bin` 時，在 `~/.bashrc` 補一段，只補一次。RHEL、Rocky 的 `~/.bashrc` 預設已經有，這時不會改。

#### 3. 先下載 container image

```bash
scripts/setup.sh pull
```

- 下載 Node.js 與 Playwright 的 image，以 tag 加 digest 鎖定，每次拉到的內容相同。
- Playwright 的 image 解壓縮後約 3.6 GB，Node.js 約 250 MB。先下載可以避免第一次使用時等太久。

#### 4. 再檢查一次

```bash
scripts/setup.sh check
```

全部是 `OK` 就完成了。

### 連不到 GitHub 的主機

主機只連得到內部 registry，例如 Harbor 時，在可上網的主機把 asciinema 包成 image：

```bash
scripts/setup.sh install
mkdir -p /tmp/astack-tools
cp ~/.local/bin/asciinema /tmp/astack-tools/
podman build -f Containerfile.tools -t <registry>/astack-tools:3.2.1 /tmp/astack-tools
podman push <registry>/astack-tools:3.2.1
```

- `<registry>`：內部 registry 的位址與專案，例如 `harbor.example.internal/library`。
- tag 用 asciinema 的版本號。

到連不到 GitHub 的主機上，從這個 image 安裝：

```bash
export ASTACK_TOOLS_IMAGE=<registry>/astack-tools:3.2.1
scripts/setup.sh install
```

- 用暫時的 container 把執行檔複製出來，container 隨即刪除。
- 一樣核對 sha256，image 內容被換過也會被擋下。
- Node.js、Playwright 的 image 改從內部 registry 的 proxy cache 拉取。

### 其他指令

- `scripts/setup.sh engine`：印出偵測到的 container 引擎，依序找 `podman`、`docker`、`sudo docker`。其他 skill 用它決定怎麼執行 container。
- `scripts/check-pins.sh`：確認各 skill 寫到的工具版本都和 `versions.env` 相同，改版本後執行。

各版本定版的工具版本，列在每個 release note 最後的 `## Tool Versions`。

## 版本與 release

版本號採 `vX.Y.Z`，每個版本都有 GitHub Release，release note 照 [Cilium](https://github.com/cilium/cilium/releases) 的格式：

- `Summary of Changes` 底下依類別分段，沒有內容的類別不列：
  - **Major Changes**：使用方式會變的改動，例如新增或移除 skill、搬移檔案。
  - **Minor Changes**：新功能或規則調整，原本的用法不受影響。
  - **Bugfixes**：修正錯誤。
  - **CI Changes**：GitHub Actions 的改動。
  - **Misc Changes**：README 等說明文件。
- 最後一段 `## Tool Versions` 列出這一版定版的工具版本，image 附 digest，和 Cilium 的 `## Docker Manifests` 一樣。
- 每一項寫一句說明，結尾附上 commit 或 PR 與作者，例如 `(braveantony/agnet-skills@2998c5c, @braveantony)`。

發新版的步驟：

1. `plugins/astack/.claude-plugin/plugin.json` 與 `.claude-plugin/marketplace.json` 的 `version` 一起加一。
2. 新增 `releases/vX.Y.Z.md`，寫這一版的 release note。改了工具版本時，照 `setup` skill 的「更新定版」做。
3. 推到 `main`。GitHub Actions 會先確認兩個版本號相同、release note 存在，也確認各 skill 寫到的工具版本和 `versions.env` 一致，再建立 tag 與 GitHub Release。

已安裝的使用者執行 `claude plugin update astack@astack` 就會更新到新版。

## 結構

```text
.claude-plugin/marketplace.json            Claude Code 的 marketplace
plugins/astack/.claude-plugin/plugin.json  plugin 設定
plugins/astack/skills/<skill>/SKILL.md     skill 本體
plugins/astack/hooks/                      Claude Code 開場提醒（SessionStart hook）
plugins/astack/playbooks/                  搭配 pstack 的 playbook
releases/                                  各版本的 release note
.github/workflows/release.yml              推到 main 時建立 tag 與 GitHub Release
```
