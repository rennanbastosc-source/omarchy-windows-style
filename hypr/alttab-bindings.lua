-- Alt+Tab estilo Windows (plugin rennanbastosc.alttab): todas as janelas de
-- todos os workspaces, da mais recente para a mais antiga. Soltar o Alt confirma.
o.rebind("ALT + TAB", "Trocar de janela (estilo Windows)", { ipc = "rennanbastosc.alttab.next" })
o.rebind("ALT + SHIFT + TAB", "Trocar de janela, voltando (estilo Windows)", { ipc = "rennanbastosc.alttab.prev" })

-- Soltar o Alt confirma a troca.
--
-- Cada aviso ao plugin é um comando separado (omarchy-shell), que leva uns
-- 65 ms para chegar. Num Alt+Tab bem rápido, o "soltou o Alt" pode chegar ANTES
-- do "apertou Tab": o plugin ainda não estava aberto, ignora a confirmação, e
-- logo depois abre a tela e fica parado esperando. Por isso o soltar do Alt é
-- acompanhado aqui, pelo evento de teclado, e a confirmação é mandada de novo
-- um pouco depois, desde que o Alt continue solto (se você já começou outro
-- Alt+Tab, não confirma por engano). Confirmar com o plugin fechado não faz
-- nada, então as repetições são inofensivas.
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
  hl.exec_cmd("omarchy-shell rennanbastosc.alttab commit")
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
