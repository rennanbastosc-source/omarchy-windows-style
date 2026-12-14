# omarchy-windows-style

Ajustes estilo Windows para o [Omarchy](https://omarchy.org/) (Hyprland), para quem está vindo do Windows:

- **Alt+Tab com todas as janelas.** Mostra as janelas de **todos os workspaces**, da usada mais recentemente para a menos recente, com miniaturas. Um toque rápido volta para a janela anterior. Segurando o Alt, cada Tab avança (Shift+Tab volta), e soltar o Alt vai para a janela escolhida, trocando de workspace se precisar. Janelas minimizadas também aparecem e voltam ao serem escolhidas.
- **Maximizar que mantém o tamanho.** O "maximizado" do Hyprland só permite uma janela maximizada por workspace e passa esse estado de uma janela para outra, então as janelas mudam de tamanho sozinhas. Aqui, em workspaces flutuantes, maximizar (botão □, duplo clique na barra de título, Super+Alt+F) só faz a janela ocupar a tela. Maximizar de novo devolve o tamanho e a posição de antes. Várias janelas podem ficar maximizadas ao mesmo tempo.
- **Super abre os apps.** Tocar e soltar só o Super abre e fecha a tela de apps do Omarchy (a mesma de Super+Alt+Espaço), como o menu Iniciar. Super com qualquer outra tecla, ou arrastando janela, continua funcionando como antes.
- **Foco só ao clicar.** Passar o mouse por cima de outra janela não muda mais o foco nem traz janelas para a frente sozinho — é preciso clicar para focar e subir a janela, mantendo a rolagem do mouse sobre janelas inativas (como no Windows).
- **Janela aberta por link vem para a frente.** Ao clicar num link, numa notificação ou em algo que abre outra janela, o Omarchy foca essa janela mas a deixa atrás da atual. Aqui ela vem para a frente, como no Windows. Se o navegador abrir o link numa janela diferente da que o Omarchy focou (outra janela dele, ou quando o foco ia parar num web app), o foco vai para a janela onde o link abriu.
- **O mouse não se move sozinho.** O Omarchy leva o cursor para o centro de toda janela que recebe foco sem ser pelo mouse: ao clicar num link, numa notificação, ao trocar de janela ou de workspace pelo teclado. Aqui o cursor fica sempre onde você deixou, como no Windows.
- **Tela cheia como no Windows.** Um app em tela cheia (como um jogo) fica na frente das outras janelas quando volta a ter foco, e é minimizado quando o foco vai para outra janela, deixando o dock livre. Ele volta em tela cheia pelo Alt+Tab ou pelo dock.
- **Mostrar área de trabalho.** Um ícone fixado no dock minimiza todas as janelas do workspace com um clique e as traz de volta com outro, como o botão do canto da barra de tarefas do Windows. Se outra janela for aberta ou focada no meio tempo, o clique seguinte minimiza de novo. O ícone segue as cores do tema; para tirá-lo do dock, use o botão direito nele.
- **Fonte Geist Mono e emojis 3D.** Os terminais do Omarchy (Ghostty, foot, Alacritty, Kitty) passam a usar a Geist Mono (versão Nerd Font, com os ícones do prompt), e os emojis do sistema todo passam a ser os Noto 3D, com volume e sombra. Se o [herdr](https://herdr.dev) estiver instalado, ele recebe a mesma fonte. A fonte só é trocada na primeira instalação: se depois você escolher outra com `omarchy font set`, as atualizações não mexem nela. A regra dos emojis fica em `~/.config/fontconfig/conf.d/`, onde o `omarchy font set` não apaga.

## Instalação

Precisa do Omarchy com a config do Hyprland em Lua (testado com Hyprland 0.57). Rode no terminal:

```bash
omarchy plugin add https://github.com/rennanbastosc-source/omarchy-windows-style.git --enable
~/.config/omarchy/plugins/rennanbastosc.alttab/install.sh
```

1. O primeiro comando baixa o plugin para `~/.config/omarchy/plugins/rennanbastosc.alttab` e o ativa no shell do Omarchy.
2. O `install.sh` liga as funções no Hyprland. Ele acrescenta um bloco de uma linha em `~/.config/hypr/hyprland.lua`, logo depois de `require("hypr.bindings")`, e antes de mudar faz backup do arquivo ao lado dele (`hyprland.lua.bak.<número>`). No fim, recarrega o Hyprland e reinicia o shell do Omarchy (a barra pisca uma vez).

Na primeira instalação ele também instala os pacotes `otf-geist-mono-nerd` e `noto-fonts-emoji-3d` (pede a senha do `sudo` se faltar algum) e troca a fonte. O Ghostty só carrega a fonte nova depois que **todas** as janelas dele são fechadas e abertas de novo.

Ao terminar, aparece `Pronto: ajustes estilo Windows ativos.` Para conferir, aperte Alt+Tab ou toque no Super.

## Atualização

```bash
omarchy plugin update rennanbastosc.alttab
~/.config/omarchy/plugins/rennanbastosc.alttab/install.sh
```

1. O `omarchy plugin update` mostra o que mudou e pergunta se quer aplicar.
2. Rode o `install.sh` depois de **toda** atualização. Ele pode ser rodado quantas vezes quiser: se não houver nada para mudar, só recarrega o Hyprland e reinicia o shell, que é o necessário para carregar o código novo. Se você instalou uma versão antiga (que ainda não tinha o Super), ele também troca o bloco antigo do `hyprland.lua` pelo novo.

Para ver qual versão está instalada: `git -C ~/.config/omarchy/plugins/rennanbastosc.alttab log --oneline -1`.

## Desinstalação

```bash
~/.config/omarchy/plugins/rennanbastosc.alttab/uninstall.sh
omarchy plugin remove rennanbastosc.alttab
```

O `uninstall.sh` tira o bloco do `hyprland.lua` (com backup) e devolve o Alt+Tab, o maximizar e o Super ao padrão do Omarchy. Também tira a regra dos emojis 3D e devolve as fontes que você usava antes de instalar (no Omarchy e no herdr). Os pacotes de fonte continuam instalados. O `omarchy plugin remove` apaga a pasta do plugin.

## Problemas

- **Alt+Tab ou Super não fazem nada:** rode o `install.sh` de novo e veja se ele mostra algum erro do Hyprland. Confira também se o plugin está ativo: `omarchy plugin list | grep alttab` deve dizer `enabled`.
- **Quero desligar só uma função:** em `~/.config/omarchy/plugins/rennanbastosc.alttab/hypr/init.lua`, comente (com `--`) a linha da função e rode `hyprctl reload`. Antes de atualizar, desfaça essa mudança com `git -C ~/.config/omarchy/plugins/rennanbastosc.alttab checkout hypr/init.lua`; com ela, a atualização não consegue ser aplicada.

## Dicas

- Navegadores Chromium (Chrome, Brave, Edge) ficam sem a barra de título do Omarchy, porque desenham o próprio cabeçalho. Para ter minimizar, maximizar e fechar neles, ative "Usar barra de título e bordas do sistema" em `chrome://settings/appearance`.
- O plugin é um serviço do shell: depois de editar os arquivos dele, rode `omarchy restart shell`.

## Arquivos

| Arquivo | O que faz |
|---|---|
| `manifest.json`, `Service.qml`, `i18n/` | Plugin do shell do Omarchy: a tela do Alt+Tab |
| `hypr/init.lua` | Ponto de entrada: carrega os arquivos abaixo |
| `hypr/alttab-bindings.lua` | Liga Alt+Tab, Shift+Alt+Tab e o soltar do Alt ao plugin |
| `hypr/maximize.lua` | Maximizar estilo Windows em workspaces flutuantes |
| `hypr/super-apps.lua` | Super sozinho abre/fecha a tela de apps |
| `hypr/click-to-focus.lua` | Foco só muda ao clicar (mantém rolagem ao passar o mouse) |
| `hypr/raise-on-focus.lua` | Janela focada por clique, link ou notificação vem para a frente; o cursor não é mais levado ao centro da janela |
| `hypr/minimize-fullscreen.lua` | App em tela cheia minimiza ao perder o foco |
| `hypr/show-desktop.lua`, `applications/`, `icons/` | Mostrar área de trabalho: a função, o atalho fixado no dock e o ícone (template nas cores do tema) |
| `fontconfig/` | Regra que faz os emojis Noto 3D vencerem os chapados (ligada em `~/.config/fontconfig/conf.d/`) |
| `install.sh`, `uninstall.sh` | Ligam e desligam o `hypr/init.lua` na config do Hyprland. Para atualizar uma instalação antiga, rode o `install.sh` de novo |
| `dev/` | Scripts de desenvolvimento: `reload.sh`, `test.sh`, `look.sh`, `log.sh` |

Testado com Hyprland 0.57 (config em Lua) no Omarchy.

## Desenvolvimento

Para editar e ver o resultado na hora, ligue o plugin instalado a um clone:

```bash
git clone https://github.com/rennanbastosc-source/omarchy-windows-style.git ~/Documents/omarchy-windows-style
ln -s ~/Documents/omarchy-windows-style ~/.config/omarchy/plugins/rennanbastosc.alttab
~/Documents/omarchy-windows-style/install.sh
```

Depois de editar, rode `dev/reload.sh` (o shell precisa reiniciar para carregar o plugin) e `dev/test.sh`. Mais detalhes em [CLAUDE.md](CLAUDE.md).

## Licença

MIT
