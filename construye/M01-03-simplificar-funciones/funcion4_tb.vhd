-- Testbench de funcion4: prueba las 16 combinaciones de a, b, c, d (exhaustivo).
-- La especificación es la TABLA de verdad, escrita como constante: TABLA(i) es f en la fila i.
-- Comprueba que las dos formas (canónica y simplificada) coinciden con ella en todas las filas.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;       -- to_unsigned: pasar el número de fila a bits

entity funcion4_tb is
end entity funcion4_tb;

architecture sim of funcion4_tb is
  constant T : time := 10 ns;
  -- Fila:                                    0123456789012345
  constant TABLA : std_logic_vector(0 to 15) := "1010010110100101";
  signal a, b, c, d             : std_logic;
  signal f_canonica, f_simple   : std_logic;
begin

  dut: entity work.funcion4
    port map (a => a, b => b, c => c, d => d, f_canonica => f_canonica, f_simple => f_simple);

  estimulos: process
    variable abcd : std_logic_vector(3 downto 0);

    -- Comprueba UNA salida y, si no coincide, dice la fila, qué se esperaba y qué da el circuito
    procedure comprobar(fila : natural; nombre : string; obtenido : std_logic) is
    begin
      assert obtenido = TABLA(fila)
        report "fila " & integer'image(fila) & " (abcd=" & to_string(abcd) & "): se esperaba "
             & nombre & "=" & to_string(TABLA(fila))
             & " pero el circuito da " & nombre & "=" & to_string(obtenido)
        severity error;
    end procedure;
  begin
    for i in 0 to 15 loop
      abcd := std_logic_vector(to_unsigned(i, 4));   -- 5 -> "0101"
      a <= abcd(3);  b <= abcd(2);  c <= abcd(1);  d <= abcd(0);
      wait for T;
      comprobar(i, "f_canonica", f_canonica);
      comprobar(i, "f_simple",   f_simple);
    end loop;
    wait for T;                 -- deja visible el último caso en las ondas

    report "funcion4: 16 casos OK";
    std.env.finish;
  end process estimulos;

end architecture sim;
