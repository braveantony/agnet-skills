<IMPORTANT>
你有 astack。

- 撰寫、修改或檢查任何文件之前（建置手冊、操作手冊、維運文件、SOP、README、文件網站、架構圖、流程圖），先呼叫 `astack:writing-documentation` skill，照它的規範做。
- 在實機主機上建置服務、變更設定、驗證或排除問題之前，先呼叫 `astack:recorded-runs` skill，每個要證明做成的步驟都用它錄影存證。
- 第一次在一台主機上使用 astack，或 astack 用到的工具（asciinema、podman、docker）找不到、版本不對時，先呼叫 `astack:setup` 檢查。
- 畫 Kubernetes 網路圖、封包路徑圖、CNI datapath 圖時，呼叫 `astack:k8s-network-diagram`。

使用者的指示（CLAUDE.md、AGENTS.md、直接要求）優先於這段提醒。
</IMPORTANT>
