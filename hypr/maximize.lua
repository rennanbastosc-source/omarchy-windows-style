-- Maximizar estilo Windows em workspaces flutuantes.
--
-- O "maximized" do Hyprland é um estado de tela cheia: só uma janela por
-- workspace pode tê-lo, e ele passa de uma janela para outra ao focar, ao
-- maximizar outra ou ao trazer uma de volta da minimização. A janela que perde
-- o estado cai num tamanho antigo, como se a tela fosse dividida.
--
-- Aqui, quando uma janela flutuante é maximizada (botão □, duplo clique na
-- barra de título, SUPER + ALT + F...), o estado do Hyprland é desfeito e a
-- janela só cresce até ocupar a área útil da tela. Fazer de novo devolve o
-- tamanho e a posição de antes. Cada janela guarda o seu próprio estado,
-- então várias podem ficar maximizadas ao mesmo tempo.
--
-- Para desativar, rode uninstall.sh na pasta do plugin.

local BORDER = 2
local TITLEBAR_HEIGHT = 30

local saved = {} -- endereço -> { x, y, w, h } antes de maximizar

local function has_titlebar(window)
  local class = (window.class or ""):lower()
  for _, frameless in ipairs({ "chrom", "brave", "edge", "vivaldi", "helium" }) do
    if class:find(frameless, 1, true) then
      return false
    end
  end
  return true
end

local function maximized_rect(window)
  local monitor = window.monitor
  if not monitor or not monitor.width then
    return nil
  end

  local width = math.floor(monitor.width / monitor.scale)
  local height = math.floor(monitor.height / monitor.scale)
  if (monitor.transform or 0) % 2 == 1 then
    width, height = height, width
  end

  local reserved = monitor.reserved or {}
  local bar = has_titlebar(window) and TITLEBAR_HEIGHT or 0
  local left, top = reserved.left or 0, reserved.top or 0
  local right, bottom = reserved.right or 0, reserved.bottom or 0

  return {
    x = (monitor.x or 0) + left + BORDER,
    y = (monitor.y or 0) + top + bar + BORDER,
    w = width - left - right - BORDER * 2,
    h = height - top - bottom - bar - BORDER * 2,
  }
end

local function place(window, rect)
  hl.dispatch(hl.dsp.window.resize({ x = rect.w, y = rect.h, relative = false, window = window }))
  hl.dispatch(hl.dsp.window.move({ x = rect.x, y = rect.y, relative = false, window = window }))
end

local function fills(window, rect)
  return math.abs(window.size.x - rect.w) <= 4 and math.abs(window.size.y - rect.h) <= 4
    and math.abs(window.at.x - rect.x) <= 4 and math.abs(window.at.y - rect.y) <= 4
end

local function toggle(window)
  local rect = maximized_rect(window)
  if not rect then
    return
  end

  local before = saved[window.address]
  if before and fills(window, rect) then
    saved[window.address] = nil
    place(window, before)
    return
  end

  if fills(window, rect) then
    -- Maximizada desde antes de um reload: volta a um tamanho confortável.
    local w, h = math.min(1100, math.floor(rect.w * 0.64)), math.min(760, math.floor(rect.h * 0.68))
    place(window, { x = rect.x + math.floor((rect.w - w) / 2), y = rect.y + math.floor((rect.h - h) / 2), w = w, h = h })
    return
  end

  saved[window.address] = { x = window.at.x, y = window.at.y, w = window.size.x, h = window.size.y }
  place(window, rect)
end

hl.on("window.fullscreen", function(window)
  -- Deixa o Hyprland terminar de aplicar o estado antes de mexer nele.
  hl.timer(function()
    local current = hl.get_window("address:" .. window.address)
    if not current or not current.floating or (current.fullscreen or 0) ~= 1 then
      return
    end

    hl.dispatch(hl.dsp.window.fullscreen({ mode = "maximized", action = "unset", window = current }))

    hl.timer(function()
      local w = hl.get_window("address:" .. window.address)
      if w and (w.fullscreen or 0) == 0 then
        toggle(w)
      end
    end, { type = "oneshot", timeout = 30 })
  end, { type = "oneshot", timeout = 5 })
end)

hl.on("window.destroy", function(window)
  if window and window.address then
    saved[window.address] = nil
  end
end)
