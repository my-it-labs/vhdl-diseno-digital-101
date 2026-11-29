-- Testbench de comparador4: EXHAUSTIVO, las 16 x 16 = 256 parejas (a, b).
-- Cada caso se compara con un modelo de referencia escrito con los operadores de VHDL.
-- Es la ESPECIFICACIÓN: si un caso falla, se arregla el diseño, no el testbench.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity comparador4_tb is
end entity comparador4_tb;

architecture sim of comparador4_tb is
  constant T : time := 10 ns;
  signal a, b                : unsigned(3 downto 0) := "0000";   -- valor inicial: sin 'U' en 0 ns
  signal igual, mayor, menor : std_logic;

  -- '1' si la condición es cierta, '0' si no
  function bit_de(c : boolean) return std_logic is
  begin
    if c then return '1'; else return '0'; end if;
  end function;
begin

  dut: entity work.comparador4
    port map (a => a, b => b, igual => igual, mayor => mayor, menor => menor);

  estimulos: process
    variable casos : natural := 0;
    variable ei, ema, eme : std_logic;   -- lo esperado según el modelo de referencia
  begin
    for i in 0 to 15 loop
      for j in 0 to 15 loop
        a <= to_unsigned(i, 4);
        b <= to_unsigned(j, 4);
        wait for T;
        -- Modelo de referencia: la comparación de números enteros
        ei := bit_de(i = j);  ema := bit_de(i > j);  eme := bit_de(i < j);
        assert igual = ei and mayor = ema and menor = eme
          report "a=" & integer'image(i) & " b=" & integer'image(j)
               & ": se esperaba igual=" & to_string(ei) & " mayor=" & to_string(ema) & " menor=" & to_string(eme)
               & ", pero el circuito da igual=" & to_string(igual) & " mayor=" & to_string(mayor)
               & " menor=" & to_string(menor)
          severity error;
        casos := casos + 1;
      end loop;
    end loop;
    wait for T;                 -- deja visible el último caso en las ondas

    report "comparador4: " & integer'image(casos) & " casos OK";
    std.env.finish;
  end process estimulos;

end architecture sim;
