---
name: setup
description: 檢查並安裝 astack 其他 skill 需要的工具，所有版本以 versions.env 定版。第一次在一台主機上使用 astack、換主機、工具執行失敗或版本不對時使用。
---

# 準備工具

astack 的其他 skill 需要的工具，版本都定在 [versions.env](versions.env)，不要改用其他版本。工具分兩類：

- **單一執行檔**：例如 asciinema。官方提供包含所有東西的執行檔，放進 `~/.local/bin` 就能用。
- **整套工具**：例如 Node.js、Docusaurus、Playwright。依賴太多，不裝在主機上，每次用暫時的 container 執行，做完就刪。只要主機有 podman 或 docker。

## 步驟

1. 檢查。只讀取，不改任何東西：

   ```bash
   <skill>/scripts/setup.sh check
   ```

   `<skill>` 是這個 skill 的資料夾。每一行是一個工具：狀態、名稱、版本、說明。全部可用時結束碼為 0。

2. 有缺少或版本不符時，先把要做的事列給使用者，同意後再安裝。安裝會動到使用者的家目錄：

   ```bash
   <skill>/scripts/setup.sh install
   ```

   - 下載定版的 asciinema 到 `~/.local/bin`，核對 sha256，不符就不安裝。
   - PATH 裡沒有 `~/.local/bin` 時，在 `~/.bashrc` 補一段，重複執行也只補一次。多數發行版預設已經有，這時不會改 `~/.bashrc`。
   - 系統工具（bash、git、curl、ssh、sudo、python3、podman 或 docker）只檢查不安裝，缺少時請使用者用套件管理員安裝。

3. 需要時先下載 container image，避免第一次用的時候等太久：

   ```bash
   <skill>/scripts/setup.sh pull
   ```

4. 再跑一次 `check`，確認全部是 OK，把結果回報給使用者。

## 其他 skill 怎麼用

- 讀定版的版本：`. <skill>/versions.env`，例如 `$PLAYWRIGHT_IMAGE`、`$NODE_IMAGE`。
- 取得 container 引擎：`E=$(<skill>/scripts/setup.sh engine)`，依序找 podman、docker、`sudo docker`。
- image 以 tag 加 digest 鎖定，拉到的內容每次都相同。

## 連不到 GitHub 的主機

主機只連得到內部 registry（例如 Harbor）時，先在可上網的主機把執行檔包成 image：

```bash
<skill>/scripts/setup.sh install
mkdir -p /tmp/astack-tools && cp ~/.local/bin/asciinema /tmp/astack-tools/
podman build -f <skill>/Containerfile.tools -t <registry>/astack-tools:3.2.1 /tmp/astack-tools
podman push <registry>/astack-tools:3.2.1
```

- tag 用 asciinema 的版本號。
- 推到 registry 後，可以刪掉 `/tmp/astack-tools`。

在連不到 GitHub 的主機上，從這個 image 安裝：

```bash
ASTACK_TOOLS_IMAGE=<registry>/astack-tools:3.2.1 <skill>/scripts/setup.sh install
```

- 用暫時的 container 把執行檔複製出來，container 隨即刪除。
- 一樣核對 sha256，image 被換過也會被擋下。
- 第二類工具的 image，改從內部 registry 的 proxy cache 拉取。

## 更新定版

1. 查每個工具官網或 GitHub 的最新版：
   - asciinema：https://github.com/asciinema/asciinema/releases ，sha256 用 release 頁面每個檔案的 digest。
   - Node.js：https://nodejs.org/dist/index.json 的最新 LTS。
   - Playwright：https://github.com/microsoft/playwright/releases ，image 與 npm 套件版本必須相同。
   - Docusaurus：https://github.com/facebook/docusaurus/releases 。
2. 改 `versions.env`，image 的 digest 從 registry 取得。
3. 跑 `scripts/check-pins.sh`，其他 skill 裡寫到的版本必須全部一致。
4. 用新版本實際跑一次各 skill 會用到的工作，例如建置網站、截圖、錄影。
5. 在 release note 的 `## Tool Versions` 列出每個工具的版本。
