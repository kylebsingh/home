#!/usr/bin/env bash
# Links this repo into each agent tool's user-level config. Safe to re-run: correct links are kept, and anything
# else in the way is moved to <path>.bak-<timestamp>, never deleted.
set -euo pipefail

readonly repo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
readonly stamp="$(date +%Y%m%d%H%M%S)"

# link TARGET PATH
link() {
  local target="$1" path="$2"

  if [[ "$(readlink "$path" 2>/dev/null)" == "$target" ]]; then
    printf '  ok         %s\n' "${path/#"$HOME"/\~}"
    return
  fi

  mkdir -p "$(dirname "$path")"
  if [[ -e "$path" || -L "$path" ]] && ! rmdir "$path" 2>/dev/null; then
    mv "$path" "$path.bak-$stamp"
    printf '  backed up  %s\n' "${path/#"$HOME"/\~}.bak-$stamp"
  fi

  ln -s "$target" "$path"
  printf '  linked     %s -> %s\n' "${path/#"$HOME"/\~}" "${target/#"$HOME"/\~}"
}

link "$repo" ~/.agents

# Claude Code. It syncs claude.ai skills into ~/.claude/skills/synced; move them into the linked folder (gitignored).
if [[ -d ~/.claude/skills/synced && ! -L ~/.claude/skills && ! -e "$repo/skills/synced" ]]; then
  mv ~/.claude/skills/synced "$repo/skills/"
fi
link ~/.agents/AGENTS.md ~/.claude/CLAUDE.md
link ~/.agents/skills    ~/.claude/skills

# Codex. It reads ~/.agents/skills on its own.
link ~/.agents/AGENTS.md ~/.codex/AGENTS.md

# Antigravity.
link ~/.agents/AGENTS.md ~/.gemini/AGENTS.md
link ~/.agents/skills    ~/.gemini/config/skills
