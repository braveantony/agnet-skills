# 機敏資料

包含密碼、token、私鑰、憑證。預設以檔案提供，應用程式只支援環境變數時才用第二種做法。

## 以檔案提供

用執行帳號操作。

```bash
# 1. 建立專用的 volume
podman volume create APP-secrets

# 2. 設定目錄位置
D=~/.local/share/containers/storage/volumes/APP-secrets/_data

# 3. 建立密碼檔，在編輯器裡輸入內容
podman unshare vi $D/password

# 4. 檔案只允許擁有者讀取
podman unshare chmod 0400 $D/password

# 5. 目錄只允許擁有者進入
podman unshare chmod 0700 $D

# 6. 擁有者改成 container 內的執行 UID
podman unshare chown -R RUN_UID:RUN_GID $D

# 7. 確認權限是 -r--------
podman unshare ls -ln $D
```

- 用編輯器輸入，內容不會留在 shell history。
- `vi` 會在檔案最後加一個換行。應用程式會把換行當成密碼的一部分時，在 `vi` 裡先執行 `:set binary noeol` 再存檔。
- Pod YAML 以 `persistentVolumeClaim` 掛載 `APP-secrets`，並設定 `readOnly: true`。
- 應用程式的設定檔只寫檔案路徑，例如 `/run/app-secrets/password`。

更換內容：重做第 3 步，再重啟服務。

## 以環境變數提供

只有應用程式不支援讀檔時才用，並在維運步驟註明原因。

```bash
# 1. 之後建立的檔案只有自己能讀
umask 077

# 2. 在記憶體目錄建立 Secret 檔案
vi $XDG_RUNTIME_DIR/secret.yaml
```

```yaml
apiVersion: v1
kind: Secret
metadata:
  name: APP-env
stringData:
  password: 在這裡輸入密碼
```

```bash
# 3. 建立 Podman secret
podman kube play $XDG_RUNTIME_DIR/secret.yaml

# 4. 立刻刪除檔案
rm $XDG_RUNTIME_DIR/secret.yaml

# 5. 確認 secret 已建立
podman secret ls
```

在 Pod YAML 的 container 底下引用：

```yaml
      env:
        - name: APP_PASSWORD
          valueFrom:
            secretKeyRef:
              name: APP-env
              key: password
```

- 不能用 `podman secret create` 直接建立純文字的 secret，`secretKeyRef` 讀不到，內容必須是 Kubernetes Secret 的格式。
- 環境變數的內容可以用 `podman inspect` 或 `podman exec` 看到，所以能用檔案就不要用環境變數。
