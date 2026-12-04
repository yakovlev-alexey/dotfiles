#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "$0")/../.." && pwd)"
fixture=$(mktemp -d)
trap 'rm -rf "$fixture"' EXIT
export DOTFILES_LINKS_HOME="$fixture/live"
mkdir -p "$DOTFILES_LINKS_HOME"
printf '%s\n' 'private-file-content-test-marker' > "$DOTFILES_LINKS_HOME/.zshrc"
ln -s "$fixture/wrong-target" "$DOTFILES_LINKS_HOME/.zprofile"
ln -s "$repo_root/home/bash_profile" "$DOTFILES_LINKS_HOME/.bash_profile"

status=0
"$repo_root/scripts/check-links" > "$fixture/stdout" 2> "$fixture/stderr" || status=$?
[[ $status == 1 && ! -s "$fixture/stdout" ]]
for message in "not a symlink: $DOTFILES_LINKS_HOME/.zshrc" \
               "link mismatch: $DOTFILES_LINKS_HOME/.zprofile" \
               "missing link: $DOTFILES_LINKS_HOME/.bashrc"; do
  grep -Fxq "$message" "$fixture/stderr"
done
if grep -Fq -e 'private-file-content-test-marker' -e "$DOTFILES_LINKS_HOME/.bash_profile" "$fixture/stderr"; then
  exit 1
fi
# Every diagnostic must consist solely of a reason and the path being checked.
while IFS= read -r line; do
  case "$line" in
    "not a symlink: "*|"link mismatch: "*|"missing link: "*) ;;
    *) exit 1 ;;
  esac
  path=${line#*: }
  [[ "$path" == "$DOTFILES_LINKS_HOME/"* && "$path" != *" -> "* ]]
done < "$fixture/stderr"
