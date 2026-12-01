# claude-code-dopamine-kid

[English](README.md) | 日本語

Claude Code の応答が終わったときに、macOS の画面いっぱいにド派手な演出を出すフックです。ドパガキ（ドーパミン中毒のガキ）向け。約2秒で自動的に消えます。

![10種類の演出](docs/styles.jpg)

- Swift と Core Animation で書いたネイティブアプリです。依存ライブラリはありません
- すべてのディスプレイに表示されます。クリックは素通りするので、作業の邪魔はしません
- フォーカスを奪わず、Dock にも出ません

## 演出の種類

第2引数でスタイルを選びます。`random` にすると毎回ランダムに選ばれます。

| 系統 | スタイル | 内容 |
|---|---|---|
| パチンコ | `red` `silver` `blue` `green` `gold` `rainbow` | 集中線で溜めてから文字が飛び込み、後光・火花・虹枠が出ます。色はパチンコの期待度（青＜緑＜赤＜金＜虹）を参考にしています |
| サイバー | `cyber` `matrix` `vapor` | ブラウン管が点き、文字化けが解読され、グリッチが走って、ブラウン管が消えます |
| 漫画 | `manga` | 集中線の紙面に、ギザギザの吹き出しと文字が叩きつけられます |

文言は日本語でも英語でも使えます。

## 必要なもの

- macOS
- Xcode Command Line Tools（`xcode-select --install`）

## インストール

```sh
git clone https://github.com/tonkotsuboy/claude-code-dopamine-kid.git
cd claude-code-dopamine-kid
./install.sh
```

`~/.claude/hooks/dopamine-kid/` に、実行ファイル、フォント、効果音が置かれます。

次に、`~/.claude/settings.json` の `hooks` に以下を足してください（既存のフックがあれば、配列に追加します）。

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

- `Stop`：応答が終わるたびに演出が出ます
- `Notification`：許可の確認と、質問への回答待ちのときに出ます
  - `matcher` を外すと、応答が終わって60秒放置したとき（`idle_prompt`）にも出るので、`Stop` と2回続けて出ます
- コマンドを `( … &)` で包んでいるのは、演出の終了を待たずにフックをすぐ終わらせるためです

## カスタマイズ

- **文言**：コマンドの第1引数を変えます
- **長さ**：`dopamine-kid.swift` の `IMPACT`（叩きつけの時刻）と `END`（消え始める時刻）を変えて、`./install.sh` をもう一度実行します
  - 効果音の山場は 0.6 秒の位置にあるので、`IMPACT` を変えるときは効果音も合わせてください

## アンインストール

`settings.json` から上のフックを消して、`~/.claude/hooks/dopamine-kid/` を削除します。

## ライセンス

- コードと効果音（`sfx.wav`、`sfx-cyber.wav` は ffmpeg で合成したもの）：MIT（[LICENSE](LICENSE)）
- フォント [Dela Gothic One](https://github.com/syakuzen/DelaGothic)：SIL Open Font License 1.1（[OFL.txt](OFL.txt)）
- サイバー系の文字は macOS 標準のヒラギノ角ゴシックを使います（このリポジトリには含みません）
