# 網站結構

## Diátaxis

Diátaxis 依讀者的需要，把文件分成四類：

- **Tutorial（教學）**：帶初學者做一遍、學會。細節見 [tutorials.md](../diataxis/references/tutorials.md)。
- **How-to（操作指南）**：已經會基本操作的人，要完成某個目標。細節見 [how-to-guides.md](../diataxis/references/how-to-guides.md)。
- **Reference（參考）**：查詢用的規格與事實，例如連接埠、設定值。細節見 [reference.md](../diataxis/references/reference.md)。
- **Explanation（說明）**：為什麼這樣設計、背後的原理與取捨。細節見 [explanation.md](../diataxis/references/explanation.md)。

分不清時：

- tutorial 和 how-to 分不清 → [tutorials-how-to.md](../diataxis/references/tutorials-how-to.md)
- reference 和 explanation 分不清 → [reference-explanation.md](../diataxis/references/reference-explanation.md)
- 整理整個文件網站 → [how-to-use-diataxis.md](../diataxis/references/how-to-use-diataxis.md)
- 多個元件或多層結構 → [complex-hierarchies.md](../diataxis/references/complex-hierarchies.md)

**四類是檢查的角度，不是硬性規定。** 一頁以一種用途為主；混進另一種用途的長篇內容才拆出去。例如架構頁以說明為主，後面附一段規格速查是可以的。

## 怎麼改

- 先盤點現有頁面，判斷每頁的用途，再決定要不要拆。
- 一次只改一小塊，改完給使用者看，確認後再改下一塊。
- 不建立沒有內容的分類或空頁。

## 頁面的分工

- **原理說明另開頁**：長篇原理（含圖）放在獨立的「關於…」說明頁。操作步驟只留一行連結，不在步驟中間展開。
- **維運與疑難排解分頁**：維運是平常做事時看的，疑難排解是出錯時拿著錯誤訊息查的。疑難排解每則一個標題，標題寫症狀或錯誤訊息，讓右側目錄可以直接找到。
- **人工撰寫的頁面**：首頁、總覽頁、架構頁、維運頁、疑難排解頁要人工撰寫，不要直接把手冊原文貼上。

## 首頁

首頁是給第一次接觸的人看的：

- 開頭先說這是什麼、解決什麼問題，用白話寫，再附一個最簡單的使用範例。
- 「你想做什麼」：依讀者的目的提供入口，例如第一次建置、了解架構、日常維運、出問題、了解原理。
- 簡單介紹每個元件，連到各自的總覽頁。
- 不放文件怎麼製作、怎麼驗證這類資訊，最多在頁尾用一句帶過並附連結。
- 主機名稱、IP 這類細節放在各元件的總覽頁，不放首頁。

## 左側選單

- 最上層依用途分類，底下再分元件。例如：認識平台、建置、維運、疑難排解、驗證與檢查。
- 選單名稱用中文。最上層的總覽頁叫「平台總覽」這類名稱，避免和各元件的「總覽」重複。
- 選單名稱可以比頁面標題短：已經在元件分類底下，就不再重複元件名稱，也不放「附錄 X」。頁面標題維持原樣。
- 選單是手寫的時候，要有自動檢查，確認每一頁都有列進選單。

## SOP

- 「開始前準備」集中列出開工前要確認的事：主機、套件、帳號與 SSH、外部帳號、授權。
- 每一步都對應到文件的章節，用連結列出要做哪幾章，名稱和選單一致。
- 給主管看的內容（例如角色與責任）放在最後。
- 例外情況每則一個小標題，處理方式寫在底下。
