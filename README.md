# claude-code-dopamine-kid

English | [日本語](README.ja.md)

A Claude Code plugin that blasts an over-the-top, full-screen celebration across your Mac every time Claude finishes a response. Built for the dopamine kids. It disappears by itself after about two seconds.

![The 10 styles](docs/styles-en.jpg)

- A native app written in Swift and Core Animation, with no dependencies
- Shows on every connected display, sized to fit each one
- Clicks pass straight through, it never steals focus, and it stays out of the Dock

## Styles

| Family | Styles | What happens |
|---|---|---|
| Pachinko | `red` `silver` `blue` `green` `gold` `rainbow` | Speed lines build up, then the text slams in with rotating light rays, sparks and a rainbow frame. The colors follow the pachinko "hype ladder" (blue < green < red < gold < rainbow) |
| Cyber | `cyber` `matrix` `vapor` | A CRT powers on, scrambled characters decode one by one, a glitch tears through, and the CRT powers off. Comes with its own sound |
| Manga | `manga` | On a page of speed lines, a spiky speech bubble and the text crash down toward you |

## Requirements

- macOS
- Xcode Command Line Tools (`xcode-select --install`)

## Install

Run this inside Claude Code:

```
/plugin install dopamine-kid --marketplace tonkotsuboy/claude-code-dopamine-kid
```

On Claude Code versions older than 2.1.275, add the marketplace first:

```
/plugin marketplace add tonkotsuboy/claude-code-dopamine-kid
/plugin install dopamine-kid@claude-code-dopamine-kid
```

That's it. The first show takes about ten seconds because the plugin compiles itself with `swiftc`. After that it appears instantly.

- When Claude finishes a response, you get a random style with "タスク完了！！！" (Task complete!!!)
- When Claude asks for permission or waits for your answer, you get `silver` with "確認してください！" (Please check!)

<details>
<summary>Install manually without the plugin system</summary>

Clone the repository:

```sh
git clone https://github.com/tonkotsuboy/claude-code-dopamine-kid.git ~/.claude/dopamine-kid
```

Then add the following to `hooks` in `~/.claude/settings.json`. If you already have hooks for these events, append to their arrays.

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

- Without the `matcher`, `Notification` also fires after 60 seconds of idle time (`idle_prompt`), so you would see a second show right after the `Stop` one
- The command is wrapped in `( … &)` so the hook returns immediately instead of waiting for the animation to end
- To uninstall, remove these hooks and delete `~/.claude/dopamine-kid/`

</details>

## Customize

Set environment variables in `env` of `~/.claude/settings.json`:

```json
{
  "env": {
    "DOPAMINE_KID_STOP_TEXT": "TASK COMPLETE!!",
    "DOPAMINE_KID_STOP_STYLE": "random",
    "DOPAMINE_KID_NOTIFY_TEXT": "NEED YOUR INPUT!!",
    "DOPAMINE_KID_NOTIFY_STYLE": "silver"
  }
}
```

- `*_STYLE` takes any style name above, or `random` for a different one every time
- Japanese and English text both look right

## Uninstall

```
/plugin uninstall dopamine-kid
```

## License

- Code and sound effects (`sfx.wav` and `sfx-cyber.wav`, synthesized with ffmpeg): MIT ([LICENSE](LICENSE))
- Font [Dela Gothic One](https://github.com/syakuzen/DelaGothic): SIL Open Font License 1.1 ([OFL.txt](OFL.txt))
- The cyber styles use Hiragino Sans, which ships with macOS and is not included in this repository
