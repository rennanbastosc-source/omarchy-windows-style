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

block="$MARK (início)
dofile(os.getenv(\"HOME\") .. \"/.config/omarchy/plugins/$PLUGIN_ID/hypr/init.lua\")
$MARK (fim)"

current=$(awk -v mark="$MARK" 'index($0, mark " (início)") == 1 { on = 1 } on { print } index($0, mark " (fim)") == 1 { on = 0 }' "$HYPR_CONF")
if [[ "$current" == "$block" ]]; then
  echo "Já estava instalado em $HYPR_CONF."
else
  cp "$HYPR_CONF" "$HYPR_CONF.bak.$(date +%s)"
  # Tira um bloco de versão anterior, se houver.
  awk -v mark="$MARK" 'index($0, mark " (início)") == 1 { skip = 1; next } index($0, mark " (fim)") == 1 { skip = 0; next } !skip { print }' "$HYPR_CONF" > "$HYPR_CONF.tmp"
  if grep -q '^require("hypr.bindings")' "$HYPR_CONF.tmp"; then
    # Depois dos atalhos do usuário, para que estes prevaleçam.
    awk -v block="$block" '{ print } /^require\("hypr.bindings"\)/ { print block }' "$HYPR_CONF.tmp" > "$HYPR_CONF.tmp2"
    mv "$HYPR_CONF.tmp2" "$HYPR_CONF"
    rm -f "$HYPR_CONF.tmp"
  else
    printf '\n%s\n' "$block" >> "$HYPR_CONF.tmp"
    mv "$HYPR_CONF.tmp" "$HYPR_CONF"
  fi
  echo "Configurado em $HYPR_CONF (backup ao lado)."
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
echo "Pronto: ajustes estilo Windows ativos."
