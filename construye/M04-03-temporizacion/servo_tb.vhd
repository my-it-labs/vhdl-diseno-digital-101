-- Testbench del generador PWM para servo.
--
-- Truco de escala: con CICLOS_US = 1 y un reloj de 10 ns, cada "microsegundo" del
-- diseño dura 10 ns de simulación. El diseño es el mismo; solo cambia el generic.
-- Así 20 ms reales = 20 000 ciclos, en vez de 1 000 000 con el reloj de 50 MHz.
--
-- Para cada posición se MIDE el pulso: se espera un flanco de subida, se apunta la
-- hora, se espera la bajada (ancho) y la siguiente subida (periodo).
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity servo_tb is
end entity servo_tb;

architecture sim of servo_tb is
  constant T_CLK : time := 10 ns;          -- periodo del reloj
  constant US    : time := T_CLK;          -- un "microsegundo" del diseño (CICLOS_US = 1)

  signal clk : std_logic := '0';
  signal rst : std_logic := '1';
  signal pos : unsigned(3 downto 0) := (others => '0');
  signal pwm : std_logic;
  signal fin : boolean := false;           -- para parar el reloj al acabar
begin

  dut: entity work.servo
    generic map (CICLOS_US => 1)
    port map (clk => clk, rst => rst, pos => pos, pwm => pwm);

  -- Reloj: cambia cada medio periodo mientras no se haya terminado
  clk <= not clk after T_CLK / 2 when not fin;

  -- Vigilante: si pwm no da pulsos, los "wait until" de probar esperarían para siempre
  vigilante: process
  begin
    wait for 25 * 20_000 * US;             -- 25 periodos: de sobra para los 6 casos (18)
    assert fin
      report "se esperaba un pulso de pwm cada 20000 us, pero en 25 periodos no han llegado"
           & " los 18 pulsos de la prueba: pwm vale " & to_string(pwm)
      severity failure;
    wait;
  end process vigilante;

  estimulos: process

    -- Pone una posición, mide un pulso completo y lo compara con lo esperado (en us)
    procedure probar(p : natural; esperado_us : natural) is
      variable subida : time;
      variable ancho, periodo : natural;
    begin
      pos <= to_unsigned(p, 4);
      wait until rising_edge(pwm);         -- deja acabar el periodo en curso
      wait until rising_edge(pwm);         -- este pulso ya usa la nueva posición
      subida := now;
      wait until falling_edge(pwm);
      ancho := (now - subida) / US;        -- time / time = número entero
      wait until rising_edge(pwm);
      periodo := (now - subida) / US;

      assert ancho = esperado_us and periodo = 20_000
        report "pos " & to_string(p) & ": se esperaba ancho " & to_string(esperado_us)
             & " us y periodo 20000 us, pero se mide ancho " & to_string(ancho)
             & " us y periodo " & to_string(periodo) & " us"
        severity error;
      report "pos " & to_string(p) & ": ancho " & to_string(ancho) & " us, periodo "
           & to_string(periodo) & " us";
    end procedure;

  begin
    wait for 3 * T_CLK;
    rst <= '0';

    --     pos  ancho esperado (us)
    probar(0,   1000);                     -- un extremo
    probar(4,   1500);                     -- centro
    probar(8,   2000);                     -- el otro extremo
    probar(1,   1125);
    probar(7,   1875);
    probar(15,  2000);                     -- fuera de rango: se queda en el máximo

    report "servo: todo OK";
    fin <= true;
    wait;
  end process estimulos;

end architecture sim;
