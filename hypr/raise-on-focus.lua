-- Janela que recebe o foco vem para a frente, como no Windows, e o cursor do
-- mouse fica onde está.
--
-- Com click-to-focus (click-to-focus.lua), passar o mouse por cima de uma
-- janela não muda o foco, então toda janela flutuante que recebe foco (clique,
-- Alt+Tab, link ou notificação) pode subir para a frente.
--
-- Se o usuário desligar o click-to-focus (follow_mouse == 1), só passar o
-- cursor por cima de outra janela já a focaria. Nesse modo, a janela só sobe
-- se, ao ganhar o foco, ela NÃO for a janela de cima embaixo do cursor
-- (incluindo borda e barra de título, para não subir ao passar pela moldura).

hl.config({ cursor = { no_warps = true } })

local CHECK_DELAY_MS = 30
local TITLEBAR_HEIGHT = 30

local function frame_padding(window)
  local border = (hl.get_config("general.border_size") or 0) + (hl.get_config("general.extend_border_grab_area") or 0)
  local titlebar = (window.floating and o.has_tag(window, "omarchy-titlebar")) and TITLEBAR_HEIGHT or 0
  return border, border + titlebar
end

local function contains(window, point)
  if not window.at or not window.size then
    return false
  end
  local side, top = frame_padding(window)
  return point.x >= window.at.x - side and point.x < window.at.x + window.size.x + side
    and point.y >= window.at.y - top and point.y < window.at.y + window.size.y + side
end

-- hl.get_windows() vem na ordem de empilhamento: a última é a de cima.
local function top_window_under_cursor()
  local cursor = hl.get_cursor_pos()
  if not cursor then
    return nil
  end
  local windows = hl.get_windows()
  for i = #windows, 1, -1 do
    local w = windows[i]
    if w.mapped and w.visible and not w.hidden and contains(w, cursor) then
      return w
    end
  end
  return nil
end

local function should_raise(current)
  if hl.get_config("input.follow_mouse") ~= 1 then
    return true
  end
  local under = top_window_under_cursor()
  return not under or under.address ~= current.address
end

-- Janela em tela cheia que ganha o foco (Alt+Tab, clique) fica na frente de
-- tudo. Janelas que subiram enquanto ela estava em tela cheia ficam por cima
-- dela e pegam os cliques, mesmo com o foco nela; subir a própria janela não
-- resolve, então as outras do mesmo workspace descem para o fundo.
local function lower_others(current)
  local ws = current.workspace and current.workspace.id
  if not ws then
    return -- workspace especial (id nil): nil == nil pegaria as minimizadas
  end
  for _, w in ipairs(hl.get_windows()) do
    if w.address ~= current.address and not w.pinned and w.workspace and w.workspace.id == ws then
      hl.dispatch(hl.dsp.window.alter_zorder({ mode = "bottom", window = w }))
    end
  end
end

hl.on("window.active", function(window)
  if not window or not window.address then
    return
  end
  local address = window.address
  hl.timer(function()
    local current = hl.get_active_window()
    if not current or current.address ~= address or not current.visible then
      return
    end
    if (current.fullscreen or 0) > 0 then
      lower_others(current)
      return
    end
    if not current.floating then
      return
    end
    -- Workspaces especiais (special:minimized...) vêm com id nil.
    local ws = current.workspace and current.workspace.id
    if not ws or ws < 1 then
      return
    end
    if should_raise(current) then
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
