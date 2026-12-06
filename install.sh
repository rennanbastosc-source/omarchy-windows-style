#!/usr/bin/env bash
# Liga o Alt+Tab e o maximizar estilo Windows no Hyprland do Omarchy.
# Rode depois de `omarchy plugin add <url> --enable`.
set -euo pipefail

PLUGIN_ID="rennanbastosc.alttab"
PLUGIN_DIR="$HOME/.config/omarchy/plugins/$PLUGIN_ID"
HYPR_CONF="$HOME/.config/hypr/hyprland.lua"
MARK="-- omarchy-windows-style"

[[ -f "$PLUGIN_DIR/manifest.json" ]] || { echo "Plugin não encontrado em $PLUGIN_DIR. Instale antes com: omarchy plugin add <url> --enable" >&2; exit 1; }
[[ -f "$HYPR_CONF" ]] || { echo "Não achei $HYPR_CONF" >&2; exit 1; }

if grep -qF -e "$MARK" "$HYPR_CONF"; then
  echo "Já estava instalado em $HYPR_CONF."
else
  cp "$HYPR_CONF" "$HYPR_CONF.bak.$(date +%s)"
  block="$MARK (início)
dofile(os.getenv(\"HOME\") .. \"/.config/omarchy/plugins/$PLUGIN_ID/hypr/alttab-bindings.lua\")
dofile(os.getenv(\"HOME\") .. \"/.config/omarchy/plugins/$PLUGIN_ID/hypr/maximize.lua\")
$MARK (fim)"
  if grep -q '^require("hypr.bindings")' "$HYPR_CONF"; then
    # Depois dos atalhos do usuário, para que o Alt+Tab prevaleça.
    awk -v block="$block" '{ print } /^require\("hypr.bindings"\)/ { print block }' "$HYPR_CONF" > "$HYPR_CONF.tmp"
    mv "$HYPR_CONF.tmp" "$HYPR_CONF"
  else
    printf '\n%s\n' "$block" >> "$HYPR_CONF"
  fi
  echo "Adicionado a $HYPR_CONF (backup ao lado)."
fi

omarchy plugin enable "$PLUGIN_ID" >/dev/null 2>&1 || true
hyprctl reload >/dev/null
errors=$(hyprctl configerrors)
if [[ -n "$errors" && "$errors" != *"no errors"* ]]; then
  echo "O Hyprland reportou erros na config:" >&2
  echo "$errors" >&2
  exit 1
fi
# O plugin é um serviço: só carrega código novo quando o shell reinicia.
omarchy restart shell >/dev/null 2>&1 || true
echo "Pronto: Alt+Tab e maximizar estilo Windows ativos."
