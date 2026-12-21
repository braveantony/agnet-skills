# 文件網站：GitHub Pages + Docusaurus

建立或調整文件網站時讀這份。以下做法都在實際網站上用過，以 GitHub Actions 部署到 GitHub Pages。Docusaurus、Node.js、Playwright 的版本照 `astack:setup` 的 `versions.env`，文中的 `<astack>` 是 astack plugin 的資料夾。

## 專案結構

```text
docs/                    頁面（Markdown）
sidebars.js              左側選單（手寫）
docusaurus.config.js     網站設定
src/css/custom.css       樣式
src/clientModules/mermaidZoom.js   圖與截圖點擊放大
static/.nojekyll         讓 GitHub Pages 不經 Jekyll 處理
.github/workflows/deploy.yml       部署
```

## 套件

```bash
npm install @docusaurus/core@3.10.2 @docusaurus/preset-classic@3.10.2 \
  @docusaurus/theme-mermaid@3.10.2 @mdx-js/react clsx prism-react-renderer react react-dom
```

## docusaurus.config.js 重點

```js
module.exports = {
  title: '<網站名稱>',
  url: 'https://<帳號>.github.io',
  baseUrl: '/<repo 名稱>/',
  trailingSlash: false,
  onBrokenLinks: 'throw',
  markdown: {mermaid: true, format: 'detect', hooks: {onBrokenMarkdownLinks: 'throw'}},
  themes: ['@docusaurus/theme-mermaid'],
  clientModules: [require.resolve('./src/clientModules/mermaidZoom.js')],
  i18n: {defaultLocale: 'zh-Hant', locales: ['zh-Hant']},
  presets: [['classic', {
    docs: {routeBasePath: '/', sidebarPath: require.resolve('./sidebars.js')},
    blog: false,
    theme: {customCss: require.resolve('./src/css/custom.css')},
  }]],
  themeConfig: {
    mermaid: {
      theme: {light: 'neutral', dark: 'dark'},
      options: {themeVariables: {fontSize: '18px'},
        flowchart: {useMaxWidth: true, nodeSpacing: 40, rankSpacing: 50, wrappingWidth: 400}},
    },
  },
};
```

- `onBrokenLinks`、`onBrokenMarkdownLinks` 設成 `throw`：連結斷掉時建置直接失敗，不會發布壞掉的連結。
- `routeBasePath: '/'`：文件就是網站本身，首頁是 `docs/` 裡 front matter 寫 `slug: /` 的那一頁。
- `blog: false`：不需要部落格。
- 字型放大到 18px，圖上的字才看得清楚。

## 圖與截圖點擊放大

`src/clientModules/mermaidZoom.js`：

```js
const CONTAINER = '.docusaurus-mermaid-container';

function close() {
  document.querySelectorAll('.mermaid-overlay').forEach((el) => el.remove());
  document.body.classList.remove('mermaid-zoom-open');
}

function show(node) {
  const overlay = document.createElement('div');
  overlay.className = 'mermaid-overlay';
  overlay.setAttribute('role', 'dialog');
  overlay.setAttribute('aria-label', '放大檢視（點一下或按 Esc 關閉）');
  overlay.appendChild(node);
  document.body.appendChild(overlay);
  document.body.classList.add('mermaid-zoom-open');
}

if (typeof window !== 'undefined') {
  document.addEventListener('click', (e) => {
    if (e.target.closest('.mermaid-overlay')) return close();
    const container = e.target.closest(CONTAINER);
    const svg = container && container.querySelector('svg');
    if (svg) {
      const clone = svg.cloneNode(true);
      ['style', 'width', 'height'].forEach((a) => clone.removeAttribute(a));
      return show(clone);
    }
    const img = e.target.closest('.markdown img');
    if (img) {
      const clone = img.cloneNode(true);
      clone.removeAttribute('style');
      clone.className = 'zoomed-shot';
      show(clone);
    }
  });
  document.addEventListener('keydown', (e) => { if (e.key === 'Escape') close(); });
}

export function onRouteDidUpdate() { close(); }
```

## 樣式

`src/css/custom.css`：

