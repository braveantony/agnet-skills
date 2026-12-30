# Podman container 建置規格

適用所有以 Podman 部署的應用。第十章是每個應用要自行填寫的項目。

## 一、部署方式

- 以 rootless Podman container 部署，不得使用 root。
- 每個服務由專用的非特權帳號執行，不同服務不共用帳號。帳號須符合以下條件：
  1. 有家目錄。
  2. 在 /etc/subuid 和 /etc/subgid 各有一段至少 65536 個 ID 的範圍，且不與其他帳號重疊。
  3. 不屬於 wheel 等管理群組。
- 以 useradd -r 建立帳號時，須同時加上 -m（建立家目錄）和 -F（配置 subuid/subgid）。
- image 採用官方或受信任的來源，並固定版本 tag，不得使用 latest。

## 二、服務管理

- container 以 Kubernetes Pod YAML 定義。
- 透過 podlet 轉換為 Quadlet（.kube）單元，由 systemd user 服務管理。
- 開機自動啟動須同時具備以下兩項，缺一不可：
  1. 執行帳號已啟用 linger。
  2. .kube 單元包含 [Install] 區段，並設定 WantedBy=default.target（執行 podlet 時加上 --install 會自動產生）。
- 驗收方式：主機重開機後，不手動啟動服務，以 systemctl --user status 確認服務為 active。
- Pod YAML、ConfigMap、Quadlet 單元集中存放在執行帳號的 Quadlet 目錄。

## 三、執行身分與安全強化

- container 內的程序以非 root UID 執行，並透過 user namespace 對應到主機的 subuid 範圍。
- 啟用唯讀根檔案系統；應用程式需要寫入的路徑，一律以 volume 或暫存掛載提供。
- 移除所有 Linux capabilities，並禁止提權；確有需要時只加回必要的項目，並記錄原因。

## 四、網路與存取控制

- 服務埠預設只綁定本機位址。
- 同一台主機上的其他服務需要連線時，被連線的服務埠改為綁定主機的指定 IP，不得綁定 0.0.0.0，並須同時以防火牆限制來源、啟用身分驗證。
- 對外開放時，必須啟用身分驗證；經過不受信任的網路時，須同時啟用 TLS。
- 不得啟用未經驗證的管理端點；確有需要時，只在服務埠綁定本機位址的情況下啟用，用完即關閉。

## 五、設定管理

- 主設定檔以 ConfigMap 提供，並以唯讀方式掛載。
- 經常變動的設定與主設定檔分離，存放在獨立的唯讀 volume，由主設定檔引用。
- 應用程式的啟動參數（command、args）只寫在 Pod YAML，不得另外寫在啟動腳本裡。
- Podman 本身的設定（例如網路模式、log driver）寫在 .kube 單元。
- 服務埠只寫在 Pod YAML（hostIP、hostPort），不得在 .kube 單元重複設定。

## 六、資料儲存與保留

- 需要保存的資料存放在獨立的 Podman named volume，不得寫在 container 的可寫層。
- volume 的擁有者須與 container 內的執行身分一致。
- 服務重啟或重建時，資料不得遺失。
- 資料會持續成長的服務，須定義保留政策。應用程式同時支援保留時間與容量上限時，兩者都要設定；只支援一種時，設定該種並註明。
- 同一個檔案系統上，所有服務的容量上限加總，不得超過該檔案系統總容量的 80%。

## 七、機敏資料

- 密碼、金鑰、憑證與設定檔分開存放。
- 機敏檔案存放在專用的 named volume，不與資料或設定共用，並以唯讀方式掛載。
- 機敏檔案的擁有者為 container 內的執行 UID，權限為 0400。
- 機敏資料不得寫入 ConfigMap、Pod YAML 或設定檔本文。
- 機敏資料優先以檔案提供。應用程式只支援環境變數時，才可在 Pod YAML 以 secretKeyRef 引用 Podman secret，並在維運文件中註明；不得把內容直接寫成環境變數的值。
- 供 secretKeyRef 使用的 Podman secret，須以 kind: Secret 的 YAML 建立。該檔案的內容沒有加密（base64 也不是加密），建立完成後須立即刪除。
- 寫入機敏資料時，內容不得出現在畫面輸出或 shell history。

## 八、變更作業

- 經常變動的設定，在應用程式支援的前提下，須能不重啟服務就生效。
- 套用前先以應用程式提供的檢查工具驗證設定，通過後才觸發重新載入。
- 以下情況允許重啟服務：
  1. 主設定檔、啟動參數或 Pod 定義變更。
  2. image 版本升級。
  3. 機敏資料更換。
  4. 故障排除、備份還原或主機維護。
- 應用程式不支援重新載入時，以重啟服務套用，並在維運文件中註明。

## 九、維運與可觀測性

- 服務狀態以 systemctl --user status 查看，應用程式 log 以 podman logs 查看。
- 執行帳號不得為了讀取 log 而加入系統管理群組。
- 在 volume 內讀寫檔案，一律透過 podman exec 或 podman unshare 進行。
- 版本升級前，須先停止服務，以 podman volume export 備份資料 volume，並確認新版本沒有不相容的變更。
- 每個服務須至少完成一次還原演練，並在維運文件中記錄還原步驟。

## 十、每個服務需要自行填寫的項目

- 執行帳號：帳號名稱與 subuid/subgid 範圍
- image 與版本：來源與固定的 tag
- container 內執行 UID：依 image 預設的非 root 使用者決定
- 可寫入的路徑：唯讀根檔案系統下，哪些路徑要掛 volume 或暫存空間
- volume 清單：名稱、掛載路徑、用途、擁有者 UID
- 服務埠：埠號與綁定位址
- 需要連線的其他服務：服務名稱與連線位址；沒有則註明
- 設定檔路徑：ConfigMap 掛載到 container 內的位置
- 機敏資料：項目名稱與提供方式（檔案或環境變數），不得填寫內容
- 重新載入方式：支援的訊號或指令；不支援則註明須重啟
- 設定檢查工具：套用前用來驗證設定的指令；沒有則註明
- 保留政策：保留時間與容量上限；資料不會成長則註明不適用
- 記憶體上限：container 可使用的最大記憶體
- 備份方式：備份對象、頻率、存放位置
- 需要的 capabilities：預設為無；有加回的要列出原因
