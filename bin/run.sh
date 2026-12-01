#!/bin/sh
# フックから呼ばれる。初回とプラグインの更新後だけビルドしてから演出を出す
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BIN="$ROOT/dopamine-kid"
if [ ! -x "$BIN" ] || [ "$ROOT/dopamine-kid.swift" -nt "$BIN" ]; then
  LOCK="$ROOT/.build-lock"
  mkdir "$LOCK" 2>/dev/null || exit 0 # 別のフックがビルド中なら今回は出さない
  trap 'rmdir "$LOCK"' EXIT
  swiftc -O "$ROOT/dopamine-kid.swift" -o "$BIN.tmp" && mv "$BIN.tmp" "$BIN" || exit 1
fi
case "${1:-stop}" in
  notify) "$BIN" "${DOPAMINE_KID_NOTIFY_TEXT:-確認おねがい〜〜〜！！}" "${DOPAMINE_KID_NOTIFY_STYLE:-silver}" ;;
  *) "$BIN" "${DOPAMINE_KID_STOP_TEXT:-タスク完了〜〜〜！！}" "${DOPAMINE_KID_STOP_STYLE:-random}" ;;
esac
