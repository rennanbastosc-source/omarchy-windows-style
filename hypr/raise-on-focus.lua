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

-- Link que cai em outra janela do mesmo navegador.
--
-- O Omarchy foca a janela do navegador usada por último, mas o navegador põe o
-- link na janela que ele quer (outra janela dele, às vezes criada na hora) e só
-- a marca como "urgente". O foco fica na janela errada, que pode até ser um web
-- app, porque web apps rodam dentro do navegador. Então: se uma janela fica
-- urgente logo depois de outra janela do MESMO programa (mesmo processo)
-- ganhar o foco, o foco passa para a urgente e ela vem para a frente. Avisos de
-- outros programas (Slack, WhatsApp de outro navegador...) continuam só como
-- aviso, sem roubar o foco.

-- O aviso de urgente pode chegar antes ou depois do foco do Omarchy, então
-- vale nas duas ordens, dentro de uma janela curta de tempo.

local WINDOW_MS = 2000

local function expire_later(slot)
  slot.generation = (slot.generation or 0) + 1
  local mine = slot.generation
  hl.timer(function()
    if slot.generation == mine then
      slot.pid, slot.address = nil, nil
    end
  end, { type = "oneshot", timeout = WINDOW_MS })
end

local recent_focus = {}  -- última janela que ganhou foco: { pid, address }
local recent_urgent = {} -- última janela que ficou urgente: { pid, address }

local function bring(address)
  local window = hl.get_window("address:" .. address)
  if not window then
    return
  end
  hl.dispatch(hl.dsp.focus({ window = window }))
  hl.dispatch(hl.dsp.window.alter_zorder({ mode = "top", window = window }))
end

hl.on("window.active", function(window)
  if not window or not window.pid then
    return
  end
  if recent_urgent.pid == window.pid and recent_urgent.address ~= window.address then
    local target = recent_urgent.address
    recent_urgent.pid, recent_urgent.address = nil, nil
    bring(target)
    return
  end
  recent_focus.pid, recent_focus.address = window.pid, window.address
  expire_later(recent_focus)
end)

hl.on("window.urgent", function(window)
  if not window or not window.pid then
    return
  end
  if recent_focus.pid == window.pid and recent_focus.address ~= window.address then
    recent_focus.pid, recent_focus.address = nil, nil
    bring(window.address)
    return
  end
  recent_urgent.pid, recent_urgent.address = window.pid, window.address
  expire_later(recent_urgent)
end)
