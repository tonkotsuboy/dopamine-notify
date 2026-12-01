# claude-code-dopamine-kid

[English](README.md) | 日本語

Claude Code の応答が終わるたびに、macOS の画面いっぱいにド派手な演出を出すフックです。ドーパミンを浴びたいドパガキのために作りました。演出は2秒ほどで勝手に消えます。

![10種類の演出](docs/styles.jpg)

- Swift と Core Animation で書いたネイティブアプリで、依存ライブラリはありません
- つないでいるディスプレイすべてに出ます。クリックは下のアプリへ素通りするので、作業は止まりません
- フォーカスを奪わず、Dock にも出ません

## 演出の種類

第2引数でスタイルを選びます。`random` を渡せば毎回違う演出になります。

| 系統 | スタイル | 内容 |
|---|---|---|
| パチンコ | `red` `silver` `blue` `green` `gold` `rainbow` | 集中線で溜めたあと文字が飛び込んできて、後光と火花と虹枠が出ます。色はパチンコの期待度 青＜緑＜赤＜金＜虹 にならいました |
| サイバー | `cyber` `matrix` `vapor` | ブラウン管が点き、化けた文字が1文字ずつ解読され、グリッチが走ってから画面が消えます |
| 漫画 | `manga` | 集中線の紙面に、ギザギザの吹き出しと文字が叩きつけられます |

文言は日本語でも英語でも大丈夫です。

## 必要なもの

- macOS
- Xcode Command Line Tools。入っていなければ `xcode-select --install` で入ります

## インストール

```sh
git clone https://github.com/tonkotsuboy/claude-code-dopamine-kid.git
cd claude-code-dopamine-kid
./install.sh
```

実行ファイルとフォントと効果音が `~/.claude/hooks/dopamine-kid/` に入ります。

あとは `~/.claude/settings.json` の `hooks` に下の設定を足してください。同じイベントのフックがすでにあるなら、その配列に追記します。

```json
{
  "hooks": {
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "(\"$HOME/.claude/hooks/dopamine-kid/dopamine-kid\" 'タスク完了〜〜〜！！' random </dev/null >/dev/null 2>&1 &)"
          }
        ]
      }
    ],
    "Notification": [
      {
        "matcher": "permission_prompt|elicitation_dialog",
        "hooks": [
          {
            "type": "command",
            "command": "(\"$HOME/.claude/hooks/dopamine-kid/dopamine-kid\" '確認おねがい〜〜〜！！' silver </dev/null >/dev/null 2>&1 &)"
          }
        ]
      }
    ]
  }
}
```

- `Stop` は応答が終わるたびに動きます
- `Notification` が動くのは、許可を求められたときと、質問への答えを待っているときだけです。`matcher` を外すと、応答のあと60秒放っておいたときの通知 `idle_prompt` でも動き、`Stop` と合わせて2回続けて出てしまいます
- コマンドを `( … &)` で包むと、フックは演出の終わりを待たずにすぐ戻ります

## カスタマイズ

- 文言はコマンドの第1引数で変えられます
- 長さを変えたいときは、`dopamine-kid.swift` の `IMPACT` と `END` を書き換えて `./install.sh` をもう一度実行します。`IMPACT` は文字が叩きつけられる時刻、`END` は消え始める時刻です
  - 効果音の山場は 0.6 秒のところにあります。`IMPACT` を動かすなら効果音もずらしてください

## アンインストール

`settings.json` から上のフックを消して、`~/.claude/hooks/dopamine-kid/` を削除します。

## ライセンス

- コードと効果音は MIT です。詳しくは [LICENSE](LICENSE) を見てください。効果音の `sfx.wav` と `sfx-cyber.wav` は ffmpeg で合成しました
- フォントの [Dela Gothic One](https://github.com/syakuzen/DelaGothic) は SIL Open Font License 1.1 で、ライセンス文は [OFL.txt](OFL.txt) にあります
- サイバー系の文字には macOS 標準のヒラギノ角ゴシックを使います。フォント本体はこのリポジトリに入っていません
