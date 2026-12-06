#!/usr/bin/env bash
# Abre a tela do Alt+Tab, tira um print e fecha. Uso: dev/look.sh [arquivo.png]
set -euo pipefail
out="${1:-/tmp/alttab-look.png}"
omarchy-shell rennanbastosc.alttab next
sleep 0.6
grim "$out"
omarchy-shell rennanbastosc.alttab cancel
echo "$out"
