-- Testbench de bcd7: las 16 entradas posibles. 0..9 muestran su cifra; 10..15, display apagado.
-- Es la ESPECIFICACIÓN: si un caso falla, se arregla el diseño, no el testbench.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;                 -- to_unsigned: de número a vector

entity bcd7_tb is
end entity bcd7_tb;

architecture sim of bcd7_tb is
  constant T : time := 10 ns;
  signal d   : std_logic_vector(3 downto 0);
  signal seg : std_logic_vector(6 downto 0);

  -- Lo que debe salir para cada entrada (abcdefg, activo bajo: '0' = encendido)
  type tabla_t is array (0 to 15) of std_logic_vector(6 downto 0);
  constant ESPERADO : tabla_t := (
    "0000001",   --  0
    "1001111",   --  1
    "0010010",   --  2
    "0000110",   --  3
    "1001100",   --  4
    "0100100",   --  5
    "0100000",   --  6
    "0001111",   --  7
    "0000000",   --  8
    "0000100",   --  9
    others => "1111111");   -- 10..15: apagado
begin

  dut: entity work.bcd7
    port map (d => d, seg => seg);

  estimulos: process
    variable casos : natural := 0;
  begin
    for i in 0 to 15 loop
      d <= std_logic_vector(to_unsigned(i, 4));   -- entero -> vector de 4 bits
      wait for T;
      if i <= 9 then
        assert seg = ESPERADO(i)
          report "cifra " & integer'image(i) & ": se esperaba seg=" & to_string(ESPERADO(i))
               & ", pero el circuito da seg=" & to_string(seg)
          severity error;
      else
        assert seg = ESPERADO(i)
          report "entrada " & integer'image(i) & " (no es una cifra): se esperaba el display apagado seg="
               & to_string(ESPERADO(i)) & ", pero el circuito da seg=" & to_string(seg)
          severity error;
      end if;
      casos := casos + 1;
    end loop;
    wait for T;                 -- deja visible el último caso en las ondas

    report "bcd7: " & integer'image(casos) & " casos OK";
    std.env.finish;
  end process estimulos;

end architecture sim;
