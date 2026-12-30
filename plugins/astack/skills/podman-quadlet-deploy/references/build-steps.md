# 建置步驟

`APP` 是應用名稱，同時是帳號、Pod、服務的名稱。其他大寫字換成填寫表的值。

檔案都放在執行帳號的 `~/.config/containers/systemd/`：

- `APP.yaml`：Pod 定義
- `APP-configmap.yaml`：主設定檔
- `APP.kube`：podlet 產生的 Quadlet 單元

## 一、準備主機

用有 sudo 權限的帳號執行。

```bash
# 1. 安裝 Podman 與 SELinux 政策
sudo dnf install podman container-selinux

# 2. 建立執行帳號
sudo useradd -m -s /bin/bash APP

# 3. 確認有 subuid 範圍，最後一欄至少 65536
grep APP /etc/subuid

# 4. 確認有 subgid 範圍，最後一欄至少 65536
grep APP /etc/subgid

# 5. 讓執行帳號的服務在開機時啟動
sudo loginctl enable-linger APP
```

- 第 2 步顯示帳號已存在時，不要重建，確認它符合規格第一章的條件。
- 第 3、4 步沒有輸出，就不能往下做，見 [troubleshooting.md](troubleshooting.md)。

## 二、安裝 podlet

每台主機只要做一次，所有執行帳號共用。

```bash
# 1. 進入暫存目錄
cd /tmp

# 2. 設定下載位址
U=https://github.com/containers/podlet/releases/download/v0.3.2

# 3. 設定檔名
F=podlet-x86_64-unknown-linux-gnu.tar.xz

# 4. 下載 podlet
curl -LO $U/$F

# 5. 下載檢查碼
curl -LO $U/$F.sha256

# 6. 核對檢查碼，要顯示 OK
sha256sum -c $F.sha256

# 7. 解壓縮
tar -xf $F

# 8. 安裝到所有帳號都能用的位置
sudo install podlet-x86_64-unknown-linux-gnu/podlet /usr/local/bin/

# 9. 確認版本
podlet --version
```

- 第 6 步可能另外出現格式警告，只要有 `OK` 就是通過。

## 三、設定執行帳號

```bash
# 1. 切換到執行帳號
sudo -iu APP

# 2. 編輯登入設定
vi ~/.bashrc
```

在檔案最後加上這兩行，`systemctl --user` 才找得到 systemd：

```bash
export XDG_RUNTIME_DIR=/run/user/$(id -u)
export DBUS_SESSION_BUS_ADDRESS=unix:path=$XDG_RUNTIME_DIR/bus
```

```bash
# 3. 載入設定
source ~/.bashrc

# 4. 確認能連到 systemd，不能出現 Failed to connect
systemctl --user is-system-running

# 5. 建立 Quadlet 目錄
mkdir -p ~/.config/containers/systemd
```

之後的步驟都用執行帳號。

## 四、準備 image 與 volume

```bash
# 1. 下載 image
podman pull IMAGE:TAG

# 2. 建立資料 volume
podman volume create APP-data

# 3. 設定 volume 的上層目錄
V=~/.local/share/containers/storage/volumes

# 4. 把擁有者改成 container 內的執行 UID
podman unshare chown RUN_UID:RUN_GID $V/APP-data/_data

# 5. 確認擁有者，要顯示 RUN_UID 與 RUN_GID
podman unshare ls -ldn $V/APP-data/_data
```

- 有機敏資料時，接著照 [secrets.md](secrets.md) 建立 `APP-secrets`。
- 有經常變動的設定時，用同樣的方式建立 `APP-dynamic`，並在 Pod YAML 以唯讀掛載。

## 五、建立 YAML

```bash
# 1. 進入 Quadlet 目錄
cd ~/.config/containers/systemd

# 2. 建立主設定檔
vi APP-configmap.yaml

# 3. 建立 Pod 定義
vi APP.yaml
```

- 內容從 `assets/configmap.yaml` 與 `assets/pod.yaml` 改寫，刪掉用不到的段落。

## 六、手動啟動一次

先確認 YAML 能用，再交給 systemd。

```bash
# 1. 啟動 Pod
podman kube play --configmap APP-configmap.yaml APP.yaml

# 2. 查看狀態，STATUS 要是 Up
podman ps

# 3. 查看應用程式 log，不能有錯誤
podman logs APP-server

# 4. 停止並移除 Pod，named volume 會保留
podman kube down APP.yaml
```

- 不能省略第 4 步，否則服務啟動時會和它搶同一個名稱與埠。

## 七、交給 systemd

```bash
# 1. 產生 APP.kube
podlet -f . -i podman kube play --configmap APP-configmap.yaml APP.yaml

# 2. 檢查內容
cat APP.kube

# 3. 檢查 Quadlet 能不能轉換，不能有錯誤
/usr/libexec/podman/quadlet -dryrun -user

# 4. 讓 systemd 讀取新的單元
systemctl --user daemon-reload

# 5. 啟動服務
systemctl --user start APP
```

- 第 2 步要看到 `Yaml=APP.yaml`、`ConfigMap=APP-configmap.yaml`、`WantedBy=default.target`。
- 不要執行 `systemctl --user enable`，Quadlet 的單元不支援。開機啟動由 `WantedBy=` 設定。
- `APP.kube` 只是指向兩個 YAML。之後改 YAML 不用重跑 podlet。

## 八、驗收

```bash
# 1. 服務是 active
systemctl --user status APP --no-pager

# 2. container 內的 UID 不是 0，HUSER 在 subuid 範圍內
podman top APP-server user huser

# 3. 根檔案系統唯讀，要顯示 true
podman inspect -f '{{.HostConfig.ReadonlyRootfs}}' APP-server

# 4. 確認服務埠綁定的位址
ss -ltn

# 5. 測試應用程式的健康檢查網址
curl http://127.0.0.1:PORT/HEALTH_PATH
```

- 服務剛啟動時，第 5 步可能連不到，等幾秒再試。
- 最後重開機一次。不要手動啟動服務，切換到執行帳號後，第 1 步仍然是 active 才算完成。
