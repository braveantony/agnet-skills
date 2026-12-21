# astack

Claude Code plugin。安裝後，skill 以 `astack:` 開頭呼叫，例如 `/astack:writing-documentation`。

## 安裝

在 Claude Code 裡執行：

```text
/plugin install astack --marketplace braveantony/agnet-skills
```

或在終端機執行：

```bash
claude plugin marketplace add braveantony/agnet-skills
claude plugin install astack@astack
```

更新：

```bash
claude plugin marketplace update astack
claude plugin update astack@astack
```

## Skills

| Skill | 呼叫方式 | 用途 |
|---|---|---|
| [writing-documentation](plugins/astack/skills/writing-documentation/) | `/astack:writing-documentation` | 產出文件時的固定規範，以漸進式披露組織：SKILL.md 只放每次都要遵守的規則與索引，細節依工作讀 `references/`（手冊格式、驗證與存證、網頁截圖、架構圖、網站結構、GitHub Pages + Docusaurus 網站設定、發布）。網站結構採 Diátaxis，原文收在 `diataxis/`（來自 joshuadavidthomas/agent-skills，MIT） |
| [k8s-network-diagram](plugins/astack/skills/k8s-network-diagram/) | `/astack:k8s-network-diagram` | 畫 K8s 網路／封包路徑圖，節點、Pod、網卡、IP 依實際環境動態帶入。兩種風格：平面圖（One Light SVG＋步驟欄）、3D 互動頁（可旋轉、封包動畫、逐步播放，標籤自動避讓不擋圖） |

## 結構

```text
.claude-plugin/marketplace.json     marketplace：astack
plugins/astack/.claude-plugin/plugin.json
plugins/astack/skills/<skill>/SKILL.md
```
