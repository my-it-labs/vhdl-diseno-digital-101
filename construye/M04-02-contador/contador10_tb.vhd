-- Testbench de contador10: reset, una vuelta completa 0..9..0 mirando fin, y enable a 0.
-- Es la ESPECIFICACIÓN: si un caso falla, se arregla el diseño, no el testbench.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity contador10_tb is
end entity contador10_tb;

architecture sim of contador10_tb is
  constant T : time := 10 ns;               -- periodo del reloj

  signal clk : std_logic := '0';
  signal rst : std_logic := '1';            -- empieza en reset
  signal en  : std_logic := '0';
  signal q   : unsigned(3 downto 0);
  signal fin : std_logic;
  signal acabar : boolean := false;         -- para parar el reloj al acabar

  -- Escribe un unsigned como "5 (0101)", o solo los bits si hay 'U' o 'X'
  function texto(v : unsigned) return string is
  begin
    if is_x(v) then
      return to_string(v);
    end if;
    return to_string(to_integer(v)) & " (" & to_string(v) & ")";
  end function;
begin

  clk <= not clk after T / 2 when not acabar;

  dut: entity work.contador10
    port map (clk => clk, rst => rst, en => en, q => q, fin => fin);

  estimulos: process
    -- Espera un flanco de subida y compara q y fin con lo esperado
    procedure flanco(que : string; eq : natural; efin : std_logic) is
    begin
      wait until rising_edge(clk);
      wait for 1 ns;                        -- se mira un poco después del flanco
      assert q = to_unsigned(eq, 4) and fin = efin
        report que & ": se esperaba q=" & texto(to_unsigned(eq, 4)) & " fin=" & to_string(efin)
             & ", pero el circuito da q=" & texto(q) & " fin=" & to_string(fin)
        severity error;
    end procedure;
  begin
    flanco("reset", 0, '0');                -- rst = 1: q a 0

    rst <= '0';
    en  <= '1';
    --                                q   fin
    for i in 1 to 8 loop
      flanco("flanco " & to_string(i), i, '0');   -- 1 .. 8
    end loop;
    flanco("flanco 9",                9,  '1');   -- 9 con en = 1: fin avisa
    flanco("flanco 10",               0,  '0');   -- vuelta a 0
    flanco("flanco 11",               1,  '0');

    rst <= '1';                             -- reset en mitad de la cuenta
    flanco("reset otra vez", 0, '0');
    rst <= '0';
    for i in 1 to 9 loop                    -- otra vez hasta 9
      wait until rising_edge(clk);
    end loop;
    wait for 1 ns;
    en <= '0';                              -- en = 0 con q = 9: se mantiene y fin a 0
    flanco("en=0 con q=9", 9, '0');
    flanco("en=0 con q=9, otro flanco", 9, '0');
    wait for T;                             -- deja visible el último caso en las ondas

    report "contador10: 15 flancos OK";
    acabar <= true;
    wait;
  end process estimulos;

end architecture sim;
