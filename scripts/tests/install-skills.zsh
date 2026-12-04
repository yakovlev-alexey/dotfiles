#!/usr/bin/env zsh
emulate -LR zsh
set -euo pipefail

root=$(mktemp -d)
trap 'rm -rf "$root"' EXIT
repo="$root/repo"
export DOTFILES_SKILLS_HOME="$root/agents-home"
shared="$DOTFILES_SKILLS_HOME/.agents/skills"
codex="$DOTFILES_SKILLS_HOME/.codex"
cursor="$DOTFILES_SKILLS_HOME/.cursor"

mkdir -p "$repo/scripts" "$repo/ai/skills/personal" "$shared"/{brainstorming,docs,unmanaged} \
  "$codex/skills" "$cursor/skills"
cp "${0:A:h:h}/install-skills" "$repo/scripts/"
touch "$repo/ai/skills/personal/SKILL.md"
ln -s "$shared/docs" "$codex/skills/docs"
ln -s "$shared/brainstorming" "$cursor/skills/brainstorming"
echo '{"skills":[{"name":"docs","path":".agents/skills/docs"}]}' > "$codex/aisuite_generated_artifacts.json"

"$repo/scripts/install-skills"
[[ ! -e "$shared/brainstorming" && ! -L "$cursor/skills/brainstorming" ]]
[[ -d "$shared/docs" && ! -L "$codex/skills/docs" ]]
[[ -d "$shared/unmanaged" && ! -e "$cursor/skills/unmanaged" ]]
[[ -f "$codex/skills/personal/SKILL.md" && -f "$cursor/skills/personal/SKILL.md" ]]

mv "$repo/ai/skills/personal" "$repo/ai/skills/renamed"
"$repo/scripts/install-skills"
[[ ! -e "$shared/personal" && ! -L "$codex/skills/personal" && ! -L "$cursor/skills/personal" ]]
[[ -f "$codex/skills/renamed/SKILL.md" && -d "$shared/docs" && -d "$shared/unmanaged" ]]
