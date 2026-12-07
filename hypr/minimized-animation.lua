-- Janelas minimizadas voltam no lugar certo.
--
-- O workspace especial das minimizadas (special:minimized) herda a animação
-- de deslizar dos especiais do Omarchy (specialWorkspaceIn/Out, "slide").
-- Quando ele aparece e some com janelas dentro (um foco que cai numa janela
-- minimizada, por exemplo), o Hyprland 0.57 dá a cada janela flutuante um
-- deslocamento de desenho, calculado durante a animação, e só o zera quando o
-- workspace em que a janela está anima de novo. A janela restaurada fica
-- presa nesse valor: aparece ~18 px acima do lugar real, por cima da barra, e
-- menus e balões saem cortados. Trocar de workspace e voltar consertava.
--
-- Com "fade" o workspace não desliza, o deslocamento fica zero e nada fica
-- preso. A regra vale quando o workspace é criado: o special:minimized some
-- quando fica vazio e volta com ela.

hl.workspace_rule({ workspace = "special:minimized", animation = "fade" })
