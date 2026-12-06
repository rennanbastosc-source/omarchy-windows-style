#!/usr/bin/env bash
# Desfaz o install.sh: volta o Alt+Tab e o maximizar padrão do Omarchy.
set -euo pipefail

HYPR_CONF="$HOME/.config/hypr/hyprland.lua"
MARK="-- omarchy-windows-style"

if [[ -f "$HYPR_CONF" ]] && grep -qF -e "$MARK" "$HYPR_CONF"; then
  cp "$HYPR_CONF" "$HYPR_CONF.bak.$(date +%s)"
  awk -v mark="$MARK" 'index($0, mark " (início)") == 1 { skip = 1; next } index($0, mark " (fim)") == 1 { skip = 0; next } !skip { print }' "$HYPR_CONF" > "$HYPR_CONF.tmp"
  mv "$HYPR_CONF.tmp" "$HYPR_CONF"
  hyprctl reload >/dev/null
  echo "Removido de $HYPR_CONF (backup ao lado)."
else
  echo "Nada para remover em $HYPR_CONF."
fi
omarchy plugin disable rennanbastosc.alttab >/dev/null 2>&1 || true
echo "Para apagar o plugin também: omarchy plugin remove rennanbastosc.alttab"
