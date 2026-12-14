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
# Botão "Mostrar área de trabalho" do dock.
SHOW_DESKTOP="rennanbastosc-show-desktop"
omarchy dock unpin "$SHOW_DESKTOP" >/dev/null 2>&1 || true
rm -f "${XDG_DATA_HOME:-$HOME/.local/share}/applications/$SHOW_DESKTOP.desktop"
for link in "$HOME"/.config/omarchy/icons/*/"$SHOW_DESKTOP.svg.tpl"; do
  [[ -L $link ]] && rm -f "$link" && rmdir --ignore-fail-on-non-empty "$(dirname "$link")"
done
omarchy-theme-set-icons >/dev/null 2>&1 || true

# Fonte e emojis: tira a regra dos emojis 3D e devolve as fontes de antes.
rm -f "$HOME/.config/fontconfig/conf.d/60-omarchy-windows-style-emoji.conf"
fc-cache >/dev/null 2>&1 || true
STATE_FILE="${XDG_STATE_HOME:-$HOME/.local/state}/omarchy-windows-style/fonte-anterior"
HERDR_SETTINGS="$HOME/.config/herdr-app/settings.json"
if [[ -f "$STATE_FILE" ]]; then
  old_font=$(sed -n 's/^omarchy=//p' "$STATE_FILE")
  old_herdr=$(sed -n 's/^herdr=//p' "$STATE_FILE")
  if [[ -n "$old_font" ]]; then omarchy font set "$old_font" >/dev/null 2>&1 || true; fi
  if [[ -f "$HERDR_SETTINGS" ]] && grep -q '^herdr=' "$STATE_FILE"; then
    if [[ -n "$old_herdr" ]]; then
      jq --arg f "$old_herdr" '.font = $f' "$HERDR_SETTINGS" > "$HERDR_SETTINGS.tmp"
    else
      jq 'del(.font)' "$HERDR_SETTINGS" > "$HERDR_SETTINGS.tmp"
    fi
    mv "$HERDR_SETTINGS.tmp" "$HERDR_SETTINGS"
  fi
  rm -f "$STATE_FILE"
  echo "Fontes de antes devolvidas${old_font:+ ($old_font)}."
fi

omarchy plugin disable rennanbastosc.alttab >/dev/null 2>&1 || true
echo "Para apagar o plugin também: omarchy plugin remove rennanbastosc.alttab"
