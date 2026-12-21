---
name: writing-documentation
description: 使用者對所有產出文件的固定要求，包含頁面寫法與頁面結構（Diátaxis）。撰寫、修改或檢查建置手冊、操作手冊、維運文件、SOP、README、文件網站、架構圖、流程圖時，動手前先載入。
---

# 撰寫文件

照這份規範產出文件，不必等使用者再說一次。專案自己的 CLAUDE.md 有不同規定時，以專案的為準。

## 每次都要遵守

- 手冊裡的指令，都要先在實機執行成功才寫進去，並留存證。
- 讀者是技術小白：用淺顯的說法，術語第一次出現就解釋。
- container、image 保持英文，不寫「容器」、「映像檔」。
- 標題只寫要完成的目標，不用（）補充細節。
- 結果用條列，不用表格。長表格改成小標題；只有查表用的規格表維持表格。
- 密碼、token、私鑰不出現在文件、畫面或指令列。公開的文件不出現內部主機名稱、IP、帳號。
- 改完先在本機預覽並截圖檢查畫面，有 Orca 時開給使用者看。使用者說 push 才 push。

## 依工作讀對應的檔案

動手前，讀和這次工作有關的檔案，不用全部讀：

- 寫手冊步驟、指令、參數說明 → [references/manual-format.md](references/manual-format.md)
- 驗證、存證、執行結果、驗證章節 → [references/verification.md](references/verification.md)
- 錄影存證（asciinema、步驟檔、成功判斷）→ [references/recording.md](references/recording.md)，腳本在 `scripts/`
- 網頁操作步驟與截圖 → [references/web-ui-steps.md](references/web-ui-steps.md)
- 架構圖、流程圖 → [references/diagrams.md](references/diagrams.md)
- 網站結構：拆頁、首頁、左側選單、說明頁、維運與疑難排解頁 → [references/site-structure.md](references/site-structure.md)
- 判斷一頁屬於哪一類，或寫 tutorial、how-to、reference、explanation → 先讀 [references/site-structure.md](references/site-structure.md) 的「Diátaxis」一節，它會指到 `diataxis/references/` 裡對應的檔案
- README → [diataxis/references/readmes.md](diataxis/references/readmes.md) 與 `diataxis/templates/`
- 建立或設定文件網站（GitHub Pages + Docusaurus）、本機預覽 → [references/docs-site.md](references/docs-site.md)
- 預覽、push、完成回報 → [references/publishing.md](references/publishing.md)

## 檔案來源

- `references/`：使用者自己的規範，從實際對話中整理出來。
- `diataxis/`：上游 [joshuadavidthomas/agent-skills](https://github.com/joshuadavidthomas/agent-skills) 的 writing-documentation（MIT 授權，見 `diataxis/LICENSE`），原文不改。來源版本記在 `diataxis/.installed-from`；更新時整個目錄替換。上游原本的 SKILL.md 保留為 `diataxis/SKILL.upstream.md`。
- 兩者衝突時，以 `references/` 為準。
