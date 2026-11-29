-- Detector de pulsación: una FSM de Moore que convierte un botón mantenido en un pulso de un ciclo.
--   Mientras boton = 1, pulso vale 1 solo en el primer ciclo; para otro pulso hay que soltar y volver a pulsar.
library ieee;
use ieee.std_logic_1164.all;

entity detector is
  port (
    clk, rst : in  std_logic;    -- reloj y reset síncrono
    boton    : in  std_logic;    -- 1 mientras el botón está pulsado (puede durar muchos ciclos)
    pulso    : out std_logic     -- 1 durante un solo ciclo por pulsación
  );
end entity detector;

architecture rtl of detector is
  type tipo_estado is (SUELTO, FLANCO, MANTENIDO);   -- los tres estados
  signal estado, estado_sig : tipo_estado;
begin

  -- 1) Registro de estado
  registro: process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then estado <= SUELTO;
      else              estado <= estado_sig;
      end if;
    end if;
  end process registro;

  -- 2) Lógica de siguiente estado
  siguiente: process (all)
  begin
    estado_sig <= estado;                            -- por defecto: quedarse
    case estado is
      when SUELTO    => if boton = '1' then estado_sig <= FLANCO;    end if;
      when FLANCO    => if boton = '1' then estado_sig <= MANTENIDO; else estado_sig <= SUELTO; end if;
      when MANTENIDO => if boton = '0' then estado_sig <= SUELTO;    end if;
    end case;
  end process siguiente;

  -- 3) Salida de Moore: solo el estado FLANCO da pulso
  pulso <= '1' when estado = FLANCO else '0';

end architecture rtl;
