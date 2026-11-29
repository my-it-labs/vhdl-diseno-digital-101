-- Testbench de intermitente: MIDE con now el tiempo que el LED está encendido, el periodo
-- y lo que tarda en encenderse después de un reset, y lo compara con lo esperado.
-- Es la ESPECIFICACIÓN: si un caso falla, se arregla el diseño, no el testbench.
--
-- Escala: con CICLOS_MS = 10 y un reloj de 20 ns, cada "ms" del diseño dura 200 ns.
-- El diseño es el mismo; solo cambian los generics.
library ieee;
use ieee.std_logic_1164.all;

entity intermitente_tb is
end entity intermitente_tb;

architecture sim of intermitente_tb is
  constant T_CLK  : time     := 20 ns;      -- periodo del reloj (50 MHz)
  constant CICLOS : positive := 10;         -- CICLOS_MS del diseño en este testbench
  constant MEDIO  : positive := 5;          -- MEDIO_PERIODO_MS del diseño en este testbench
  constant MS     : time     := CICLOS * T_CLK;   -- lo que dura un "ms" del diseño: 200 ns

  signal clk : std_logic := '0';
  signal rst : std_logic := '1';            -- empieza en reset
  signal led : std_logic;
  signal fin : boolean := false;
begin

  clk <= not clk after T_CLK / 2 when not fin;

  dut: entity work.intermitente
    generic map (CICLOS_MS => CICLOS, MEDIO_PERIODO_MS => MEDIO)
    port map (clk => clk, rst => rst, led => led);

  estimulos: process
    variable t0, subida : time;

    -- Compara un tiempo medido con el esperado (los dos en ns)
    procedure comprobar(que : string; medido, esperado : time) is
    begin
      assert medido = esperado
        report que & ": se esperaba " & to_string(esperado / 1 ns) & " ns ("
             & to_string(esperado / MS) & " ms), pero se mide " & to_string(medido / 1 ns) & " ns"
        severity error;
      report que & ": " & to_string(medido / 1 ns) & " ns";
    end procedure;

    -- Suelta el reset y mide cuánto tarda el LED en encenderse (desde el primer flanco sin reset)
    procedure arrancar(que : string) is
    begin
      wait until rising_edge(clk);
      rst <= '0';
      wait until rising_edge(clk);          -- primer flanco en que el diseño ve rst = 0
      t0 := now;
      wait until rising_edge(led);
      comprobar(que, now - t0, MEDIO * MS);
    end procedure;
  begin
    -- 1) Arranque: reset 3 ciclos y a contar
    wait for 3 * T_CLK;
    arrancar("arranque, primer encendido");

    -- 2) Encendido y periodo de dos parpadeos
    for i in 1 to 2 loop
      subida := now;
      wait until falling_edge(led);
      comprobar("parpadeo " & to_string(i) & ", encendido", now - subida, MEDIO * MS);
      wait until rising_edge(led);
      comprobar("parpadeo " & to_string(i) & ", periodo", now - subida, 2 * MEDIO * MS);
    end loop;

    -- 3) Reset en mitad de un ms (a los 7 ciclos): el LED debe tardar lo mismo en encenderse
    wait for 7 * T_CLK + T_CLK / 2;
    rst <= '1';
    arrancar("tras un reset, primer encendido");
    wait for T_CLK;                         -- deja visible el último cambio en las ondas

    report "intermitente: todo OK";
    fin <= true;
    wait;
  end process estimulos;

end architecture sim;
