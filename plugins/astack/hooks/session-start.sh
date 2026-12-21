#!/bin/sh
# 對話開始時，把 session-start-context.md 的內容加進對話，提醒何時要用 astack 的 skill。
# 設定 ASTACK_SESSION_HOOK=off 時不輸出任何內容。
[ "${ASTACK_SESSION_HOOK:-on}" = "off" ] && exit 0
cat "$(dirname "$0")/session-start-context.md"
