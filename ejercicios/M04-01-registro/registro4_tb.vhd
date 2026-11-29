-- Testbench de registro4: reset, carga, mantener con en = '0' y "nada cambia entre flancos".
-- Es la ESPECIFICACIÓN: si un caso falla, se arregla el diseño, no el testbench.
--
-- Cada caso pone las entradas justo después de un flanco de subida y comprueba dos cosas:
--   1. en el flanco de BAJADA q todavía no ha cambiado (un flip-flop solo mira el flanco de subida);
--   2. tras el flanco de SUBIDA, q vale lo esperado.
library ieee;
use ieee.std_logic_1164.all;

entity registro4_tb is
end entity registro4_tb;

architecture sim of registro4_tb is
  constant T : time := 10 ns;                 -- periodo del reloj (100 MHz)

  signal clk : std_logic := '0';              -- ¡con valor inicial! (not 'U' = 'U')
  signal rst : std_logic := '0';
  signal en  : std_logic := '0';
  signal d   : std_logic_vector(3 downto 0) := "0000";
  signal q   : std_logic_vector(3 downto 0);
  signal fin : boolean := false;              -- para parar el reloj al acabar
begin

  -- Reloj: cambia cada medio periodo mientras no se haya terminado
  clk <= not clk after T / 2 when not fin;

  dut: entity work.registro4
    port map (clk => clk, rst => rst, en => en, d => d, q => q);

  estimulos: process
    variable n : natural := 0;                -- número de caso

    -- Pone las entradas, espera un ciclo y compara q con lo esperado
    procedure probar(vrst, ven : std_logic; vd, esperado : std_logic_vector(3 downto 0)) is
      variable antes : std_logic_vector(3 downto 0);
    begin
      n := n + 1;
      antes := q;
      rst <= vrst;
      en  <= ven;
      d   <= vd;
      wait until falling_edge(clk);           -- medio ciclo después: q no debe haber cambiado
      wait for 1 ns;
      assert q = antes
        report "caso " & to_string(n) & ": en el flanco de bajada se esperaba q=" & to_string(antes)
             & " (sin cambios), pero el circuito da q=" & to_string(q)
        severity error;
      wait until rising_edge(clk);            -- el flanco de subida: aquí sí cambia
      wait for 1 ns;                          -- se mira un poco después del flanco
      assert q = esperado
        report "caso " & to_string(n) & ": rst=" & to_string(vrst) & " en=" & to_string(ven)
             & " d=" & to_string(vd) & ": se esperaba q=" & to_string(esperado)
             & ", pero el circuito da q=" & to_string(q)
        severity error;
    end procedure;
  begin
    wait until rising_edge(clk);              -- se sincroniza con el reloj
    wait for 1 ns;

    --      rst  en   d       q esperado
    probar('1', '0', "1111", "0000");         -- 1 reset: q a 0 aunque d = 1111
    probar('0', '1', "1010", "1010");         -- 2 carga 1010
    probar('0', '0', "0101", "1010");         -- 3 en = 0: mantiene 1010 aunque d cambie
    probar('0', '0', "1111", "1010");         -- 4 sigue manteniendo
    probar('0', '1', "0101", "0101");         -- 5 carga 0101
    probar('1', '1', "1111", "0000");         -- 6 reset y carga a la vez: gana el reset
    probar('0', '1', "1001", "1001");         -- 7 carga 1001
    wait for T;                               -- deja visible el último caso en las ondas

    report "registro4: 7 casos OK";
    fin <= true;                              -- para el reloj
    wait;                                     -- sin eventos pendientes: la simulación termina
  end process estimulos;

end architecture sim;
