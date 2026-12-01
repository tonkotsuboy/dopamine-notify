# claude-code-dopamine-kid

[English](README.md) | 日本語

Claude Code の応答が終わるたびに、macOS の画面いっぱいにド派手な演出を出すプラグインです。ドーパミンを浴びたいドパガキのために作りました。演出は2秒ほどで勝手に消えます。

![10種類の演出](docs/styles.jpg)

- Swift と Core Animation で書いたネイティブアプリで、依存ライブラリはありません
- つないでいるディスプレイすべてに出ます。クリックは下のアプリへ素通りするので、作業は止まりません
- フォーカスを奪わず、Dock にも出ません

## 演出の種類

| 系統 | スタイル | 内容 |
|---|---|---|
| パチンコ | `red` `silver` `blue` `green` `gold` `rainbow` | 集中線で溜めたあと文字が飛び込んできて、後光と火花と虹枠が出ます。色はパチンコの期待度 青＜緑＜赤＜金＜虹 にならいました |
| サイバー | `cyber` `matrix` `vapor` | ブラウン管が点き、化けた文字が1文字ずつ解読され、グリッチが走ってから画面が消えます |
| 漫画 | `manga` | 集中線の紙面に、ギザギザの吹き出しと文字が叩きつけられます |

## 必要なもの

- macOS
- Xcode Command Line Tools。入っていなければ `xcode-select --install` で入ります

## インストール

Claude Code の中でこれを打つだけです。

```
/plugin install dopamine-kid --marketplace tonkotsuboy/claude-code-dopamine-kid
```

Claude Code が 2.1.275 より古いなら、先にマーケットプレイスを足してから入れます。

```
/plugin marketplace add tonkotsuboy/claude-code-dopamine-kid
/plugin install dopamine-kid@claude-code-dopamine-kid
```

最初の1回だけ、プラグインが `swiftc` で自分をビルドするので10秒ほど待ちます。2回目からはすぐ出ます。

- 応答が終わると、ランダムなスタイルで「タスク完了！！！」が出ます
- 許可を求められたときと、質問への答えを待っているときは、`silver` で「確認してください！」が出ます

<details>
<summary>プラグインを使わずに手動で入れる場合</summary>

リポジトリを clone します。

```sh
git clone https://github.com/tonkotsuboy/claude-code-dopamine-kid.git ~/.claude/dopamine-kid
```

`~/.claude/settings.json` の `hooks` に下の設定を足してください。同じイベントのフックがすでにあるなら、その配列に追記します。

```json
{
  "hooks": {
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "(\"$HOME/.claude/dopamine-kid/bin/run.sh\" stop </dev/null >/dev/null 2>&1 &)"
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
            "command": "(\"$HOME/.claude/dopamine-kid/bin/run.sh\" notify </dev/null >/dev/null 2>&1 &)"
          }
        ]
      }
    ]
  }
}
```

- `matcher` を外すと、応答のあと60秒放っておいたときの通知 `idle_prompt` でも `Notification` が動き、`Stop` と合わせて2回続けて出てしまいます
- コマンドを `( … &)` で包むと、フックは演出の終わりを待たずにすぐ戻ります
- やめるときは、このフックを消して `~/.claude/dopamine-kid/` を削除します

</details>

## カスタマイズ

文言とスタイルは、`~/.claude/settings.json` の `env` に環境変数を書いて変えます。

```json
{
  "env": {
    "DOPAMINE_KID_STOP_TEXT": "タスク完了！！！",
    "DOPAMINE_KID_STOP_STYLE": "random",
    "DOPAMINE_KID_NOTIFY_TEXT": "確認してください！",
    "DOPAMINE_KID_NOTIFY_STYLE": "silver"
  }
}
```

スタイルには上の表の名前か、毎回変わる `random` を指定します。文言は日本語でも英語でも大丈夫です。

## アンインストール

```
/plugin uninstall dopamine-kid
```

## ライセンス

- コードと効果音は MIT です。詳しくは [LICENSE](LICENSE) を見てください。効果音の `sfx.wav` と `sfx-cyber.wav` は ffmpeg で合成しました
- フォントの [Dela Gothic One](https://github.com/syakuzen/DelaGothic) は SIL Open Font License 1.1 で、ライセンス文は [OFL.txt](OFL.txt) にあります
- サイバー系の文字には macOS 標準のヒラギノ角ゴシックを使います。フォント本体はこのリポジトリに入っていません
