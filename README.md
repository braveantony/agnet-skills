# skills

Claude skills。每個資料夾是一個 skill。

| Skill | 用途 |
|---|---|
| [k8s-network-diagram](k8s-network-diagram/) | 畫 K8s 網路／封包路徑圖，節點、Pod、網卡、IP 依實際環境動態帶入。兩種風格：平面圖（One Light SVG＋步驟欄）、3D 互動頁（可旋轉、封包動畫、逐步播放，標籤自動避讓不擋圖） |
| [tech-doc-review](tech-doc-review/) | 用多個獨立 subagent 從不同面向審核一整套技術文件（事實與一致性、用語與自創詞、易讀性、角色走查、指令安全與可重跑、術語表與提示），彙整成可逐項討論的清單，記錄擁有者的決定、排定實測與修改 |
| [writing-documentation](writing-documentation/) | 產出文件時的固定規範，取代原本的 doc-standards，以漸進式披露組織：SKILL.md 只放每次都要遵守的規則與索引，細節依工作讀 `references/`（手冊格式、驗證與存證、網頁截圖、架構圖、網站結構、發布）。網站結構採 Diátaxis，原文收在 `diataxis/`（來自 joshuadavidthomas/agent-skills，MIT） |
