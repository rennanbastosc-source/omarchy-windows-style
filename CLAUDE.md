# omarchy-windows-style — ambiente de desenvolvimento

Responda em português (Brasil).

## Como esta pasta está ligada ao sistema

- `~/.config/omarchy/plugins/rennanbastosc.alttab` é um **link simbólico para esta pasta**: o shell do Omarchy roda o plugin direto daqui.
- `~/.config/hypr/hyprland.lua` tem um bloco `-- omarchy-windows-style` (criado pelo `install.sh`) que faz `dofile` de `hypr/init.lua` por esse link. Editar esses arquivos aqui é editar a config ao vivo.
- Cada função do Hyprland fica num arquivo próprio em `hypr/` e entra com um `dofile` no `hypr/init.lua`. Assim, uma função nova não exige rodar o `install.sh` de novo.

## Ciclo de trabalho

1. Editar.
2. `dev/reload.sh`: valida o plugin, recarrega o Hyprland e **reinicia o shell**. O plugin é um serviço (`keepLoaded`) e não recarrega sozinho ao salvar, mesmo que o log diga "Local plugin changed".
3. `dev/test.sh`: regressão pelo IPC (troca de janelas e tamanhos). Precisa de 2 janelas ou mais abertas.
4. `dev/look.sh`: print da tela do Alt+Tab. `dev/log.sh`: log do shell (erros de QML).

## Pegadinhas já descobertas

- Teclas simuladas (`wtype`) **não** acionam atalhos do Hyprland. Teste pelo IPC: `omarchy-shell rennanbastosc.alttab next|prev|commit|cancel`. Soltar o Alt de verdade só o usuário consegue testar.
- O Hyprland só permite **uma janela maximizada por workspace** e passa esse estado ao focar, maximizar outra janela ou restaurar uma minimizada. Quem perde cai num tamanho antigo de quando estava lado a lado. Por isso existe o `hypr/maximize.lua`, que troca a maximização do Hyprland por um simples redimensionamento.
- A config do Hyprland é em Lua (0.57). Os comandos são em Lua também: `hyprctl dispatch 'hl.dsp.focus({ window = "address:0x..." })'`.
- Endereços: o Quickshell usa `HyprlandToplevel.address` sem `0x`, enquanto o `hyprctl` usa com `0x`. Normalize sempre (`normalizeAddress`).
- Texto vindo de janelas (títulos) deve usar `textFormat: Text.PlainText`.
- Nunca editar `/usr/share/omarchy/` (é do pacote). Ler pode.
- O Super sozinho **não** funciona com atalho de soltar (`release = true` em `SUPER + Super_L`): ele não dispara. O `hypr/super-apps.lua` usa o evento `hl.on("input.keyboard.key", function(keycode, _, state))`, com keycodes xkb (Super_L = 133). Cada tecla chega **duas vezes** (teclado virtual do fcitx5), então a lógica precisa ser idempotente. A tela de apps é `omarchy-shell omarchy.dock apps` (abre e fecha).
- `hl.get_windows()` vem em ordem de empilhamento (a última é a de cima). O `hypr/raise-on-focus.lua` usa isso para saber se o foco veio do mouse (janela de cima embaixo do cursor) ou de um programa. Testar pela linha de comando: `hyprctl eval '...'` roda Lua, mas não mostra retorno; escreva num arquivo.
- Cada atalho `{ ipc = ... }` vira um processo `omarchy-shell` (~65 ms), e processos disparados juntos chegam fora de ordem. Por isso o Alt+Tab usa atalhos globais (`GlobalShortcut` no `Service.qml`, `hl.dsp.global("rennanbastosc-alttab:next|prev|commit")` no Lua): na hora e em ordem. Conferir com `hyprctl globalshortcuts`. O soltar do Alt é acompanhado pelo evento de teclado em `hypr/alttab-bindings.lua`, que repete o `commit` (Alt_L = 64, Alt_R = 108, Tab = 23).
- Na API Lua, janelas em workspace especial (`special:minimized`) têm `workspace.id == nil` (só o `name` vem). Nunca compare `workspace.id` com número sem checar `nil` antes. Dentro de `hl.timer`, não use o objeto `window` recebido pelo evento: ele pode ter perdido os campos (`window.address` vira nil). Guarde o endereço antes e use `hl.get_window("address:" .. address)`. Erros de runtime em callbacks só aparecem na tela (não ficam no `hyprland.log` nem no `hyprctl configerrors`).
- `wtype` usa um keymap próprio (as teclas chegam como keycode 9), então não serve para testar teclas reais pelo keycode.

## Publicação

- Remoto: https://github.com/rennanbastosc-source/omarchy-windows-style (público).
- Só fazer push com o pedido do usuário.
- Antes de commitar, rode `omarchy plugin validate .` e `dev/test.sh`.
