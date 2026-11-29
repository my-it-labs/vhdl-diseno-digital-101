-- Testbench de desplazamiento4: reset y una secuencia de bits que entran por la derecha.
-- Es la ESPECIFICACIÓN: si un caso falla, se arregla el diseño, no el testbench.
library ieee;
use ieee.std_logic_1164.all;

entity desplazamiento4_tb is
end entity desplazamiento4_tb;

architecture sim of desplazamiento4_tb is
  constant T : time := 10 ns;                 -- periodo del reloj

  signal clk : std_logic := '0';
  signal rst : std_logic := '0';
  signal din : std_logic := '0';
  signal q   : std_logic_vector(3 downto 0);
  signal fin : boolean := false;
begin

  clk <= not clk after T / 2 when not fin;

  dut: entity work.desplazamiento4
    port map (clk => clk, rst => rst, din => din, q => q);

  estimulos: process
    variable n : natural := 0;                -- número de flanco

    -- Pone rst y din, espera un flanco de subida y compara q
    procedure probar(vrst, vdin : std_logic; esperado : std_logic_vector(3 downto 0)) is
    begin
      n := n + 1;
      rst <= vrst;
      din <= vdin;
      wait until rising_edge(clk);
      wait for 1 ns;                          -- se mira un poco después del flanco
      assert q = esperado
        report "flanco " & to_string(n) & ": rst=" & to_string(vrst) & " din=" & to_string(vdin)
             & ": se esperaba q=" & to_string(esperado) & ", pero el circuito da q=" & to_string(q)
        severity error;
    end procedure;
  begin
    wait until rising_edge(clk);              -- se sincroniza con el reloj
    wait for 1 ns;

    --      rst  din  q esperado
    probar('1', '1', "0000");                 -- 1 reset: q a 0 aunque din = 1
    probar('0', '1', "0001");                 -- 2 entra un 1 por la derecha
    probar('0', '0', "0010");                 -- 3 entra un 0: el 1 sube una posición
    probar('0', '1', "0101");                 -- 4 entra un 1
    probar('0', '1', "1011");                 -- 5 entra un 1
    probar('0', '0', "0110");                 -- 6 entra un 0: el 1 de arriba sale y se pierde
    probar('1', '1', "0000");                 -- 7 reset otra vez
    wait for T;                               -- deja visible el último caso en las ondas

    report "desplazamiento4: 7 casos OK";
    fin <= true;
    wait;
  end process estimulos;

end architecture sim;
