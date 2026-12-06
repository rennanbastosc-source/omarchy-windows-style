#!/usr/bin/env bash
# Aplica as mudanças: valida o plugin, recarrega o Hyprland e reinicia o shell.
# O plugin é um serviço (keepLoaded) e NÃO recarrega sozinho ao salvar.
set -euo pipefail
cd "$(dirname "$0")/.."

omarchy plugin validate . || exit 1
hyprctl reload >/dev/null
errors=$(hyprctl configerrors)
if [[ -n "$errors" && "$errors" != *"no errors"* ]]; then
  echo "Erros na config do Hyprland:" >&2; echo "$errors" >&2; exit 1
fi
omarchy restart shell >/dev/null 2>&1
sleep 3
if omarchy-shell rennanbastosc.alttab cancel >/dev/null 2>&1; then
  echo "OK: Hyprland recarregado e plugin respondendo."
else
  echo "O plugin não respondeu. Veja o log: dev/log.sh" >&2; exit 1
fi
