-- Generador PWM para un servo (diseño correcto: el testbench lo mide).
--
-- Un servo se controla con un pulso que se repite cada 20 ms (50 Hz).
-- La POSICIÓN la marca el ANCHO del pulso:
--
--   pwm  ___|‾‾‾‾|________________________________|‾‾‾‾|_____
--           <ancho>                                         ancho: 1 ms .. 2 ms
--           <------------- periodo: 20 ms ------------>
--
--   pos = 0 -> 1,000 ms (un extremo)   pos = 4 -> 1,500 ms (centro)   pos = 8 -> 2,000 ms (otro extremo)
--
-- Estructura:  reloj -> divisor (tick cada 1 us) -> contador de us (0..19999) -> comparador -> pwm
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity servo is
  generic (
    CICLOS_US : positive := 50            -- ciclos de reloj por microsegundo (reloj de 50 MHz)
  );
  port (
    clk : in  std_logic;
    rst : in  std_logic;                  -- reset síncrono
    pos : in  unsigned(3 downto 0);       -- posición 0..8 (si llega más de 8, se usa 8)
    pwm : out std_logic                   -- señal al servo
  );
end entity servo;

architecture rtl of servo is
  constant PERIODO_US : natural := 20_000;   -- 20 ms -> 50 Hz
  constant MIN_US     : natural := 1_000;    -- ancho con pos = 0
  constant PASO_US    : natural := 125;      -- (2000 - 1000) / 8 posiciones

  signal div     : natural range 0 to CICLOS_US - 1 := 0;    -- divisor del reloj
  signal tick_us : std_logic := '0';                         -- '1' durante un ciclo, cada microsegundo
  signal cuenta  : natural range 0 to PERIODO_US - 1 := 0;   -- microsegundos dentro del periodo
  signal ancho   : natural range 0 to PERIODO_US;            -- ancho del pulso en microsegundos
begin

  -- 1) Divisor: genera un tick de un ciclo cada microsegundo.
  --    Es una señal de HABILITACIÓN, no un reloj nuevo: todo sigue usando clk.
  divisor: process (clk)
  begin
    if rising_edge(clk) then
      tick_us <= '0';
      if rst = '1' then
        div <= 0;
      elsif div = CICLOS_US - 1 then
        div     <= 0;
        tick_us <= '1';
      else
        div <= div + 1;
      end if;
    end if;
  end process divisor;

  -- 2) Contador de microsegundos: 0, 1, ... 19999, 0, 1, ...  (un periodo de 20 ms)
  contador: process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        cuenta <= 0;
      elsif tick_us = '1' then
        if cuenta = PERIODO_US - 1 then
          cuenta <= 0;
        else
          cuenta <= cuenta + 1;
        end if;
      end if;
    end if;
  end process contador;

  -- 3) Ancho del pulso según la posición (combinacional)
  ancho <= MIN_US + to_integer(pos) * PASO_US when pos <= 8 else
           MIN_US + 8 * PASO_US;

  -- 4) Comparador: la salida está a '1' mientras la cuenta no ha llegado al ancho
  pwm <= '1' when cuenta < ancho else '0';

end architecture rtl;
