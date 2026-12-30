# 維運步驟

除非另外註明，都用執行帳號操作（`sudo -iu APP`）。只挑這個應用用得到的段落。

## 查看狀態與 log

```bash
# 1. 查看服務狀態
systemctl --user status APP --no-pager

# 2. 查看最近的應用程式 log
podman logs --tail 50 APP-server
```

## 修改主設定檔、啟動參數或 Pod 定義

ConfigMap 的內容只在 Pod 建立時寫入，修改後一定要重啟。

```bash
# 1. 進入 Quadlet 目錄
cd ~/.config/containers/systemd

# 2. 備份原本的檔案
cp APP-configmap.yaml ~/APP-configmap.bak

# 3. 修改主設定檔；改 Pod 定義時換成 APP.yaml
vi APP-configmap.yaml

# 4. 重啟服務
systemctl --user restart APP

# 5. 確認沒有錯誤
podman logs --tail 50 APP-server
```

- 備份不要放在 Quadlet 目錄裡。

## 修改經常變動的設定

設定放在 `APP-dynamic` volume，不用重啟。

```bash
# 1. 設定目錄位置
D=~/.local/share/containers/storage/volumes/APP-dynamic/_data

# 2. 修改檔案
podman unshare vi $D/FILE

# 3. 檢查設定，通過才做下一步
podman exec APP-server CHECK_COMMAND

# 4. 通知應用程式重新載入
podman kill --signal HUP APP-server

# 5. 確認重新載入成功
podman logs --tail 20 APP-server
```

- 第 4 步的訊號依應用程式而定。不支援重新載入時，改為重啟服務，並註明原因。
- 新增的檔案要讓 container 內的執行 UID 讀得到。

## 備份

```bash
# 1. 建立備份目錄
mkdir -p ~/backup

# 2. 停止服務，確保資料一致
systemctl --user stop APP

# 3. 匯出資料
podman volume export APP-data -o ~/backup/APP-data.tar

# 4. 啟動服務
systemctl --user start APP

# 5. 確認備份檔能讀取
tar -tf ~/backup/APP-data.tar
```

- 再把備份檔複製到另一台主機。只放在同一台主機，磁碟壞掉時會一起遺失。
- 檔名加上日期，不要覆蓋舊的備份。
- `APP-secrets` 的備份含有未加密的密碼，要另外加密存放。

## 還原演練

匯入到另一個 volume，不影響正在使用的資料。

```bash
# 1. 建立測試用的 volume
podman volume create APP-restore

# 2. 匯入備份
podman volume import APP-restore ~/backup/APP-data.tar

# 3. 設定 volume 的上層目錄
V=~/.local/share/containers/storage/volumes

# 4. 確認檔案與擁有者正確
podman unshare ls -ln $V/APP-restore/_data

# 5. 刪除測試用的 volume
podman volume rm APP-restore
```

- 第 4 步列出的檔案要屬於執行 UID。
- 這只證明檔案能還原。要證明應用程式能用，用另一個 Pod 名稱與埠掛載 `APP-restore` 啟動一次。

## 正式還原

**會刪除目前的資料，先取得使用者同意。**

```bash
# 1. 停止服務
systemctl --user stop APP

# 2. 刪除目前的資料
podman volume rm APP-data

# 3. 建立空的 volume
podman volume create APP-data

# 4. 匯入備份
podman volume import APP-data ~/backup/APP-data.tar

# 5. 設定 volume 的上層目錄
V=~/.local/share/containers/storage/volumes

# 6. 把最上層目錄的擁有者改回執行 UID
podman unshare chown RUN_UID:RUN_GID $V/APP-data/_data

# 7. 啟動服務
systemctl --user start APP
```

- 不能省略第 2 步：匯入只會覆蓋同名檔案，舊檔案會和備份混在一起。
- 不能省略第 6 步：備份檔不含最上層目錄的擁有者，匯入後它屬於 root，應用程式無法在裡面新增檔案。Podman 只替空的 volume 自動修正擁有者。

## 升級

1. 讀目前版本到新版本之間的 release notes，確認沒有不相容的變更。
2. 照「備份」做一次。
3. 下載新版 image：`podman pull IMAGE:NEW_TAG`
4. 把 `APP.yaml` 的 `image:` 改成新的 tag。
5. 重啟服務，再照 [build-steps.md](build-steps.md) 的「驗收」檢查。

退回舊版：改回舊的 tag 後重啟。新版已經改過資料格式時，還要照「正式還原」還原資料。

## 移除

**會刪除所有資料、設定與帳號，先取得使用者同意，並確認備份可用。**

用執行帳號：

```bash
# 1. 停止服務
systemctl --user stop APP

# 2. 列出這個帳號的 volume，每一個都要確認可以刪除
podman volume ls

# 3. 刪除資料，其他 volume 也逐一刪除
podman volume rm APP-data

# 4. 離開執行帳號
exit
```

用有 sudo 權限的帳號：

```bash
# 5. 取消開機啟動
sudo loginctl disable-linger APP

# 6. 結束執行帳號的所有程序
sudo loginctl terminate-user APP

# 7. 刪除帳號與家目錄
sudo userdel -r APP
```
