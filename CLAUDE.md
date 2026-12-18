# devenv: working notes for agents

This repo is my Herdr layout `devenv`. It is the source of truth; Herdr reads its own copy in `~/.config/herdr-app`.

## Read first
- `~/.config/herdr-app/AGENTS.md`: Herdr's whole interface as files (layouts, keys, mods, commands). Herdr rewrites it on every start. It's long (about 95 KB), so read the sections you need.
- `~/.config/herdr-app/AGENTS.local.md`: notes on this machine's setup and its history.
- `RECIPE.md`: what this layout shows and how it behaves.

## Workflow
- Edit files here, then run `scripts/sync.sh install`. It copies the layout and mods into Herdr, merges `keys.json` without replacing keys already in use, and runs `herdr-app check` on every mod. Herdr reloads within a second.
- If something was edited inside `~/.config/herdr-app`, run `scripts/sync.sh pull` and review `git diff`.
- Check results: look for `*.error` files in the Herdr home, take a screenshot with `herdr-app shot <file.png>`, and run tests with `node --test mods/<name>/*.test.mjs`.
- Commit and push to https://github.com/DroitXenon/devenv (public). Commits are signed through 1Password, which must be unlocked.

## Rules
- Mods keep their Herdr Power Tools names (spotify-mini, hide-names, powertools-settings, ...). They refer to each other by name, so don't rename them.
- Don't reinstall Power Tools packages over these mods. Upstream is https://github.com/stefanoginella/herdr-powertools (based on commit 5b698f5). Merge upstream changes by hand.
- Database Explorer was removed on purpose.
- `mods/spotify-mini` is "Music Mini": Apple Music (the default) or Spotify, with the source in shared `spotify-mini.source`.
- Keep `LICENSE` and `NOTICE` (Apache 2.0). Add notable changes to `NOTICE`.
- Never commit screenshots of my real window (they show private terminal text). `preview.png` is still the Power Tools placeholder.
- No emoji in files or commit messages.
