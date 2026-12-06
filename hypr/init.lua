-- Ponto de entrada do omarchy-windows-style, carregado pelo hyprland.lua
-- (bloco criado pelo install.sh). Cada função fica num arquivo próprio.
local dir = os.getenv("HOME") .. "/.config/omarchy/plugins/rennanbastosc.alttab/hypr/"

dofile(dir .. "alttab-bindings.lua") -- Alt+Tab com todas as janelas
dofile(dir .. "maximize.lua")        -- maximizar que mantém o tamanho
dofile(dir .. "super-apps.lua")      -- Super sozinho abre/fecha a tela de apps
dofile(dir .. "raise-on-focus.lua")  -- janela focada por link/notificação vem para a frente
