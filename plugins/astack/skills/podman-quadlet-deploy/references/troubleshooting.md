# 疑難排解

依症狀找對應的段落。

## 帳號沒有 subuid 或 subgid

用 `useradd -r` 建立、又沒加 `-F` 的帳號會這樣。用有 sudo 權限的帳號補上：

```bash
# 1. 看其他帳號用到哪個範圍
cat /etc/subuid

# 2. 加入沒有重疊的範圍
sudo usermod --add-subuids START-END APP

# 3. 群組也加入相同的範圍
sudo usermod --add-subgids START-END APP
```

再用執行帳號執行 `podman system migrate`。

## systemctl --user 顯示 Failed to connect to bus

- `XDG_RUNTIME_DIR` 或 `DBUS_SESSION_BUS_ADDRESS` 沒有設定，見 [build-steps.md](build-steps.md) 第三節。
- `/run/user/<UID>` 不存在：linger 沒有啟用。
- 不能用 `su` 或 `sudo -u` 切換帳號，用 `sudo -iu APP`。

## journalctl --user 顯示權限不足

改用 `systemctl --user status` 和 `podman logs`。不要為了看 log 把執行帳號加入系統群組。

## container 內 permission denied

依序確認：

1. **UID 寫錯邊。** 文件與 YAML 寫的 UID 是 container 內的編號，要透過 `podman unshare chown` 設定。直接在主機上 `chown` 同一個數字是錯的。
2. **擁有者不對。** `podman unshare ls -ln <目錄>` 要顯示執行 UID。
3. **寫到唯讀的位置。** log 出現 `Read-only file system` 時，替那個路徑加上 `emptyDir` 或 named volume，不要關閉唯讀根檔案系統。
4. **`emptyDir` 寫不進去。** `emptyDir` 沿用 image 裡同一個目錄的權限。那個目錄屬於 root、又不開放寫入時，改用 named volume，並照 [build-steps.md](build-steps.md) 第四節設定擁有者。
5. **剛還原過備份。** 最上層目錄的擁有者變成 root，見 [operations.md](operations.md) 的「正式還原」。

主機上看到的 UID 是「subuid 起點 + container 內 UID - 1」。例如起點 100000、container 內 UID 65534，主機上是 165533。

## 在 volume 內寫檔 permission denied

`podman exec APP-server 指令 > 檔案` 的寫檔動作是主機的 shell 做的，不是 container。改成在 container 內執行：

```bash
podman exec APP-server sh -c '指令 > 檔案'
```

唯讀掛載的 volume 只能用 `podman unshare` 在主機上修改。

## 開機後服務沒有啟動

1. `loginctl show-user APP -p Linger` 要顯示 `Linger=yes`。
2. `APP.kube` 要有 `[Install]` 與 `WantedBy=default.target`。
3. 執行 `/usr/libexec/podman/quadlet -dryrun -user`，看有沒有錯誤。

## 找不到 APP.service

- 改完 `.kube` 後沒有執行 `systemctl --user daemon-reload`。
- `.kube` 有錯誤時 Quadlet 不會產生服務，用上面的 `-dryrun` 檢查。
- `.kube` 不在執行帳號的 `~/.config/containers/systemd/`。

## 改了 ConfigMap 沒有生效

內容只在 Pod 建立時寫入。送重新載入訊號沒有用，要重啟服務。

## 名稱或埠已被使用

手動 `podman kube play` 啟動的 Pod 還在。執行 `podman kube down APP.yaml` 後，再啟動服務。

## 重啟太多次，服務不再啟動

出現 `start request repeated too quickly` 時，先從 `podman logs` 找出原因並修正，再執行：

```bash
systemctl --user reset-failed APP
```

## podman kube play 的限制

- `runAsNonRoot` 不支援，用 `runAsUser` 指定。
- `readinessProbe`、`startupProbe` 不支援，只能用 `livenessProbe`。
- 不要使用 `UserNS=auto`：UID 的對應會改變，之前設定的 volume 擁有者會失效。

## RHEL 9 套件

- 沒有 `machinectl` 時，用 `sudo -iu APP` 切換帳號。
- 內建的是 `curl-minimal`，安裝清單裡不要加 `curl`，會衝突。
