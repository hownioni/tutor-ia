#!/usr/bin/env bash
# Maintainer only. Copies the Claude Code files from ~/.claude (the real
# copies) into claude-code/, rebuilds the chat-app skill zips in dist/, and
# shows what changed. It never commits.
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
src="${CLAUDE_HOME:-$HOME/.claude}"

files=(
    skills/check/SKILL.md
    output-styles/tutor.md
    output-styles/ship.md
    learning-mode.md
    hooks/guard-learning-lines.sh
)

for f in "${files[@]}"; do
    mkdir -p "$repo/claude-code/$(dirname -- "$f")"
    cp -- "$src/$f" "$repo/claude-code/$f"
done
chmod +x "$repo/claude-code/hooks/guard-learning-lines.sh"

# One zip per chat skill, with the skill folder at the top level of the zip
# (Claude.ai requires that). Fixed timestamps keep unchanged zips byte-identical.
command -v zip >/dev/null || { echo "sync.sh: zip is required" >&2; exit 1; }
stage=$(mktemp -d)
trap 'rm -rf -- "${stage:?}"' EXIT
mkdir -p "$repo/dist"
for skill in "$repo"/chat/*/*/SKILL.md; do
    [ -f "$skill" ] || continue
    dir=$(dirname -- "$skill")
    lang=$(basename -- "$(dirname -- "$dir")")
    name=$(basename -- "$dir")
    rm -rf -- "${stage:?}/$name"
    cp -r -- "$dir" "$stage/$name"
    find "$stage/$name" -exec touch -d '1980-01-01 00:00:00' {} +
    out="$repo/dist/$lang-$name.zip"
    rm -f -- "${out:?}"
    (cd "$stage" && zip -q -X -D -r "$out" "$name")
done

git -C "$repo" add -N . 2>/dev/null || true
git -C "$repo" diff --stat
