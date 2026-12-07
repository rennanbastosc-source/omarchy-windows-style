-- Mostrar área de trabalho, como o botão do canto da barra de tarefas do
-- Windows, aqui como um ícone fixado no dock (applications/ e install.sh).
--
-- Um clique minimiza todas as janelas do workspace da frente. Outro clique as
-- traz de volta, na mesma ordem de empilhamento e com o foco onde estava.
-- Como no Windows, se outra janela for aberta ou focada no meio tempo, o
-- segundo clique minimiza de novo em vez de restaurar.
--
-- O ícone chama: hyprctl eval "rennanbastosc_show_desktop()"

local saved = nil -- { workspace, addresses (de baixo para cima), active }
local restoring = false

local function is_minimized(w)
  return w.workspace and w.workspace.name == "special:minimized"
end

-- Mesmo esquema do omarchy-hyprland-window-minimize: a tag diz ao dock e ao
-- Alt+Tab de qual workspace a janela saiu.
local function minimize(w, ws)
  for _, tag in ipairs(w.tags or {}) do
    if tag:match("^omarchy%-minimized%-from%-%d+$") and tag ~= "omarchy-minimized-from-" .. ws then
      hl.dispatch(hl.dsp.window.tag({ tag = "-" .. tag, window = w }))
    end
  end
  hl.dispatch(hl.dsp.window.tag({ tag = "+omarchy-minimized-from-" .. ws, window = w }))
  hl.dispatch(hl.dsp.window.move({ workspace = "special:minimized", follow = false, window = w }))
end

local function current_workspace()
  local ws = hl.get_active_workspace()
  return ws and ws.id
end

local function hide_all(ws)
  local active = hl.get_active_window()
  local addresses = {}
  -- hl.get_windows() vem na ordem de empilhamento: a última é a de cima.
  for _, w in ipairs(hl.get_windows()) do
    if w.mapped and not w.pinned and w.workspace and w.workspace.id == ws then
      table.insert(addresses, w.address)
      minimize(w, ws)
    end
  end
  if #addresses == 0 then
    return
  end
  saved = {
    workspace = ws,
    addresses = addresses,
    active = active and active.workspace and active.workspace.id == ws and active.address or nil,
  }
  hl.dispatch(hl.dsp.focus({ workspace = tostring(ws) }))
end

local function restore_all()
  local s = saved
  saved = nil
  restoring = true
  local focus_target = nil
  for _, address in ipairs(s.addresses) do
    local w = hl.get_window("address:" .. address)
    if w and is_minimized(w) then
      hl.dispatch(hl.dsp.window.move({ workspace = tostring(s.workspace), follow = false, window = w }))
      hl.dispatch(hl.dsp.window.alter_zorder({ mode = "top", window = w }))
      focus_target = w
    end
  end
  local active = s.active and hl.get_window("address:" .. s.active)
  if active and active.workspace and active.workspace.id == s.workspace then
    focus_target = active
  end
  if focus_target then
    hl.dispatch(hl.dsp.focus({ window = focus_target }))
  end
  hl.timer(function() restoring = false end, { type = "oneshot", timeout = 200 })
end

local function has_visible_windows(ws)
  for _, w in ipairs(hl.get_windows()) do
    if w.mapped and not w.pinned and w.workspace and w.workspace.id == ws then
      return true
    end
  end
  return false
end

function rennanbastosc_show_desktop()
  local ws = current_workspace()
  if not ws or ws < 1 then
    return
  end
  if saved and saved.workspace == ws and not has_visible_windows(ws) then
    restore_all()
  else
    hide_all(ws)
  end
end

-- Abrir ou focar uma janela depois de mostrar a área de trabalho esquece o
-- que seria restaurado (o Windows faz o mesmo).
hl.on("window.active", function(window)
  if restoring or not saved or not window or not window.address then
    return
  end
  if window.workspace and window.workspace.id == saved.workspace then
    saved = nil
  end
end)
