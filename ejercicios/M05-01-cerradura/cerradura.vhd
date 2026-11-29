-- Cerradura con código 1-2-3: una máquina de estados (FSM) de Moore.
--   Cada pulso de tecla_valida trae una tecla. Si llegan 1, 2 y 3 seguidas, la cerradura se abre
--   (abierta = 1) y sigue abierta hasta el reset. Una tecla equivocada vuelve a empezar.
library ieee;
use ieee.std_logic_1164.all;

entity cerradura is
  port (
    clk, rst     : in  std_logic;                     -- reloj y reset síncrono
    tecla_valida : in  std_logic;                     -- pulso de 1 ciclo: «hay una tecla nueva»
    tecla        : in  std_logic_vector(3 downto 0);  -- valor de la tecla (0..F)
    abierta      : out std_logic                      -- 1 = cerradura abierta
  );
end entity cerradura;

architecture rtl of cerradura is
  -- Tipo enumerado: un nombre por estado (lo que el circuito recuerda de las teclas ya pulsadas)
  type tipo_estado is (ESPERA, UNO, DOS, ABIERTO);
  signal estado, estado_sig : tipo_estado;             -- estado actual y el que toca en el próximo flanco
begin

  -- 1) Registro de estado (secuencial): en cada flanco, el estado pasa a ser el siguiente
  registro: process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        estado <= ESPERA;
      else
        estado <= estado_sig;
      end if;
    end if;
  end process registro;

  -- 2) Lógica de siguiente estado (combinacional): process(all) = sensible a todo lo que lee
  siguiente: process (all)
  begin
    estado_sig <= estado;                             -- por defecto: quedarse (evita latches)
    if tecla_valida = '1' then
      case estado is
        when ESPERA  => if tecla = x"1" then estado_sig <= UNO;     else estado_sig <= ESPERA; end if;
        when UNO     => if tecla = x"2" then estado_sig <= DOS;     else estado_sig <= ESPERA; end if;
        when DOS     => if tecla = x"3" then estado_sig <= ABIERTO; else estado_sig <= ESPERA; end if;
        when ABIERTO => null;                         -- abierta hasta el reset
      end case;
    end if;
  end process siguiente;

  -- 3) Salida de Moore: depende solo del estado
  abierta <= '1' when estado = ABIERTO else '0';

end architecture rtl;
