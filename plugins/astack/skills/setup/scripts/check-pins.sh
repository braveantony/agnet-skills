#!/usr/bin/env bash
# 確認所有 skill 引用的工具版本都和 versions.env 相同。有不一致就列出來，結束碼為 1。
# 用法：check-pins.sh [skills 資料夾]，預設是這支腳本所在 plugin 的 skills/
set -euo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
skills=${1:-$(dirname "$here")}
. "$here/versions.env"
bad=0
fail() { echo "$1"; bad=1; }
case $NODE_IMAGE in *":$NODE_VERSION-"*) ;; *) fail "versions.env：NODE_IMAGE 的 tag 和 NODE_VERSION $NODE_VERSION 不同" ;; esac
case $PLAYWRIGHT_IMAGE in *":v$PLAYWRIGHT_VERSION-"*) ;; *) fail "versions.env：PLAYWRIGHT_IMAGE 的 tag 和 PLAYWRIGHT_VERSION $PLAYWRIGHT_VERSION 不同" ;; esac
files=$(grep -rlI --exclude-dir=diataxis --exclude=versions.env -e 'playwright' -e 'docusaurus' -e 'node' "$skills" || true)
for f in $files; do
  while IFS= read -r m; do
    v=${m#*playwright[:@]}; v=${v#v}
    [ "$v" = "$PLAYWRIGHT_VERSION" ] || fail "${f#$skills/}：$m，定版是 $PLAYWRIGHT_VERSION"
  done < <(grep -oE 'playwright[:@]v?[0-9]+\.[0-9]+\.[0-9]+' "$f" || true)
  while IFS= read -r m; do
    [ "${m##*@}" = "$DOCUSAURUS_VERSION" ] || fail "${f#$skills/}：$m，定版是 $DOCUSAURUS_VERSION"
  done < <(grep -oE '@docusaurus/[a-z-]+@[0-9]+\.[0-9]+\.[0-9]+' "$f" || true)
  while IFS= read -r m; do
    v=${m#*node:}; v=${v#*node-version: }; v=${v%%-*}
    [ "$v" = "$NODE_VERSION" ] || fail "${f#$skills/}：$m，定版是 $NODE_VERSION"
  done < <(grep -oE '(node:[0-9][0-9.]*(-[a-z]+)?|node-version: [0-9][0-9.]*)' "$f" || true)
done
[ $bad -eq 0 ] && echo "所有 skill 的工具版本都和 versions.env 相同"
exit $bad
