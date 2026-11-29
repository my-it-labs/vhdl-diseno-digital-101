-- Demo del README de M06: medir un tiempo dentro de la simulación con now.
-- No hay diseño: el testbench fabrica un reloj y mide su propio periodo, flanco a flanco.
library ieee;
use ieee.std_logic_1164.all;

entity medir_reloj_tb is        -- sin puertos: el testbench es el mundo exterior
end entity medir_reloj_tb;

architecture sim of medir_reloj_tb is
  constant T_CLK : time := 10 ns;          -- periodo del reloj que se fabrica
  signal clk : std_logic := '0';           -- con valor inicial: not 'U' sería 'U' para siempre
  signal fin : boolean := false;           -- para parar el reloj al acabar
begin

  -- Reloj: cambia cada medio periodo mientras no se haya terminado
  clk <= not clk after T_CLK / 2 when not fin;

  medir: process
    variable subida, bajada, siguiente : time;
  begin
    wait until rising_edge(clk);           -- espera un flanco de subida...
    subida := now;                         -- ...y mira la hora de la simulación
    wait until falling_edge(clk);
    bajada := now;
    wait until rising_edge(clk);
    siguiente := now;

    report "subida en " & to_string(subida) & ", bajada en " & to_string(bajada)
         & ", siguiente subida en " & to_string(siguiente);
    report "nivel alto: " & to_string((bajada - subida) / 1 ns) & " ns, periodo: "
         & to_string((siguiente - subida) / 1 ns) & " ns";   -- time / time = número entero

    assert siguiente - subida = T_CLK
      report "se esperaba un periodo de " & to_string(T_CLK / 1 ns) & " ns, pero se mide "
           & to_string((siguiente - subida) / 1 ns) & " ns"
      severity error;

    report "medir_reloj: OK";
    fin <= true;                           -- sin eventos pendientes, la simulación termina
    wait;
  end process medir;

end architecture sim;
