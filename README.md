# claude-code-dopamine-kid

English | [日本語](README.ja.md)

A Claude Code hook that blasts an over-the-top, full-screen celebration across your Mac every time Claude finishes a response. Built for the dopamine kids. It disappears by itself after about two seconds.

![The 10 styles](docs/styles-en.jpg)

- A native app written in Swift and Core Animation, with no dependencies
- Shows on every connected display, sized to fit each one
- Clicks pass straight through, it never steals focus, and it stays out of the Dock

## Styles

Pick a style with the second argument, or use `random` to get a different one every time.

| Family | Styles | What happens |
|---|---|---|
| Pachinko | `red` `silver` `blue` `green` `gold` `rainbow` | Speed lines build up, then the text slams in with rotating light rays, sparks and a rainbow frame. The colors follow the pachinko "hype ladder" (blue < green < red < gold < rainbow) |
| Cyber | `cyber` `matrix` `vapor` | A CRT powers on, scrambled characters decode one by one, a glitch tears through, and the CRT powers off. Comes with its own sound |
| Manga | `manga` | On a page of speed lines, a spiky speech bubble and the text crash down toward you |

Any text works. Japanese and English both look right.

## Requirements

- macOS
- Xcode Command Line Tools (`xcode-select --install`)

## Install

```sh
git clone https://github.com/tonkotsuboy/claude-code-dopamine-kid.git
cd claude-code-dopamine-kid
./install.sh
```

This puts the app, the font and the sound effects in `~/.claude/hooks/dopamine-kid/`.

Then add the following to `hooks` in `~/.claude/settings.json`. If you already have hooks for these events, append to their arrays.

```json
{
  "hooks": {
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "(\"$HOME/.claude/hooks/dopamine-kid/dopamine-kid\" 'TASK COMPLETE!!' random </dev/null >/dev/null 2>&1 &)"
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
            "command": "(\"$HOME/.claude/hooks/dopamine-kid/dopamine-kid\" 'NEED YOUR INPUT!!' silver </dev/null >/dev/null 2>&1 &)"
          }
        ]
      }
    ]
  }
}
```

- `Stop` fires every time Claude finishes a response
- `Notification` fires when Claude asks for permission or waits for your answer to a question
  - Without the `matcher`, it also fires after 60 seconds of idle time (`idle_prompt`), so you would see a second show right after the `Stop` one
- The command is wrapped in `( … &)` so the hook returns immediately instead of waiting for the animation to end

## Customize

- **Text**: change the first argument of the command
- **Length**: edit `IMPACT` (when the text hits) and `END` (when it starts to fade) in `dopamine-kid.swift`, then run `./install.sh` again
  - The sound effects peak at 0.6 seconds, so adjust them too if you move `IMPACT`

## Uninstall

Remove the hooks above from `settings.json` and delete `~/.claude/hooks/dopamine-kid/`.

## License

- Code and sound effects (`sfx.wav` and `sfx-cyber.wav`, synthesized with ffmpeg): MIT ([LICENSE](LICENSE))
- Font [Dela Gothic One](https://github.com/syakuzen/DelaGothic): SIL Open Font License 1.1 ([OFL.txt](OFL.txt))
- The cyber styles use Hiragino Sans, which ships with macOS and is not included in this repository
