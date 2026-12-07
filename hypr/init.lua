-- Ponto de entrada do omarchy-windows-style, carregado pelo hyprland.lua
-- (bloco criado pelo install.sh). Cada função fica num arquivo próprio.
local dir = os.getenv("HOME") .. "/.config/omarchy/plugins/rennanbastosc.alttab/hypr/"

dofile(dir .. "alttab-bindings.lua") -- Alt+Tab com todas as janelas
dofile(dir .. "maximize.lua")        -- maximizar que mantém o tamanho
dofile(dir .. "super-apps.lua")      -- Super sozinho abre/fecha a tela de apps
dofile(dir .. "click-to-focus.lua")  -- foco só muda ao clicar (não ao passar o mouse)
dofile(dir .. "raise-on-focus.lua")  -- janela focada por clique/link/notificação vem para a frente
dofile(dir .. "minimize-fullscreen.lua") -- app em tela cheia minimiza ao perder o foco
dofile(dir .. "show-desktop.lua")    -- mostrar área de trabalho (ícone no dock)
dofile(dir .. "minimized-animation.lua") -- minimizadas não voltam deslocadas
