# dopamine-notify

English | [日本語](README.ja.md)

An over-the-top, full-screen celebration on your Mac every time your AI coding agent finishes a response. Built for the dopamine kids. It disappears by itself after about two seconds.

Ships as a Claude Code plugin, and works with Codex or any agent that can run a command when it finishes.

https://github.com/user-attachments/assets/3819d6cd-24c3-4634-bd6e-d6b93ee52bba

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

## Install for Claude Code

Run this inside Claude Code:

```
/plugin install dopamine-kid --marketplace tonkotsuboy/dopamine-notify
```

On Claude Code versions older than 2.1.275, add the marketplace first:

```
/plugin marketplace add tonkotsuboy/dopamine-notify
/plugin install dopamine-kid@dopamine-notify
```

Then run this to activate the plugin in the current session, or restart Claude Code:

```
/reload-plugins
```

The first show takes about ten seconds because the plugin compiles itself with `swiftc`. After that it appears instantly.

- When Claude finishes a response, you get a random style with "タスク完了！！！" (Task complete!!!)
- When Claude asks for permission or waits for your answer, you get `silver` with "確認してください！" (Please check!)

To turn it off for a while, disable the plugin and reload. It keeps the compiled app, so turning it back on is instant:

```
/plugin disable dopamine-kid@dopamine-notify
/reload-plugins
```

To turn it back on, run `/plugin enable dopamine-kid@dopamine-notify` and then `/reload-plugins`.

Inside a project, `/plugin disable` may say the plugin "isn't installed in this project", because it looks only at the project's settings. In that case, run the command from a terminal instead, then run `/reload-plugins` in Claude Code:

```sh
claude plugin disable dopamine-kid@dopamine-notify
```

To update, run `/plugin update dopamine-kid` and then `/reload-plugins`. To uninstall, run `/plugin uninstall dopamine-kid`.

<details>
<summary>Install manually without the plugin system</summary>

Clone the repository:

```sh
git clone https://github.com/tonkotsuboy/dopamine-notify.git ~/.dopamine-notify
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

- Without the `matcher`, `Notification` also fires after 60 seconds of idle time (`idle_prompt`), so you would see a second show right after the `Stop` one
- The command is wrapped in `( … &)` so the hook returns immediately instead of waiting for the animation to end
- To uninstall, remove these hooks and delete `~/.dopamine-notify/`

</details>

## Use with Codex

Clone the repository:

```sh
git clone https://github.com/tonkotsuboy/dopamine-notify.git ~/.dopamine-notify
```

Then add the following to `~/.codex/hooks.json`. If you already have hooks for these events, append to their arrays.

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

- Codex asks you to trust new hooks before they run. Open `/hooks` in Codex and trust both
- `echo '{}'` is there because Codex expects JSON on stdout from a `Stop` hook
- Codex plugins can bundle hooks too, but the Codex docs say that only works for plugins installed manually in the Codex desktop app, so this README uses `hooks.json` instead
- This setup follows the [Codex hooks docs](https://learn.chatgpt.com/docs/hooks) and has not been tested on Codex yet

## Use with other agents

Any agent that can run a shell command when it finishes a response can use this. Clone the repository to `~/.dopamine-notify` and have the agent run:

```sh
("$HOME/.dopamine-notify/bin/run.sh" stop </dev/null >/dev/null 2>&1 &)
```

Use `notify` instead of `stop` for permission prompts. Check your agent's docs for where its hooks live and what it expects on stdout.

## Customize

Set these environment variables. For Claude Code, put them in `env` of `~/.claude/settings.json`:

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
- For other agents, set the variables in the hook command itself, for example `DOPAMINE_KID_STOP_STYLE=cyber "$HOME/.dopamine-notify/bin/run.sh" stop`

## License

- Code and sound effects (`sfx.wav` and `sfx-cyber.wav`, synthesized with ffmpeg): MIT ([LICENSE](LICENSE)). See [docs/sound-effects.md](docs/sound-effects.md) for how the sounds were made and why they are MIT
- Font [Dela Gothic One](https://github.com/syakuzen/DelaGothic): SIL Open Font License 1.1 ([OFL.txt](OFL.txt))
- The cyber styles use Hiragino Sans, which ships with macOS and is not included in this repository
