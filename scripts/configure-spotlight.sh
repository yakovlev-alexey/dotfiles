#!/usr/bin/env bash
set -euo pipefail

disabled_shortcut() {
  printf '<dict><key>enabled</key><false/><key>value</key><dict><key>parameters</key><array><integer>32</integer><integer>49</integer><integer>%s</integer></array><key>type</key><string>standard</string></dict></dict>' "$1"
}

# Update only Show Spotlight Search and Show Finder Search.
# Keep their standard bindings available when re-enabled in System Settings.
/usr/bin/defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add \
  64 "$(disabled_shortcut 262144)" \
  65 "$(disabled_shortcut 786432)"
