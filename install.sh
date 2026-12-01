#!/bin/sh
# ビルドして ~/.claude/hooks/dopamine-kid に置く。settings.json は書き換えない（README の設定を自分で足す）
set -eu
DEST="${DOPAMINE_KID_DIR:-$HOME/.claude/hooks/dopamine-kid}"
cd "$(dirname "$0")"
mkdir -p "$DEST"
swiftc -O dopamine-kid.swift -o "$DEST/dopamine-kid"
cp DelaGothicOne-Regular.ttf sfx.wav sfx-cyber.wav "$DEST/"
echo "installed: $DEST"
echo "試しに動かす: \"$DEST/dopamine-kid\" 'タスク完了〜〜〜！！' random"
