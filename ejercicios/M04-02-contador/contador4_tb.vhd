-- Testbench de contador4: reset, 16 flancos contando (vuelve a 0) y enable a 0 (se mantiene).
-- Es la ESPECIFICACIÓN: si un caso falla, se arregla el diseño, no el testbench.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity contador4_tb is
end entity contador4_tb;

architecture sim of contador4_tb is
  constant T : time := 10 ns;               -- periodo del reloj (100 MHz)

  signal clk : std_logic := '0';
  signal rst : std_logic := '1';            -- empieza en reset
  signal en  : std_logic := '0';
  signal q   : unsigned(3 downto 0);
  signal fin : boolean := false;

  -- Escribe un unsigned como "5 (0101)", o solo los bits si hay 'U' o 'X'
  function texto(v : unsigned) return string is
  begin
    if is_x(v) then
      return to_string(v);
    end if;
    return to_string(to_integer(v)) & " (" & to_string(v) & ")";
  end function;
begin

  clk <= not clk after T / 2 when not fin;

  dut: entity work.contador4
    port map (clk => clk, rst => rst, en => en, q => q);

  estimulos: process
    -- Espera un flanco de subida y compara q con lo esperado
    procedure flanco(que : string; esperado : natural) is
    begin
      wait until rising_edge(clk);
      wait for 1 ns;                        -- se mira un poco después del flanco
      assert q = to_unsigned(esperado, 4)
        report que & ": se esperaba q=" & texto(to_unsigned(esperado, 4))
             & ", pero el circuito da q=" & texto(q)
        severity error;
    end procedure;
  begin
    flanco("reset", 0);                     -- rst = 1: q a 0

    rst <= '0';
    en  <= '1';
    for i in 1 to 16 loop                   -- 1, 2, ... 15, 0: el flanco 16 desborda
      flanco("cuenta, flanco " & to_string(i), i mod 16);
    end loop;
    flanco("cuenta, flanco 17", 1);         -- y sigue contando desde 0

    en <= '0';                              -- enable a 0: debe mantenerse
    for i in 1 to 3 loop
      flanco("en=0, flanco " & to_string(i), 1);
    end loop;

    rst <= '1';                             -- reset en mitad de la cuenta
    flanco("reset otra vez", 0);
    wait for T;                             -- deja visible el último caso en las ondas

    report "contador4: 22 flancos OK";
    fin <= true;
    wait;
  end process estimulos;

end architecture sim;