```css
/* 標題大小依層級遞減，避免子標題比上層大 */
.markdown h2 { font-size: 1.25rem; }
.markdown h3 { font-size: 1.125rem; }
.markdown h4 { font-size: 1.05rem; }
.markdown h5 { font-size: 1rem; }

/* Mermaid 圖撐滿內容寬度，點一下全螢幕放大 */
.docusaurus-mermaid-container { cursor: zoom-in; text-align: center; }
.docusaurus-mermaid-container svg { width: 100% !important; max-width: 100% !important; height: auto; max-height: 560px; }
.mermaid-overlay {
  position: fixed; inset: 0; z-index: 10000; overflow: auto; cursor: zoom-out;
  padding: 2rem; background: var(--ifm-background-surface-color, #fff); text-align: center;
}
.mermaid-overlay svg { width: min(96vw, 1400px); height: auto; max-width: none; }
body.mermaid-zoom-open { overflow: hidden; }

/* 截圖加框線，點一下原尺寸檢視 */
.markdown img { cursor: zoom-in; border: 1px solid var(--ifm-color-emphasis-300); border-radius: 4px; width: 100%; max-height: 720px; object-fit: cover; object-position: top; }
.mermaid-overlay img.zoomed-shot { max-width: 100%; height: auto; border: 0; }

/* 執行結果（```output）自動換行，長的錯誤訊息不用往右捲 */
.language-output code { white-space: pre-wrap !important; overflow-wrap: anywhere; }
```

執行結果的區塊用 ```` ```output ```` 標記，見 [verification.md](verification.md)。

## 左側選單

- 選單手寫在 `sidebars.js`，結構見 [site-structure.md](site-structure.md)。
- 選單名稱比頁面標題短時，用 `{type: 'doc', id, label}`；元件分類點下去進總覽頁時，用 `link: {type: 'doc', id: '<元件>/overview'}`。
- 手寫選單一定要有檢查：產生或建置前，列出 `docs/` 下每一頁的 id（目錄加檔名，去掉開頭的編號），確認每個 id 都出現在 `sidebars.js`，少了就讓流程失敗並列出漏掉的頁面。

## 部署

1. repo 的 Settings → Pages → Source 選 **GitHub Actions**。
2. Settings → Secrets and variables → Actions → Variables，新增 `LEAK_PATTERN`：不能出現在公開網站上的字串，例如內部網域、內部網段、帳號名稱，用 `|` 分隔。這個值只放在 repo 設定，不寫進檔案。
3. `.github/workflows/deploy.yml`：

```yaml
name: Deploy to GitHub Pages
on:
  push:
    branches: [main]
  workflow_dispatch:
permissions:
  contents: read
  pages: write
  id-token: write
concurrency:
  group: pages
  cancel-in-progress: true
jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 26.15.1
          cache: npm
      - run: npm ci
      - name: 確認沒有內部識別資訊
        env:
          LEAK_PATTERN: ${{ vars.LEAK_PATTERN }}
        run: test -n "$LEAK_PATTERN" && ! grep -rEi "$LEAK_PATTERN" docs
      - run: npm run build
      - uses: actions/upload-pages-artifact@v3
        with:
          path: build
  deploy:
    needs: build
    runs-on: ubuntu-latest
    environment:
      name: github-pages
      url: ${{ steps.deployment.outputs.page_url }}
    steps:
      - id: deployment
        uses: actions/deploy-pages@v4
```

- 只有 push 到 main 才部署。試改分支不會上線。
- `LEAK_PATTERN` 沒設定時，檢查會失敗，避免在沒檢查的情況下發布。

## 本機預覽

不用在主機上裝 Node，用 container 建置，再用簡單的 HTTP 伺服器預覽：

```bash
. <astack>/skills/setup/versions.env   # 定版的 NODE_IMAGE
E=$(<astack>/skills/setup/scripts/setup.sh engine)   # podman、docker 或 sudo docker
$E run --rm -v "$PWD":/app:Z -w /app "$NODE_IMAGE" sh -c 'npm ci && npm run build'
mkdir -p <預覽目錄> && rm -rf <預覽目錄>/<repo 名稱> && cp -r build <預覽目錄>/<repo 名稱>
python3 -m http.server <埠號> --bind 127.0.0.1 --directory <預覽目錄>
```

- 預覽網址是 `http://127.0.0.1:<埠號>/<repo 名稱>/`，路徑要和 `baseUrl` 一致。
- 正式版和試改版用不同的埠號，例如 8099 和 8098，避免看錯版本。
- 有 Orca 時用 `orca tab create --url <網址> --focus` 開給使用者看。

## 建置後檢查

- 建置成功（連結斷掉會直接失敗）。
- `docs/` 與 `build/` 用 `LEAK_PATTERN` 掃一次，0 筆。
- 用 Playwright 開改過的頁面截圖檢查：
  - Mermaid 圖的數量正確（`.docusaurus-mermaid-container svg`），頁面上沒有 `Syntax error`。
  - 線和字沒有重疊，見 [diagrams.md](diagrams.md)。
- push 後等 GitHub Actions 部署完，抽查改過的頁面回 200、內容是新版、沒有內部名稱。
