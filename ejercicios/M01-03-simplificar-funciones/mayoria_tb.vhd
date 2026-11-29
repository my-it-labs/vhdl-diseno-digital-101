-- Testbench de la función mayoría: prueba los 8 casos posibles (exhaustivo) y comprueba
-- las DOS versiones contra la tabla de verdad y entre sí.
-- Es la ESPECIFICACIÓN: si un caso falla, se arregla el diseño, no el testbench.
library ieee;
use ieee.std_logic_1164.all;

entity mayoria_tb is
end entity mayoria_tb;

architecture sim of mayoria_tb is
  constant T : time := 10 ns;   -- duración de cada caso
  signal a, b, c                : std_logic;
  signal m_canonica, m_simple   : std_logic;
begin

  canonica: entity work.mayoria_canonica port map (a => a, b => b, c => c, m => m_canonica);
  simple:   entity work.mayoria_simple   port map (a => a, b => b, c => c, m => m_simple);

  estimulos: process
    -- Aplica un caso y comprueba las dos versiones contra lo esperado y entre sí
    procedure probar(va, vb, vc, esperado : std_logic) is
      constant caso : string := "a=" & to_string(va) & " b=" & to_string(vb) & " c=" & to_string(vc);
    begin
      a <= va;
      b <= vb;
      c <= vc;
      wait for T;
      assert m_canonica = esperado
        report caso & ": se esperaba m=" & to_string(esperado)
             & " pero mayoria_canonica da m=" & to_string(m_canonica)
        severity error;
      assert m_simple = esperado
        report caso & ": se esperaba m=" & to_string(esperado)
             & " pero mayoria_simple da m=" & to_string(m_simple)
        severity error;
      assert m_canonica = m_simple
        report caso & ": las dos versiones no coinciden (canonica="
             & to_string(m_canonica) & ", simple=" & to_string(m_simple) & ")"
        severity error;
    end procedure;
  begin
    --      a    b    c    m     (cuántos unos)
    probar('0', '0', '0', '0');  -- 0
    probar('0', '0', '1', '0');  -- 1
    probar('0', '1', '0', '0');  -- 1
    probar('0', '1', '1', '1');  -- 2
    probar('1', '0', '0', '0');  -- 1
    probar('1', '0', '1', '1');  -- 2
    probar('1', '1', '0', '1');  -- 2
    probar('1', '1', '1', '1');  -- 3
    wait for T;                 -- deja visible el último caso en las ondas

    report "mayoria: 8 casos OK (canonica = simple = tabla)";
    std.env.finish;
  end process estimulos;

end architecture sim;
