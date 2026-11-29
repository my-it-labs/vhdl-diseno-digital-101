-- LED intermitente: se enciende MEDIO_PERIODO_MS milisegundos y se apaga otros tantos.
--
--   led  ____|‾‾‾‾‾‾‾‾‾‾‾‾|____________|‾‾‾‾‾‾‾‾‾‾‾‾|____
--            <-- 500 ms -->            (periodo: 1000 ms)
--
-- Estructura:  clk -> divisor (tick_ms: un ciclo a '1' cada ms) -> contador de ms -> led
-- Un solo reloj: tick_ms es un ENABLE para el contador de ms, no un reloj nuevo.
-- Los generics escalan el tiempo sin tocar el VHDL: con CICLOS_MS = 10 el "ms" dura 10 ciclos.
library ieee;
use ieee.std_logic_1164.all;

entity intermitente is
  generic (
    CICLOS_MS        : positive := 50_000;  -- ciclos de reloj por milisegundo (reloj de 50 MHz)
    MEDIO_PERIODO_MS : positive := 500      -- ms encendido (y otros tantos apagado)
  );
  port (
    clk : in  std_logic;                    -- reloj
    rst : in  std_logic;                    -- reset síncrono, activo a '1'
    led : out std_logic                     -- el LED que parpadea
  );
end entity intermitente;

architecture rtl of intermitente is
  signal div    : natural range 0 to CICLOS_MS - 1 := 0;         -- divisor (prescaler)
  signal tick_ms : std_logic := '0';                             -- '1' durante un ciclo, cada ms
  signal ms     : natural range 0 to MEDIO_PERIODO_MS - 1 := 0;  -- ms desde el último cambio
  signal estado : std_logic := '0';                              -- lo que vale el LED
begin

  -- 1) Divisor: cuenta ciclos de 0 a CICLOS_MS - 1 y genera un tick de UN ciclo al dar la vuelta.
  divisor: process (clk)
  begin
    if rising_edge(clk) then
      tick_ms <= '0';                       -- por defecto, sin tick
      if rst = '1' then
        div <= 0;
      elsif div = CICLOS_MS - 1 then
        div     <= 0;
        tick_ms <= '1';                     -- ha pasado un milisegundo
      else
        div <= div + 1;
      end if;
    end if;
  end process divisor;

  -- 2) Contador de ms: solo avanza en los ciclos en que tick_ms = '1' (enable).
  --    Al llegar a MEDIO_PERIODO_MS ms, vuelve a 0 y conmuta el LED.
  contador_ms: process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        ms     <= 0;
        estado <= '0';
      elsif tick_ms = '1' then
        if ms = MEDIO_PERIODO_MS - 1 then
          ms     <= 0;
          estado <= not estado;             -- conmuta el LED
        else
          ms <= ms + 1;
        end if;
      end if;
    end if;
  end process contador_ms;

  led <= estado;

end architecture rtl;
