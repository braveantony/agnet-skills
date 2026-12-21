# 錄影存證

手冊裡的每個指令，都要有一份實際執行的錄影當證據。用 asciinema 錄影，再轉成 txt，讓人不用播放也能閱讀與搜尋。

## 工具

- [scripts/rec.sh](../scripts/rec.sh)：錄一個步驟檔，產生 `.cast` 與 `.txt`，並判斷成功或失敗。
- [scripts/retxt.sh](../scripts/retxt.sh)：轉檔失敗時，從既有的 `.cast` 重新產生 `.txt`，錄影本身不動。
- 需要 asciinema 3 以上。

把兩個腳本複製到專案的 `tools/`，存證和手冊放在同一個 repo。

## 步驟檔

- 一個步驟一個檔案，檔名用編號加目的，例如 `05-install-harbor.sh`。
- 開頭兩行標明在哪裡執行：

  ```bash
  #@ host: local
  #@ user: root
  ```

  - `host`：寫 `local` 代表本機；其他值以 ssh 連過去，要先設好 SSH 金鑰。
  - `user`：寫 `root` 用 sudo；其他帳號用 `sudo -iu`；和目前帳號相同時直接執行。
- 檢查結果的地方寫成 `條件 && echo "PASS: 說明"`，每個 PASS 都會被核對。
- 手冊上的指令就是步驟檔的內容，兩者必須一致。手冊由步驟檔產生，或有工具比對兩者相同。

## 錄影

```bash
export RUN_ID=$(date -u +%Y%m%dT%H%M%SZ)
tools/rec.sh <元件> <步驟檔>
```

- `RUN_ID`：每次完整驗證用一個新的 UTC 時間，同一次驗證的所有步驟共用。
- 存證位置：`<元件>/evidence/<RUN_ID>/<步驟>.cast` 與同名的 `.txt`。
- 每份 txt 開頭記錄元件、步驟、主機、帳號、RUN_ID、第幾次嘗試；結尾記錄 `exit=` 結束碼。
- 錄影內容不能出現密碼、token、私鑰。機密從檔案或 secret 讀進來，不要寫在步驟檔或印在畫面上。

## 判斷成功

`rec.sh` 的結束碼：

- `0`：成功。
- 步驟本身的結束碼：某個指令失敗。
- `99`：沒有執行到最後一行，例如腳本中途被吃掉或提早 `exit`。腳本最後會自動加一行完成標記 `: __STEP_COMPLETE__`，錄影裡找不到它就算失敗。
- `98`：有 PASS 判斷沒通過。`條件 && echo PASS` 在條件不成立時，bash 不會中止，所以 `rec.sh` 會比對步驟檔裡 `echo "PASS` 的數量，和錄影裡印出的 `PASS` 行數，少了就算失敗。

## 重跑與保留

- 同一個 `RUN_ID` 重跑同一步驟，存成 `-a2`、`-a3`…，絕不覆蓋舊的存證。
- 失敗的紀錄全部保留，在 README 寫明哪幾次失敗、原因、在第幾次通過。
- 從頭到尾重新驗證時，用新的 `RUN_ID`。

## 用在文件上

- 網站上的「執行結果」取自最新一次全部通過的錄影，只放輸出，不放指令，見 [verification.md](verification.md)。
- README 寫明怎麼播放：`asciinema play <元件>/evidence/<RUN_ID>/<步驟>.cast`。

## 網頁步驟

網頁操作沒辦法用 asciinema 錄。改用無頭瀏覽器（例如 Playwright）照手冊步驟實際點選並截圖，截圖規則見 [web-ui-steps.md](web-ui-steps.md)。同一章混合網頁和指令時，指令部分照常用 `rec.sh` 錄影。
