-- Testbench de los dos multiplexores (mux4 y mux4_sel): los MISMOS casos para los dos.
-- Es la ESPECIFICACIÓN: si un caso falla, se arregla el diseño, no el testbench.
library ieee;
use ieee.std_logic_1164.all;

entity mux4_tb is               -- sin puertos: el testbench es el mundo exterior
end entity mux4_tb;

architecture sim of mux4_tb is
  constant T : time := 10 ns;   -- duración de cada caso
  signal a, b, c, d : std_logic_vector(3 downto 0);
  signal sel        : std_logic_vector(1 downto 0);
  signal y_when     : std_logic_vector(3 downto 0);   -- salida de mux4     (when ... else)
  signal y_sel      : std_logic_vector(3 downto 0);   -- salida de mux4_sel (with ... select)
begin

  dut_when: entity work.mux4
    port map (a => a, b => b, c => c, d => d, sel => sel, y => y_when);

  dut_sel: entity work.mux4_sel
    port map (a => a, b => b, c => c, d => d, sel => sel, y => y_sel);

  estimulos: process
    variable casos : natural := 0;
    -- Pone las cuatro entradas y sel, espera y comprueba las DOS salidas
    procedure probar(va, vb, vc, vd : std_logic_vector(3 downto 0);
                     vsel : std_logic_vector(1 downto 0);
                     ey   : std_logic_vector(3 downto 0); nombre : string) is
    begin
      a <= va; b <= vb; c <= vc; d <= vd; sel <= vsel;
      wait for T;
      assert y_when = ey
        report "sel=" & to_string(vsel) & ": se esperaba y=" & to_string(ey) & " (" & nombre
             & "), pero mux4 da y=" & to_string(y_when)
        severity error;
      assert y_sel = ey
        report "sel=" & to_string(vsel) & ": se esperaba y=" & to_string(ey) & " (" & nombre
             & "), pero mux4_sel da y=" & to_string(y_sel)
        severity error;
      casos := casos + 1;
    end procedure;
  begin
    --       a       b       c       d       sel   y esperado
    probar("0011", "0101", "1010", "1100", "00", "0011", "a");
    probar("0011", "0101", "1010", "1100", "01", "0101", "b");
    probar("0011", "0101", "1010", "1100", "10", "1010", "c");
    probar("0011", "0101", "1010", "1100", "11", "1100", "d");
    -- sel fijo y cambia la entrada elegida: la salida la sigue; las otras no influyen
    probar("0011", "0101", "1010", "1100", "10", "1010", "c");
    probar("0011", "0101", "0110", "1100", "10", "0110", "c");
    probar("1111", "1111", "0110", "1111", "10", "0110", "c");
    probar("0000", "0000", "0000", "1001", "11", "1001", "d");
    wait for T;                 -- deja visible el último caso en las ondas

    report "mux4 y mux4_sel: " & integer'image(casos) & " casos OK";
    std.env.finish;
  end process estimulos;

end architecture sim;
