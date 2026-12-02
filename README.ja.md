# dopamine-notify

[English](README.md) | 日本語

んほぉぉぉ〜〜〜〜〜〜たまんねええええええええええええ！！！！

AI のコーディングエージェントが応答を終えるたびに、macOS の画面いっぱいにド派手な演出を出します。ドーパミンを浴びたいドパガキのために作りました。演出は2秒ほどで勝手に消えます。

Claude Code のプラグインとして配っていますが、Codex など、終わったときにコマンドを実行できるエージェントなら使えます。

https://github.com/user-attachments/assets/3819d6cd-24c3-4634-bd6e-d6b93ee52bba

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

## Claude Code に入れる

Claude Code の中でこれを打つだけです。

```
/plugin install dopamine-kid --marketplace tonkotsuboy/dopamine-notify
```

Claude Code が 2.1.275 より古いなら、先にマーケットプレイスを足してから入れます。

```
/plugin marketplace add tonkotsuboy/dopamine-notify
/plugin install dopamine-kid@dopamine-notify
```

入れたら、これを打って今のセッションで有効にします。Claude Code を再起動しても構いません。

```
/reload-plugins
```

最初の1回だけ、プラグインが `swiftc` で自分をビルドするので10秒ほど待ちます。2回目からはすぐ出ます。

- 応答が終わると、ランダムなスタイルで「タスク完了！！！」が出ます
- 許可を求められたときと、質問への答えを待っているときは、`silver` で「確認してください！」が出ます

しばらく止めたいときは、プラグインを無効にして読み込み直します。ビルド済みのアプリは残るので、戻すときはすぐ出ます。

```
/plugin disable dopamine-kid@dopamine-notify
/reload-plugins
```

戻すときは `/plugin enable dopamine-kid@dopamine-notify` のあとに `/reload-plugins` を打ちます。

プロジェクトの中で `/plugin disable` を打つと、プロジェクトの設定だけを見て「isn't installed in this project」と断られることがあります。そのときはターミナルで下のコマンドを実行し、Claude Code で `/reload-plugins` を打ってください。

```sh
claude plugin disable dopamine-kid@dopamine-notify
```

新しい版に更新するときは、`/plugin update dopamine-kid` のあとに `/reload-plugins` を打ちます。やめるときは `/plugin uninstall dopamine-kid` を打ちます。

<details>
<summary>プラグインを使わずに手動で入れる場合</summary>

リポジトリを clone します。

```sh
git clone https://github.com/tonkotsuboy/dopamine-notify.git ~/.dopamine-notify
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
            "command": "(\"$HOME/.dopamine-notify/bin/run.sh\" stop </dev/null >/dev/null 2>&1 &)"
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
            "command": "(\"$HOME/.dopamine-notify/bin/run.sh\" notify </dev/null >/dev/null 2>&1 &)"
          }
        ]
      }
    ]
  }
}
```

- `matcher` を外すと、応答のあと60秒放っておいたときの通知 `idle_prompt` でも `Notification` が動き、`Stop` と合わせて2回続けて出てしまいます
- コマンドを `( … &)` で包むと、フックは演出の終わりを待たずにすぐ戻ります
- やめるときは、このフックを消して `~/.dopamine-notify/` を削除します

</details>

## Codex で使う

リポジトリを clone します。

```sh
git clone https://github.com/tonkotsuboy/dopamine-notify.git ~/.dopamine-notify
```

`~/.codex/hooks.json` に下の設定を足してください。同じイベントのフックがすでにあるなら、その配列に追記します。

```json
{
  "hooks": {
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "(\"$HOME/.dopamine-notify/bin/run.sh\" stop </dev/null >/dev/null 2>&1 &); echo '{}'"
          }
        ]
      }
    ],
    "PermissionRequest": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "(\"$HOME/.dopamine-notify/bin/run.sh\" notify </dev/null >/dev/null 2>&1 &); echo '{}'"
          }
        ]
      }
    ]
  }
}
```

- Codex は新しいフックを、信頼すると決めるまで動かしません。Codex で `/hooks` を開いて、2つとも信頼してください
- 最後の `echo '{}'` は、Codex が `Stop` フックの標準出力に JSON を求めるためです
- Codex のプラグインにもフックを同梱できます。ただ Codex のドキュメントでは、それが動くのはデスクトップアプリで手動インストールしたプラグインだけとされているので、ここでは `hooks.json` に書く方法を案内しています
- この設定は [Codex のフックのドキュメント](https://learn.chatgpt.com/docs/hooks)をもとに書いたもので、Codex での動作はまだ確かめていません

## そのほかのエージェントで使う

応答の終わりにシェルのコマンドを実行できるエージェントなら使えます。リポジトリを `~/.dopamine-notify` に clone して、エージェントにこれを実行させてください。

```sh
("$HOME/.dopamine-notify/bin/run.sh" stop </dev/null >/dev/null 2>&1 &)
```

許可を求められたときに出したいなら、`stop` を `notify` に変えます。フックの置き場所と、標準出力に何を返すべきかは、それぞれのエージェントのドキュメントで確かめてください。

## カスタマイズ

文言とスタイルは環境変数で変えます。Claude Code なら `~/.claude/settings.json` の `env` に書きます。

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

スタイルには上の表の名前か、毎回変わる `random` を指定します。文言は日本語でも英語でも大丈夫です。ほかのエージェントでは、`DOPAMINE_KID_STOP_STYLE=cyber "$HOME/.dopamine-notify/bin/run.sh" stop` のようにフックのコマンドの中で指定します。

## ライセンス

- コードと効果音は MIT です。詳しくは [LICENSE](LICENSE) を見てください。効果音の `sfx.wav` と `sfx-cyber.wav` は ffmpeg で合成しました。作り方と MIT にした理由は [docs/sound-effects.ja.md](docs/sound-effects.ja.md) にまとめています
- フォントの [Dela Gothic One](https://github.com/syakuzen/DelaGothic) は SIL Open Font License 1.1 で、ライセンス文は [OFL.txt](OFL.txt) にあります
- サイバー系の文字には macOS 標準のヒラギノ角ゴシックを使います。フォント本体はこのリポジトリに入っていません
