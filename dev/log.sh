#!/usr/bin/env bash
# Mostra o log do shell do Omarchy (erros de QML aparecem aqui).
log=$(ls -t /run/user/"$(id -u)"/quickshell/by-id/*/log.log 2>/dev/null | head -1)
[[ -n "$log" ]] || { echo "Log do shell não encontrado" >&2; exit 1; }
grep -v "Local plugin changed" "$log" | tail -n "${1:-40}"
