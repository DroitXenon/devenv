# devenv

A personal [Herdr](https://herdr.dev) layout for working with coding agents: agent usage and limits in the sidebar, spaces in folders, an agents list, a file editor, project search, a Git panel with word-level diffs, and a music player for Apple Music or Spotify in the status bar.

![devenv](preview.png)

It started as a copy of [Herdr Power Tools](https://github.com/stefanoginella/herdr-powertools) by Stefano Ginella (upstream commit `5b698f5`, 2026-12-16). From there:

- Database Explorer is removed.
- Spotify Mini is now Music Mini, which controls Apple Music (the default) or Spotify.

See [RECIPE.md](RECIPE.md) for the full description and [NOTICE](NOTICE) for credits.

## Layout of this repo

| Path | What it is |
|---|---|
| `layouts/devenv.json` | the layout |
| `mods/<name>/` | the 22 mods it uses (the folder names are the mod names Herdr loads) |
| `themes/devenv.json` | the layout's dark theme: Herdr's graphite with true-black terminals |
| `keys.json` | the shortcuts the mods expect |
| `scripts/sync.sh` | copies between this repo and the Herdr app |
| `docs/tests/` | the test host used by the mods' `*.test.mjs` |

## Install

Start Herdr once. Then, from this repo:

```sh
scripts/sync.sh install
herdr-app do layout.switch '{"name":"devenv"}'
```

`install` copies the layout, its theme and mods into `~/.config/herdr-app` (or `$HERDR_APP_HOME`). It merges `keys.json` without replacing a key you already use, and lists any conflicts. Then it runs `herdr-app check` on every mod.

Needs macOS, Node.js 18+, git, ripgrep (`rg`), and `gh` for GitHub marks. Docker is used for space container controls. Music Mini needs Apple Music or Spotify; macOS asks once for Automation permission.

## Making changes

The repo is the source of truth.

- **Edit here, then install:** `scripts/sync.sh install` and Herdr reloads within a second.
- **Edit live in Herdr, then pull:** change files under `~/.config/herdr-app`, then run `scripts/sync.sh pull` and review `git diff`.
- **Add a mod:** create `mods/<name>/` (or copy it in and pull). The sync scripts work from the folders under `mods/`.

Run a mod's tests with `node --test mods/<name>/*.test.mjs`.

Updates from Herdr Power Tools are not applied automatically. To take one, diff the upstream `packages/<name>/mods/<name>/` against `mods/<name>/` and merge it by hand.

## Share on herdr.dev

Push to a public GitHub repo and add the topic `herdr-layout`. It appears at herdr.dev/layouts within the hour.

## License

Apache License 2.0. See [LICENSE](LICENSE) and [NOTICE](NOTICE).
