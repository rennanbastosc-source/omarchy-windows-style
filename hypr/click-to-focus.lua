-- Foco estilo Windows: passar o mouse por cima de uma janela não muda o foco
-- nem troca a ordem das janelas; é preciso clicar para focar.
--
-- follow_mouse = 2 ("detached") mantém a rolagem do mouse funcionando sobre
-- janelas inativas (como no Windows), mas só move o foco do teclado ao clicar.
-- float_switch_override_focus = 0 evita que o foco pule para a janela sob o
-- cursor ao alternar ou restaurar janelas flutuantes.

hl.config({
  input = {
    follow_mouse = 2,
    float_switch_override_focus = 0,
  },
})
