-- Janela que recebe o foco por um programa vem para a frente, como no Windows.
--
-- Ao clicar num link, o Omarchy foca o navegador (omarchy-hyprland-focus-app),
-- e o mesmo vale para notificações e outros atalhos. Em workspaces flutuantes,
-- focar não traz a janela para a frente: o cursor pula para o centro dela, mas
-- ela continua atrás da janela de antes.
--
-- Não dá para subir toda janela que ganha foco: com o foco seguindo o mouse,
-- só passar o cursor por cima de outra janela já a focaria e a traria para a
-- frente. A diferença está no cursor: quando um programa foca uma janela, o
-- Hyprland leva o cursor exatamente para o centro dela. Então a janela só sobe
-- se, logo depois de ganhar o foco, o cursor estiver no centro dela.

local CHECK_DELAY_MS = 30
local TOLERANCE = 2

local function cursor_at_center(window)
  local cursor = hl.get_cursor_pos()
  if not cursor or not window.at or not window.size then
    return false
  end
  local cx = window.at.x + window.size.x / 2
  local cy = window.at.y + window.size.y / 2
  return math.abs(cursor.x - cx) <= TOLERANCE and math.abs(cursor.y - cy) <= TOLERANCE
end

hl.on("window.active", function(window)
  if not window or not window.address then
    return
  end
  local address = window.address
  hl.timer(function()
    local current = hl.get_active_window()
    if not current or current.address ~= address or not current.floating then
      return
    end
    if cursor_at_center(current) then
      hl.dispatch(hl.dsp.window.alter_zorder({ mode = "top", window = current }))
    end
  end, { type = "oneshot", timeout = CHECK_DELAY_MS })
end)
