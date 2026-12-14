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

# Botão "Mostrar área de trabalho" no dock: o atalho de app e o ícone, este
# desenhado nas cores do tema em todos os conjuntos de ícones do Omarchy.
SHOW_DESKTOP="rennanbastosc-show-desktop"
APPS_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
first_time=0
[[ -e "$APPS_DIR/$SHOW_DESKTOP.desktop" ]] || first_time=1
mkdir -p "$APPS_DIR"
ln -sfn "$PLUGIN_DIR/applications/$SHOW_DESKTOP.desktop" "$APPS_DIR/$SHOW_DESKTOP.desktop"
sets=(original)
for dir in "${OMARCHY_PATH:-/usr/share/omarchy}"/icons/*/; do sets+=("$(basename "$dir")"); done
for set in "${sets[@]}"; do
  mkdir -p "$HOME/.config/omarchy/icons/$set"
  ln -sfn "$PLUGIN_DIR/icons/$SHOW_DESKTOP.svg.tpl" "$HOME/.config/omarchy/icons/$set/$SHOW_DESKTOP.svg.tpl"
done
omarchy-theme-set-icons >/dev/null 2>&1 || true
# Fixa no dock só na primeira instalação: se você tirar, continua fora.
if (( first_time )); then
  omarchy dock pin "$SHOW_DESKTOP" >/dev/null 2>&1 || true
fi

# Fonte e emojis: Geist Mono nos terminais (e no herdr, se houver) e emojis
# Noto 3D em todo o sistema. A regra dos emojis vale sempre; a fonte só é
# trocada na primeira instalação, para não desfazer uma escolha sua depois.
FONT="GeistMono Nerd Font"
HERDR_FONT="Geist Mono" # a do herdr já vem embutida nele
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/omarchy-windows-style"
HERDR_SETTINGS="$HOME/.config/herdr-app/settings.json"
omarchy pkg add otf-geist-mono-nerd noto-fonts-emoji-3d
mkdir -p "$HOME/.config/fontconfig/conf.d"
ln -sfn "$PLUGIN_DIR/fontconfig/60-omarchy-windows-style-emoji.conf" "$HOME/.config/fontconfig/conf.d/60-omarchy-windows-style-emoji.conf"
fc-cache >/dev/null 2>&1 || true
if [[ ! -f "$STATE_DIR/fonte-anterior" ]]; then
  mkdir -p "$STATE_DIR"
  {
    echo "omarchy=$(omarchy font current 2>/dev/null || true)"
    if [[ -f "$HERDR_SETTINGS" ]]; then echo "herdr=$(jq -r '.font // empty' "$HERDR_SETTINGS")"; fi
  } > "$STATE_DIR/fonte-anterior"
  omarchy font set "$FONT" >/dev/null
  if [[ -f "$HERDR_SETTINGS" ]]; then
    cp "$HERDR_SETTINGS" "$HERDR_SETTINGS.bak.$(date +%s)"
    jq --arg f "$HERDR_FONT" '.font = $f' "$HERDR_SETTINGS" > "$HERDR_SETTINGS.tmp" && mv "$HERDR_SETTINGS.tmp" "$HERDR_SETTINGS"
  fi
  echo "Fonte $FONT aplicada. Feche todas as janelas do terminal e abra de novo para ver."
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
