-- Testbench de puertas: recorre la tabla de verdad completa (4 casos) y comprueba
-- cada salida por separado, para que el mensaje diga QUÉ puerta falla.
-- Es la ESPECIFICACIÓN: si un caso falla, se arregla el diseño, no el testbench.
library ieee;
use ieee.std_logic_1164.all;

entity puertas_tb is
end entity puertas_tb;

architecture sim of puertas_tb is
  constant T : time := 10 ns;   -- duración de cada caso
  signal a, b                : std_logic;
  signal y_and, y_or, y_not  : std_logic;
begin

  dut: entity work.puertas
    port map (a => a, b => b, y_and => y_and, y_or => y_or, y_not => y_not);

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

    -- Aplica un caso de la tabla, espera y comprueba las tres salidas
    procedure probar(va, vb, e_and, e_or, e_not : std_logic) is
    begin
      a <= va;
      b <= vb;
      wait for T;               -- el tiempo solo avanza con wait
      comprobar("y_and", y_and, e_and);
      comprobar("y_or",  y_or,  e_or);
      comprobar("y_not", y_not, e_not);
    end procedure;
  begin
    --      a    b    and  or   not a
    probar('0', '0', '0', '0', '1');
    probar('0', '1', '0', '1', '1');
    probar('1', '0', '0', '1', '0');
    probar('1', '1', '1', '1', '0');
    wait for T;                 -- deja visible el último caso en las ondas

    report "puertas: 4 casos OK";
    std.env.finish;
  end process estimulos;

end architecture sim;
