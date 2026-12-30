# 服務互連與對外開放

服務埠預設只綁 `127.0.0.1`。只有下面兩種情況才改。

## 同主機的其他服務要連線

每個服務用不同帳號，各有自己的網路空間。container 裡的 `127.0.0.1` 是 container 自己，不是主機，所以連不到只綁 `127.0.0.1` 的服務。

**被連線的服務：**

1. 啟用應用程式的身分驗證。
2. Pod YAML 的 `hostIP` 改成主機的指定 IP，不可以用 `0.0.0.0`。
3. 重啟服務。
4. 不要在防火牆開放這個埠。其他主機也要連線時，才照下一節開放給指定的來源。

**要連線的服務：**

- 位址寫 `host.containers.internal:PORT`，不要寫主機 IP。Podman 5 預設的網路工具 pasta 會讓 container 使用和主機相同的 IP，寫主機 IP 會連到 container 自己。

**驗收，兩項都要做：**

- 從要連線的 container 內連得到。container 裡沒有 `curl` 時，改看應用程式自己的連線狀態。
- 從另一台主機連不到。

`host.containers.internal` 會連到主機的哪個位址，和 Podman 版本、主機網卡數量有關。沒在目標主機測過之前，列入「未驗證事項」。

不要為了省事改用 `--map-host-loopback`：它會讓 container 連得到主機 `127.0.0.1` 上的所有服務。

## 對外開放

1. 一定要啟用身分驗證。
2. 經過不受信任的網路時，再加上 TLS。
3. `hostIP` 改成要對外的主機 IP。
4. 防火牆只開放給需要的來源。用有 sudo 權限的帳號執行：

   ```bash
   # 1. 編輯規則檔
   vi /tmp/rule

   # 2. 加入規則
   sudo firewall-cmd --permanent --add-rich-rule="$(cat /tmp/rule)"

   # 3. 套用
   sudo firewall-cmd --reload

   # 4. 確認規則
   sudo firewall-cmd --list-rich-rules
   ```

   規則檔的內容是一行：

   ```text
   rule family="ipv4" source address="SOURCE_CIDR" port port="PORT" protocol="tcp" accept
   ```

5. 從允許的來源測試連得到，從不允許的來源測試連不到。

需要主機埠 80 或 443 時，由主機上的反向代理轉送，不要降低 rootless 的埠號限制。
