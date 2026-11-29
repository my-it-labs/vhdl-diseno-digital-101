--------------------------------------------------------------------------------
-- avisador: cuenta pasos de 0 a CUENTA_MAX (y vuelve a 0) y enciende un aviso
--           cuando la cuenta llega a UMBRAL, si la habilitación está activa.
--
-- Estructura: base_tiempos (un tick cada CICLOS_POR_PASO ciclos)
--             + contador de pasos + comparador con UMBRAL.
-- Generics:  CICLOS_POR_PASO  ciclos de reloj entre dos pasos de la cuenta
--            CUENTA_MAX       último valor de la cuenta; después vuelve a 0
--            UMBRAL           desde este valor (incluido) se avisa
-- Puertos:   clk     reloj del sistema
--            rst     reset síncrono, activo a nivel alto: cuenta a 0
--            en      habilitación del aviso ('0': nunca avisa; la cuenta sigue)
--            cuenta  valor actual de la cuenta (0..CUENTA_MAX)
--            aviso   '1' si cuenta >= UMBRAL y en = '1' (combinacional)
-- Supuestos: CUENTA_MAX cabe en los 5 bits de cuenta (lo comprueba un assert).
-- Tiempos:   a 100 MHz y con CICLOS_POR_PASO = 50, la cuenta avanza cada 500 ns.
-- Necesita:  base_tiempos.vhd analizado ANTES que este fichero.
-- Se prueba con avisador_tb.vhd (y base_tiempos con base_tiempos_tb.vhd).
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity avisador is
  generic (
    CICLOS_POR_PASO : positive := 50;
    CUENTA_MAX      : natural  := 20;
    UMBRAL          : natural  := 15
  );
  port (
    clk    : in  std_logic;
    rst    : in  std_logic;
    en     : in  std_logic;
    cuenta : out std_logic_vector(4 downto 0);
    aviso  : out std_logic
  );
end entity avisador;

architecture rtl of avisador is
  signal tick       : std_logic;                     -- enable: '1' un ciclo de cada CICLOS_POR_PASO
  signal cuenta_r   : unsigned(cuenta'range);        -- registro de la cuenta
  signal por_encima : std_logic;                     -- cuenta_r >= UMBRAL
begin

  assert CUENTA_MAX < 2**cuenta'length
    report "avisador: CUENTA_MAX=" & to_string(CUENTA_MAX) & " no cabe en "
         & to_string(cuenta'length) & " bits"
    severity failure;

  base: entity work.base_tiempos                     -- primera función: el tiempo
    generic map (CICLOS => CICLOS_POR_PASO)
    port map (clk => clk, rst => rst, tick => tick);

  contador: process(clk)                             -- segunda función: contar pasos
  begin
    if rising_edge(clk) then
      if rst = '1' then
        cuenta_r <= (others => '0');
      elsif tick = '1' then                          -- solo avanza con el enable
        if cuenta_r = CUENTA_MAX then
          cuenta_r <= (others => '0');
        else
          cuenta_r <= cuenta_r + 1;
        end if;
      end if;
    end if;
  end process contador;

  -- Comparador: combinacional con las dos ramas (when ... else), sin latch
  por_encima <= '1' when cuenta_r >= UMBRAL else '0';

  -- Salidas: cada una se escribe en UN solo sitio
  cuenta <= std_logic_vector(cuenta_r);
  aviso  <= por_encima and en;

end architecture rtl;
