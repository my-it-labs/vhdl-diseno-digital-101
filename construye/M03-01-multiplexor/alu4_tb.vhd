-- Testbench de alu4: suma con y sin acarreo, resta con y sin «negativo», and y xor.
-- Es la ESPECIFICACIÓN: si un caso falla, se arregla el diseño, no el testbench.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity alu4_tb is
end entity alu4_tb;

architecture sim of alu4_tb is
  constant T : time := 10 ns;
  signal a, b : unsigned(3 downto 0);
  signal op   : std_logic_vector(1 downto 0);
  signal y    : unsigned(4 downto 0);

  -- Un valor como «16 (10000)», o los bits tal cual si hay 'U' o 'X'
  function ver(v : unsigned) return string is
  begin
    if is_x(v) then
      return to_string(v);
    end if;
    return integer'image(to_integer(v)) & " (" & to_string(v) & ")";
  end function;
begin

  dut: entity work.alu4
    port map (a => a, b => b, op => op, y => y);

  estimulos: process
    variable casos : natural := 0;
    procedure probar(va, vb : natural; vop : std_logic_vector(1 downto 0);
                     nombre : string; ey : natural) is
    begin
      a  <= to_unsigned(va, 4);
      b  <= to_unsigned(vb, 4);
      op <= vop;
      wait for T;
      assert not is_x(y) and y = to_unsigned(ey, 5)   -- con 'U' o 'X' ya es un fallo
        report integer'image(va) & " " & nombre & " " & integer'image(vb) & " (op=" & to_string(vop)
             & "): se esperaba y=" & ver(to_unsigned(ey, 5)) & ", pero el circuito da y=" & ver(y)
        severity error;
      casos := casos + 1;
    end procedure;
  begin
    --      a   b   op     operación   y
    probar( 7,  8, "00", "+",        15);   --  7 +  8 = 15   (0) 1111
    probar( 9,  5, "00", "+",        14);   --  9 +  5 = 14   (0) 1110
    probar(15,  1, "00", "+",        16);   -- 15 +  1 = 16   (1) 0000  <- acarreo
    probar(15, 15, "00", "+",        30);   -- 15 + 15 = 30   (1) 1110
    probar( 9,  4, "01", "-",         5);   --  9 -  4 =  5
    probar( 3,  5, "01", "-",        30);   --  3 -  5 = -2 = 30 módulo 32
    probar( 0,  1, "01", "-",        31);   --  0 -  1 = -1 = 31 módulo 32
    probar( 6,  3, "10", "and",       2);   -- 0110 and 0011 = 0010
    probar(12, 10, "10", "and",       8);   -- 1100 and 1010 = 1000
    probar( 6,  3, "11", "xor",       5);   -- 0110 xor 0011 = 0101
    probar(15,  5, "11", "xor",      10);   -- 1111 xor 0101 = 1010
    wait for T;                 -- deja visible el último caso en las ondas

    report "alu4: " & integer'image(casos) & " casos OK";
    std.env.finish;
  end process estimulos;

end architecture sim;
