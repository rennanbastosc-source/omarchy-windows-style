# omarchy-windows-style

Ajustes estilo Windows para o [Omarchy](https://omarchy.org/) (Hyprland), para quem está vindo do Windows:

- **Alt+Tab com todas as janelas.** Mostra as janelas de **todos os workspaces**, da usada mais recentemente para a menos recente, com miniaturas. Um toque rápido volta para a janela anterior. Segurando o Alt, cada Tab avança (Shift+Tab volta), e soltar o Alt vai para a janela escolhida, trocando de workspace se precisar. Janelas minimizadas também aparecem e voltam ao serem escolhidas.
- **Maximizar que mantém o tamanho.** O "maximizado" do Hyprland só permite uma janela maximizada por workspace e passa esse estado de uma janela para outra, então as janelas mudam de tamanho sozinhas. Aqui, em workspaces flutuantes, maximizar (botão □, duplo clique na barra de título, Super+Alt+F) só faz a janela ocupar a tela. Maximizar de novo devolve o tamanho e a posição de antes. Várias janelas podem ficar maximizadas ao mesmo tempo.
- **Super abre os apps.** Tocar e soltar só o Super abre e fecha a tela de apps do Omarchy (a mesma de Super+Alt+Espaço), como o menu Iniciar. Super com qualquer outra tecla, ou arrastando janela, continua funcionando como antes.

## Instalação

```bash
omarchy plugin add https://github.com/rennanbastosc-source/omarchy-windows-style.git --enable
~/.config/omarchy/plugins/rennanbastosc.alttab/install.sh
```

O `install.sh` acrescenta um bloco de uma linha em `~/.config/hypr/hyprland.lua`, logo depois de `require("hypr.bindings")`. Antes de mudar, faz backup do arquivo ao lado dele. Depois recarrega o Hyprland e reinicia o shell do Omarchy.

## Desinstalação

```bash
~/.config/omarchy/plugins/rennanbastosc.alttab/uninstall.sh
omarchy plugin remove rennanbastosc.alttab
```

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
