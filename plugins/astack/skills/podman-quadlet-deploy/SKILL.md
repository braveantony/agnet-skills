---
name: podman-quadlet-deploy
description: 用 Podman 建立、部署應用或把服務 container 化時的規格與步驟：rootless、Pod YAML、podlet、Quadlet（.kube）、systemd user 服務。使用者說「用 podman 跑 grafana」「建立一個 prometheus」「部署 xxx container」，要把 podman run 或 kube play 改成開機自動啟動的服務，要檢查既有 Podman 部署是否符合規格，或 rootless Podman 出現 permission denied、開機沒啟動、服務互相連不到時，動手前先載入。不用於 Kubernetes 叢集上的部署。
---

# Podman 應用部署

每個應用都用同一套架構：一個專用帳號，以 rootless Podman 執行 Pod YAML，再用 Quadlet 交給 systemd 管理。目標主機預設是 RHEL 9。

## 每次都要遵守

- 完整規格在 [references/spec.md](references/spec.md)，**每次都先讀**。做不到的條文要說明原因，不能默默略過。
- image 版本、執行 UID、可寫入路徑、設定檔路徑，都要查官方文件或官方 Dockerfile，不憑記憶填。
- 會刪除資料的指令，先說明會刪掉什麼，等使用者同意。
- 密碼、token、私鑰不出現在回覆、YAML、指令參數或畫面。
- 沒有實際執行過的指令，不能說成已驗證。

## 流程

1. **查應用的差異。** 照 [references/app-survey.md](references/app-survey.md) 填好填寫表。只有查不到又會影響結果的事才問使用者，例如要不要對外開放、資料保留多久。
2. **產生 YAML。** 從 [assets/pod.yaml](assets/pod.yaml) 與 [assets/configmap.yaml](assets/configmap.yaml) 改起，不要從零寫。
3. **寫出建置步驟。** 照 [references/build-steps.md](references/build-steps.md) 的順序。
4. **寫出維運步驟。** 照 [references/operations.md](references/operations.md)，只留這個應用用得到的部分。
5. **逐條核對** `spec.md`，再交付。

## 依情況讀對應的檔案

遇到下列情況才讀，不用全部讀：

- 要連到同主機的其他服務，或要對外開放 → [references/networking.md](references/networking.md)
- 有密碼、金鑰、憑證 → [references/secrets.md](references/secrets.md)
- 改設定、升級、備份、還原、移除 → [references/operations.md](references/operations.md)
- 出現錯誤，或結果和預期不同 → [references/troubleshooting.md](references/troubleshooting.md)
- 檢查既有部署 → 只讀 [references/spec.md](references/spec.md)，逐條列出符合、不符合、無法確認
- 要在主機上實際執行 → 載入 `astack:recorded-runs` skill
- 要寫成手冊 → 載入 `astack:writing-documentation` skill

## 指令寫法

使用者要手動輸入指令，不能複製貼上：

- 一行只做一件事，不用 `&&`、管線、迴圈或 heredoc 串接。
- 每個指令上面一行註解：`# 序號. 做什麼`，序號從 1 開始連續編號。
- 要建立檔案時，寫 `vi <檔名>`，再列出完整的檔案內容。
- 切換帳號時，註明接下來由哪個帳號執行。

## 交付內容

依序是：

1. 填寫表（`spec.md` 第十章的每個項目都有值，或註明不適用）
2. 完整的 YAML
3. 建置步驟
4. 維運步驟
5. 不符合規格的條文與原因；全部符合就寫「無」
6. 未驗證事項
