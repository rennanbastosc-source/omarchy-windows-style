-- Super estilo Windows: tocar e soltar só o Super abre/fecha a tela de apps
-- do Omarchy (a mesma de Super + Alt + Espaço).
--
-- Um atalho de soltar ("SUPER + Super_L", release) não dispara de forma
-- confiável aqui, então o toque é reconhecido pelos eventos de teclado: abre
-- só se nenhuma outra tecla foi apertada enquanto o Super estava baixo
-- (Super + Enter, Super + 1... seguem normais) e se o Super foi solto logo
-- (segurar, como ao arrastar janela com Super + mouse, não abre).

local SUPER_KEYCODES = { [133] = true, [134] = true } -- Super_L, Super_R (xkb)
local MAX_TAP_MS = 600

local armed = false
local generation = 0

local function toggle_apps()
  hl.exec_cmd("omarchy-shell omarchy.dock apps")
end

hl.on("input.keyboard.key", function(keycode, _, state)
  local pressed = state == 1 or state == true

  if SUPER_KEYCODES[keycode] then
    if pressed then
      if not armed then
        armed = true
        generation = generation + 1
        local mine = generation
        hl.timer(function()
          if generation == mine then armed = false end
        end, { type = "oneshot", timeout = MAX_TAP_MS })
      end
    elseif armed then
      armed = false
      toggle_apps()
    end
  elseif pressed then
    -- Qualquer outra tecla durante o aperto vira atalho, não toque.
    armed = false
  end
end)
