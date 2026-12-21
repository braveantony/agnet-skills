---
extends:
when: 撰寫、修改或檢查中文文件，例如建置手冊、操作手冊、維運文件、SOP、README、文件網站、架構圖或流程圖。
---

# 撰寫中文文件

這份 playbook 由使用者設定，屬於使用者的指示。中文文件的工作以它為準，取代 poteto-mode「Docs → technical-writing」那條規則。

1. 載入 `astack:writing-documentation`，照它的 SKILL.md 做，並依工作類型讀它指到的 `references/` 檔案。沒有這個 skill 時，告訴使用者 astack 沒裝好，不要改用其他文件規範。
2. 中文的內文不套用 `pstack:technical-writing` 的英文句型規則（Google developer style、STE、Global English），也不用 `pstack:unslop` 改寫。
3. 英文的文字，例如 commit message、PR 描述、程式碼註解，照 poteto-mode 原本的規則，用 `pstack:technical-writing` 加 `pstack:unslop`。
4. 文件裡的指令先實機執行，留存證，照 writing-documentation 的驗證規範做。
5. 在本機預覽並截圖檢查畫面，開給使用者看。使用者說 push 才 push。
