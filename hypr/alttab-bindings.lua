-- Alt+Tab estilo Windows (plugin rennanbastosc.alttab): todas as janelas de
-- todos os workspaces, da mais recente para a mais antiga. Soltar o Alt confirma.
--
-- Os atalhos vão pelos atalhos globais que o plugin registra (GlobalShortcut no
-- Service.qml): chegam na hora e na ordem, sem abrir um processo por tecla.
o.rebind("ALT + TAB", "Trocar de janela (estilo Windows)", hl.dsp.global("rennanbastosc-alttab:next"))
o.rebind("ALT + SHIFT + TAB", "Trocar de janela, voltando (estilo Windows)", hl.dsp.global("rennanbastosc-alttab:prev"))

-- A tela do Alt+Tab aparece e some na hora, sem a animação de fade das camadas
-- do Hyprland (que leva uns 300 ms), como no Windows.
hl.layer_rule({ match = { namespace = "^rennanbastosc-alttab$" }, no_anim = true })

-- Soltar o Alt confirma a troca.
--
-- O soltar do Alt é acompanhado pelo evento de teclado. Se a confirmação se
-- perder (por exemplo, a tela abriu no exato momento em que o Alt foi solto),
-- ela é mandada de novo um pouco depois, desde que o Alt continue solto: se você
-- já começou outro Alt+Tab, não confirma por engano. Confirmar com o plugin
-- fechado não faz nada, então as repetições são inofensivas.
--
-- Os eventos de tecla chegam duas vezes (teclado virtual do fcitx5), então o
-- estado é guardado por tecla e as ações só acontecem na mudança de estado.

local ALT_KEYCODES = { [64] = true, [108] = true } -- Alt_L, Alt_R (xkb)
local TAB_KEYCODE = 23
local RETRY_MS = { 150, 400 }

local alt_down = {}
local tab_used = false

local function alt_held()
  return next(alt_down) ~= nil
end

local function commit()
  hl.dispatch(hl.dsp.global("rennanbastosc-alttab:commit"))
end

hl.on("input.keyboard.key", function(keycode, _, state)
  local pressed = state == 1 or state == true
  if ALT_KEYCODES[keycode] then
    if pressed then
      alt_down[keycode] = true
      return
    end
    if not alt_down[keycode] then
      return -- evento repetido
    end
    alt_down[keycode] = nil
    if alt_held() or not tab_used then
      return
    end
    tab_used = false
    commit()
    for _, delay in ipairs(RETRY_MS) do
      hl.timer(function()
        if not alt_held() then
          commit()
        end
      end, { type = "oneshot", timeout = delay })
    end
  elseif keycode == TAB_KEYCODE and pressed and alt_held() then
    tab_used = true
  end
end)
