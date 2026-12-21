#!/usr/bin/env bash
# astack 用到的工具：檢查、安裝、取得 container 引擎。
#
# 用法：
#   setup.sh check     只檢查，不改任何東西。全部可用時結束碼為 0。
#   setup.sh install   安裝缺少的單一執行檔到 ~/.local/bin，必要時把 ~/.local/bin 加進 PATH。
#   setup.sh pull      先下載第二類工具的 container image。
#   setup.sh engine    印出可用的 container 引擎指令，例如 podman、docker 或 sudo docker。
#
# 主機連不到 GitHub 時，設定 ASTACK_TOOLS_IMAGE=<內部 registry>/astack-tools:<版本>，
# install 會改從這個 image 複製執行檔，做法見 SKILL.md。
set -euo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
# shellcheck source=/dev/null
. "$here/versions.env"
BIN=$HOME/.local/bin
GITHUB=${ASTACK_GITHUB:-https://github.com}

engine() {
  if command -v podman >/dev/null 2>&1; then echo podman
  elif command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1; then echo docker
  elif command -v docker >/dev/null 2>&1 && sudo -n docker info >/dev/null 2>&1; then echo "sudo docker"
  else return 1; fi
}

arch_sha() {
  case $(uname -m) in
    x86_64) echo "x86_64-unknown-linux-musl $ASCIINEMA_SHA256_X86_64" ;;
    aarch64) echo "aarch64-unknown-linux-gnu $ASCIINEMA_SHA256_AARCH64" ;;
    *) return 1 ;;
  esac
}

ver() { "$@" 2>/dev/null | grep -oE '[0-9]+(\.[0-9]+)+' | head -1; }
# ge A B：版本 A 大於或等於 B
ge() { [ "$(printf '%s\n%s\n' "$2" "$1" | sort -V | head -1)" = "$2" ]; }

row() { printf '%s\t%s\t%s\t%s\n' "$1" "$2" "$3" "$4"; }

check() {
  local bad=0 v e
  row 狀態 工具 版本 說明
  # 系統工具：只檢查，不安裝
  for t in bash git curl ssh sudo python3; do
    if command -v "$t" >/dev/null 2>&1; then
      case $t in ssh) v=$(ssh -V 2>&1 | grep -oE '[0-9]+\.[0-9]+' | head -1) ;; *) v=$(ver "$t" --version) ;; esac
      row OK "$t" "${v:--}" 系統工具
    else row 缺少 "$t" - "系統工具，請用套件管理員安裝"; bad=1; fi
  done
  v=$(ver python3 --version || true)
  if [ -n "$v" ] && ! ge "$v" 3.7; then row 太舊 python3 "$v" "需要 3.7 以上"; bad=1; fi
  # 第一類：asciinema
  if command -v asciinema >/dev/null 2>&1; then
    v=$(ver asciinema --version)
    if [ "$v" = "$ASCIINEMA_VERSION" ]; then row OK asciinema "$v" "$(command -v asciinema)"
    else row 版本不符 asciinema "$v" "定版 $ASCIINEMA_VERSION，執行 setup.sh install"; bad=1; fi
  else row 缺少 asciinema - "定版 $ASCIINEMA_VERSION，執行 setup.sh install"; bad=1; fi
  case ":$PATH:" in *":$BIN:"*) row OK PATH - "包含 $BIN" ;; *) row 缺少 PATH - "不包含 $BIN，執行 setup.sh install"; bad=1 ;; esac
  # 第二類：container
  if e=$(engine); then
    row OK 引擎 "$(ver $e --version)" "$e"
    for img in "$NODE_IMAGE" "$PLAYWRIGHT_IMAGE"; do
      if $e image inspect "$img" >/dev/null 2>&1; then row OK image - "${img%%@*}"
      else row 未下載 image - "${img%%@*}（第一次使用時下載，或執行 setup.sh pull）"; fi
    done
  else row 缺少 引擎 - "需要 podman 或 docker"; bad=1; fi
  return $bad
}

install_path() {
  case ":$PATH:" in *":$BIN:"*) return 0 ;; esac
  grep -q '# astack: ~/.local/bin' "$HOME/.bashrc" 2>/dev/null && return 0
  printf '\n# astack: ~/.local/bin\ncase ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) PATH="$HOME/.local/bin:$PATH" ;; esac\nexport PATH\n' >> "$HOME/.bashrc"
  echo "已把 $BIN 加進 ~/.bashrc 的 PATH，開新的終端機或執行 . ~/.bashrc 後生效"
}

install_asciinema() {
  local cur name sha tmp e id
  # PATH 上已經是定版的版本（不論裝在哪裡）就不重裝
  cur=$(command -v asciinema >/dev/null 2>&1 && ver asciinema --version || true)
  if [ "$cur" = "$ASCIINEMA_VERSION" ]; then echo "asciinema $cur 已在 $(command -v asciinema)"; return 0; fi
  cur=$( [ -x "$BIN/asciinema" ] && ver "$BIN/asciinema" --version || true)
  if [ "$cur" = "$ASCIINEMA_VERSION" ]; then echo "asciinema $cur 已在 $BIN"; return 0; fi
  read -r name sha < <(arch_sha) || { echo "不支援的架構：$(uname -m)" >&2; return 1; }
  mkdir -p "$BIN"; tmp=$(mktemp)
  if [ -n "${ASTACK_TOOLS_IMAGE:-}" ]; then
    e=$(engine) || { echo "需要 podman 或 docker 才能從 image 複製" >&2; return 1; }
    echo "從 $ASTACK_TOOLS_IMAGE 複製 asciinema"
    id=$($e create "$ASTACK_TOOLS_IMAGE" /asciinema)
    # 以 tar 串流輸出，檔案歸目前使用者所有（sudo docker 直接複製會變成 root 的檔案）
    $e cp "$id:/usr/local/bin/asciinema" - | tar -xOf - > "$tmp"; $e rm "$id" >/dev/null
  else
    echo "下載 asciinema $ASCIINEMA_VERSION（$name）"
    curl -fsSL -o "$tmp" "$GITHUB/asciinema/asciinema/releases/download/v$ASCIINEMA_VERSION/asciinema-$name" || {
      rm -f "$tmp"; echo "下載失敗。主機連不到 GitHub 時，改用 ASTACK_TOOLS_IMAGE，見 SKILL.md" >&2; return 1; }
  fi
  if [ "$(sha256sum "$tmp" | cut -d' ' -f1)" != "$sha" ]; then
    rm -f "$tmp"; echo "sha256 不符，不安裝。預期 $sha" >&2; return 1
  fi
  chmod 755 "$tmp"; mv "$tmp" "$BIN/asciinema"
  echo "已安裝 $BIN/asciinema $(ver "$BIN/asciinema" --version)，sha256 已核對"
}

case ${1:-} in
  check) check ;;
  install) install_asciinema; install_path ;;
  pull) e=$(engine) || { echo "需要 podman 或 docker" >&2; exit 1; }; for img in "$NODE_IMAGE" "$PLAYWRIGHT_IMAGE"; do $e pull -q "$img"; done ;;
  engine) engine || { echo "需要 podman 或 docker" >&2; exit 1; } ;;
  *) sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'; exit 2 ;;
esac
