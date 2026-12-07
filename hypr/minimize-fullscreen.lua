-- Tela cheia estilo Windows: um app em tela cheia (jogos como o Dota 2) é
-- minimizado quando o foco vai para outra janela do mesmo workspace, seja pelo
-- Alt+Tab, por uma notificação ou por um link. É o que o Windows faz com jogos
-- em tela cheia exclusiva.
--
-- Sem isso, o app continua cobrindo a tela atrás da janela nova e o dock fica
-- escondido (o dock some enquanto o workspace tem uma janela em tela cheia).
-- O app minimizado volta pelo Alt+Tab ou pelo dock, ainda em tela cheia.
--
-- Janelas do mesmo programa (diálogos e menus do próprio jogo) não minimizam o
-- app. Janelas fixadas (pinned) também não.

local last = nil -- última janela ativa: { address, pid, workspace }

local function minimize(address, workspace)
  local window = hl.get_window("address:" .. address)
  if not window then
    return
  end
  -- Mesmo esquema do omarchy-hyprland-window-minimize: a tag diz ao dock e
  -- ao Alt+Tab de qual workspace a janela saiu.
  for _, tag in ipairs(window.tags or {}) do
    if tag:match("^omarchy%-minimized%-from%-%d+$") and tag ~= "omarchy-minimized-from-" .. workspace then
      hl.dispatch(hl.dsp.window.tag({ tag = "-" .. tag, window = window }))
    end
  end
  hl.dispatch(hl.dsp.window.tag({ tag = "+omarchy-minimized-from-" .. workspace, window = window }))
  hl.dispatch(hl.dsp.window.move({ workspace = "special:minimized", follow = false, window = window }))
end

hl.on("window.active", function(window)
  if not window or not window.address then
    return -- foco numa camada (Alt+Tab, menu, dock): não é troca de janela
  end
  local previous = last
  local ws = window.workspace and window.workspace.id
  last = { address = window.address, pid = window.pid, workspace = ws }

  if not previous or previous.address == window.address or not ws or ws < 1 or previous.workspace ~= ws then
    return
  end
  if previous.pid and previous.pid == window.pid then
    return
  end

  local old = hl.get_window("address:" .. previous.address)
  if not old or old.pinned or (old.fullscreen or 0) < 2 then
    return
  end
  if not old.workspace or old.workspace.id ~= ws then
    return
  end
  minimize(previous.address, ws)
end)
