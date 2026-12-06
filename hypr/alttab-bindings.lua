-- Alt+Tab estilo Windows (plugin rennanbastosc.alttab): todas as janelas de
-- todos os workspaces, da mais recente para a mais antiga. Soltar o Alt confirma.
o.rebind("ALT + TAB", "Trocar de janela (estilo Windows)", { ipc = "rennanbastosc.alttab.next" })
o.rebind("ALT + SHIFT + TAB", "Trocar de janela, voltando (estilo Windows)", { ipc = "rennanbastosc.alttab.prev" })
o.bind("ALT + Alt_L", nil, { ipc = "rennanbastosc.alttab.commit" },
  { release = true, transparent = true, ignore_mods = true, non_consuming = true })
