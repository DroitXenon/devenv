#!/usr/bin/env bash
# Sync the devenv layout between this repo and the Herdr app.
#
#   scripts/sync.sh install   repo -> Herdr: copy the layout, its theme and mods, merge keys and programs, check every mod
#   scripts/sync.sh pull      Herdr -> repo: copy the layout and mods back after editing them live
#
# The repo is the source of truth. The mods synced are the folders under mods/ here,
# so adding a mod means adding its folder (or copying it in once, then running pull).
set -euo pipefail

REPO="$(cd "$(dirname "$0")/.." && pwd)"
HOME_DIR="${HERDR_APP_HOME:-$HOME/.config/herdr-app}"
LAYOUT=devenv
# Herdr writes its type files into every mod; they never belong in git.
EXCLUDES=(--exclude '*.d.ts' --exclude '.DS_Store' --exclude '*.error' --exclude '*.part')

mods() { find "$REPO/mods" -mindepth 1 -maxdepth 1 -type d -exec basename {} \; | sort; }

[ -d "$HOME_DIR" ] || { echo "Herdr home not found: $HOME_DIR (start Herdr once)" >&2; exit 1; }

case "${1:-}" in
  install)
    cp "$REPO/layouts/$LAYOUT.json" "$HOME_DIR/layouts/$LAYOUT.json"
    # The layout's own dark theme (themes/<layout>.json is offered only on this layout).
    mkdir -p "$HOME_DIR/themes" && cp "$REPO/themes/$LAYOUT.json" "$HOME_DIR/themes/$LAYOUT.json"
    for m in $(mods); do
      mkdir -p "$HOME_DIR/mods/$m"
      rsync -a --delete "${EXCLUDES[@]}" "$REPO/mods/$m/" "$HOME_DIR/mods/$m/"
    done
    # Add the repo's keys where the key is free; never replace one already in use.
    python3 -I - "$HOME_DIR/keys.json" "$REPO/keys.json" <<'EOF'
import json, os, sys
dst, src = sys.argv[1], sys.argv[2]
mine = json.load(open(dst)) if os.path.exists(dst) else {}
added, conflicts = 0, []
for section, keys in json.load(open(src)).items():
    target = mine.setdefault(section, {})
    for key, action in keys.items():
        if key not in target:
            target[key] = action; added += 1
        elif target[key] != action:
            conflicts.append(f"  {section}: {key} is {target[key]} (devenv wants {action})")
if added:
    tmp = dst + ".tmp"
    open(tmp, "w").write(json.dumps(mine, indent=2, ensure_ascii=True) + "\n")
    os.replace(tmp, dst)
print(f"keys: {added} added")
if conflicts:
    print("keys left as they are:"); print("\n".join(conflicts))
EOF
    # Program overrides (the Codex icon without its white tile): add each field not already set.
    python3 -I - "$HOME_DIR/programs.json" "$REPO/programs.json" <<'EOF'
import json, os, sys
dst, src = sys.argv[1], sys.argv[2]
mine = json.load(open(dst)) if os.path.exists(dst) else {}
added = 0
for name, fields in json.load(open(src)).get("programs", {}).items():
    entry = mine.setdefault("programs", {}).setdefault(name, {})
    for k, v in fields.items():
        if k not in entry:
            entry[k] = v; added += 1
if added:
    tmp = dst + ".tmp"
    open(tmp, "w").write(json.dumps(mine, indent=2, ensure_ascii=True) + "\n")
    os.replace(tmp, dst)
print(f"programs: {added} fields added")
EOF
    failed=0
    for m in $(mods); do
      herdr-app check "$HOME_DIR/mods/$m" >/dev/null 2>&1 || { echo "check failed: $m"; herdr-app check "$HOME_DIR/mods/$m" 2>&1 | head -5; failed=1; }
    done
    sleep 1
    errors=$(find "$HOME_DIR" -maxdepth 3 -name '*.error' 2>/dev/null || true)
    [ -n "$errors" ] && { echo "Herdr reported errors:"; for f in $errors; do echo "$f"; cat "$f"; done; failed=1; }
    [ $failed = 0 ] && echo "installed: layout $LAYOUT and $(mods | wc -l | tr -d ' ') mods, all checks passed"
    exit $failed
    ;;
  pull)
    cp "$HOME_DIR/layouts/$LAYOUT.json" "$REPO/layouts/$LAYOUT.json"
    [ -f "$HOME_DIR/themes/$LAYOUT.json" ] && cp "$HOME_DIR/themes/$LAYOUT.json" "$REPO/themes/$LAYOUT.json"
    for m in $(mods); do
      [ -d "$HOME_DIR/mods/$m" ] || { echo "not in Herdr, skipped: $m"; continue; }
      rsync -a --delete "${EXCLUDES[@]}" "$HOME_DIR/mods/$m/" "$REPO/mods/$m/"
    done
    echo "pulled. Review with: git -C \"$REPO\" status"
    ;;
  *)
    echo "usage: $0 install|pull" >&2; exit 2 ;;
esac
