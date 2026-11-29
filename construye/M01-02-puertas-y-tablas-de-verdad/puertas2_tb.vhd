-- Testbench de puertas2: la tabla de verdad de NAND, NOR, XOR y XNOR (4 casos),
-- con un mensaje por salida que dice qué se esperaba y qué da el circuito.
-- Es la ESPECIFICACIÓN: si un caso falla, se arregla el diseño, no el testbench.
library ieee;
use ieee.std_logic_1164.all;

entity puertas2_tb is
end entity puertas2_tb;

architecture sim of puertas2_tb is
  constant T : time := 10 ns;   -- duración de cada caso
  signal a, b                          : std_logic;
  signal y_nand, y_nor, y_xor, y_xnor  : std_logic;
begin

  dut: entity work.puertas2
    port map (a => a, b => b,
              y_nand => y_nand, y_nor => y_nor, y_xor => y_xor, y_xnor => y_xnor);

  estimulos: process
    -- Comprueba UNA salida y, si no coincide, dice cuál, qué se esperaba y qué da el circuito
    procedure comprobar(nombre : string; obtenido, esperado : std_logic) is
    begin
      assert obtenido = esperado
        report "a=" & to_string(a) & " b=" & to_string(b)
             & ": se esperaba " & nombre & "=" & to_string(esperado)
             & " pero el circuito da " & nombre & "=" & to_string(obtenido)
        severity error;
    end procedure;

    -- Aplica un caso de la tabla, espera y comprueba las cuatro salidas
    procedure probar(va, vb, e_nand, e_nor, e_xor, e_xnor : std_logic) is
    begin
      a <= va;
      b <= vb;
      wait for T;
      comprobar("y_nand", y_nand, e_nand);
      comprobar("y_nor",  y_nor,  e_nor);
      comprobar("y_xor",  y_xor,  e_xor);
      comprobar("y_xnor", y_xnor, e_xnor);
    end procedure;
  begin
    --      a    b    nand nor  xor  xnor
    probar('0', '0', '1', '1', '0', '1');
    probar('0', '1', '1', '0', '1', '0');
    probar('1', '0', '1', '0', '1', '0');
    probar('1', '1', '0', '0', '0', '1');
    wait for T;                 -- deja visible el último caso en las ondas

    report "puertas2: 4 casos OK";
    std.env.finish;
  end process estimulos;

end architecture sim;
