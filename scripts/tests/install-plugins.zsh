#!/usr/bin/env zsh
emulate -LR zsh
set -euo pipefail

root=$(mktemp -d)
trap 'rm -rf "$root"' EXIT
repo=${0:A:h:h:h}
export HOME="$root" PATH="$root:$PATH" DOTFILES_PROFILE=macos
export url=$(jq -er '."context-mode".source' "$repo/ai/plugins/plugins.json")
rg -Fxq "source = \"$url\"" "$repo/codex/config.macos.template.toml"
cat > "$root/codex" <<'STUB'
#!/usr/bin/env zsh
set -eu
case "$*" in
  'plugin marketplace list --json')
    if [[ -f "$HOME/source" ]]; then
      jq -n --arg url "$(<"$HOME/source")" '{marketplaces:[{name:"context-mode",marketplaceSource:{source:$url}}]}'
    else
      echo '{"marketplaces":[]}'
    fi ;;
  "plugin marketplace add $url")
    [[ ! -e "$HOME/source" ]] || exit 1
    print "$url" > "$HOME/source" ;;
  'plugin list --marketplace context-mode --json')
    if [[ -e "$HOME/installed" ]]; then
      echo '{"installed":[{"pluginId":"context-mode@context-mode"}]}'
    else
      echo '{"installed":[]}'
    fi ;;
  'plugin add context-mode@context-mode')
    [[ -e "$HOME/source" && ! -e "$HOME/installed" ]] || exit 1
    touch "$HOME/installed" ;;
  *) exit 1 ;;
esac
STUB
chmod +x "$root/codex"
installer="$repo/scripts/install-plugins"
DOTFILES_PROFILE=wsl "$installer"
[[ ! -e "$root/source" ]]
"$installer"
[[ -e "$root/installed" ]]
"$installer"
print 'unexpected' > "$root/source"
if "$installer" 2>/dev/null; then exit 1; fi
