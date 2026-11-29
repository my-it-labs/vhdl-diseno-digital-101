-- Testbench del flip-flop D: d cambia en mitad del ciclo (incluso dos veces entre flancos)
-- y se comprueba que q solo copia d en el flanco de subida.
library ieee;
use ieee.std_logic_1164.all;

entity ffd_tb is
end entity ffd_tb;

architecture sim of ffd_tb is
  constant T : time := 10 ns;     -- periodo: flancos de subida en 5, 15, 25, 35 ns
  signal clk : std_logic := '0';
  signal d   : std_logic := '0';
  signal q   : std_logic;
  signal fin : boolean := false;
begin

  clk <= not clk after T / 2 when not fin;

  dut: entity work.ffd port map (clk => clk, d => d, q => q);

  estimulos: process
    -- Espera el siguiente flanco de subida, informa y compara q
    procedure flanco(esperado : std_logic) is
    begin
      wait until rising_edge(clk);
      wait for 1 ns;
      report "1 ns después del flanco: d=" & to_string(d) & " q=" & to_string(q);
      assert q = esperado
        report "se esperaba q=" & to_string(esperado) & ", pero el circuito da q=" & to_string(q)
        severity error;
    end procedure;
  begin
    wait for 3 ns;  d <= '1';     -- antes del flanco de 5 ns
    flanco('1');                  -- en 5 ns: q copia el 1
    wait for 4 ns;  d <= '0';     -- 10 ns: d baja...
    wait for 2 ns;  d <= '1';     -- 12 ns: ...vuelve a subir...
    wait for 1 ns;  d <= '0';     -- 13 ns: ...y baja otra vez antes del flanco
    flanco('0');                  -- en 15 ns: solo cuenta lo que vale d AHORA
    wait for 3 ns;  d <= '1';     -- 19 ns
    flanco('1');                  -- en 25 ns
    flanco('1');                  -- en 35 ns: d sigue a 1, q sigue a 1
    wait for T;

    report "ffd: 4 flancos OK";
    fin <= true;
    wait;
  end process estimulos;

end architecture sim;
