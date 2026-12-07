#!/usr/bin/env bash
# Teste de regressão pelo IPC do plugin (teclas simuladas não acionam atalhos
# do Hyprland). Verifica que trocar de janela não muda o tamanho de nenhuma.
# Precisa de pelo menos 2 janelas abertas no workspace atual.
set -uo pipefail

sizes() { hyprctl clients -j | jq -c '[.[] | select(.workspace.id >= 1 or .workspace.name == "special:minimized") | {c: .class, a: .address, s: .size, f: .fullscreen}] | sort_by(.a)'; }
active() { hyprctl activewindow -j | jq -r .address; }
ipc() { omarchy-shell rennanbastosc.alttab "$1"; }

fail=0
start=$(active)
before=$(sizes)

# 1. Toque rápido duas vezes: vai para a anterior e volta.
ipc next; ipc commit; sleep 0.6
first=$(active)
ipc next; ipc commit; sleep 0.6
if [[ "$first" == "$start" ]]; then echo "FALHOU: toque rápido não trocou de janela"; fail=1
elif [[ "$(active)" != "$start" ]]; then echo "FALHOU: segundo toque rápido não voltou à janela inicial"; fail=1
else echo "ok: toque rápido alterna entre as duas últimas"; fi

# 2. Com a lista aberta (segurando Alt): dois Tabs.
ipc next; sleep 0.3; ipc next; sleep 0.3; ipc commit; sleep 0.8
echo "ok: dois Tabs com a lista aberta (ativa agora: $(hyprctl activewindow -j | jq -r .class))"

# 3. Cancelar não troca.
cur=$(active); ipc next; sleep 0.3; ipc cancel; sleep 0.4
[[ "$(active)" == "$cur" ]] && echo "ok: Esc/cancelar mantém a janela" || { echo "FALHOU: cancelar trocou de janela"; fail=1; }

after=$(sizes)
if [[ "$before" == "$after" ]]; then echo "ok: nenhum tamanho mudou"
else echo "FALHOU: tamanhos mudaram"; diff <(jq . <<<"$before") <(jq . <<<"$after"); fail=1; fi

# Devolve o foco à janela inicial.
hyprctl dispatch "hl.dsp.focus({ window = \"address:$start\" })" >/dev/null
exit $fail
