-- Super estilo Windows: tocar e soltar só o Super abre/fecha a tela de apps
-- do Omarchy (a mesma de Super + Alt + Espaço).
--
-- É um atalho de soltar: o Hyprland o ignora quando outra tecla ou botão do
-- mouse é usado enquanto o Super está apertado, então Super + Enter,
-- Super + 1, arrastar janela com Super etc. continuam funcionando.
o.bind("SUPER + Super_L", "Abrir/fechar apps (estilo Windows)", { ipc = "omarchy.dock.apps" }, { release = true })
