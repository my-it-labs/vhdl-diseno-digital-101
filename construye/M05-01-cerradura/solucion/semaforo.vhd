-- Semáforo: una máquina de estados (FSM) de Moore con tiempo.
--   VERDE durante T_VERDE ciclos, AMBAR durante T_AMBAR, ROJO durante T_ROJO, y vuelta a VERDE.
--   Cada luz es una salida de 1 bit. Las duraciones son generics: el mismo VHDL sirve para simular
--   (pocos ciclos) y para verlo en la placa (muchos ciclos, en placa.yaml).
-- Simularlo (desde construye/M05-01-cerradura):
--   mkdir -p build
--   ghdl -a --std=08 --workdir=build semaforo.vhd semaforo_tb.vhd
--   ghdl -e --std=08 --workdir=build semaforo_tb
--   ghdl -r --std=08 --workdir=build semaforo_tb --assert-level=error --wave=build/wave.ghw
library ieee;
use ieee.std_logic_1164.all;

entity semaforo is
  generic (
    T_VERDE : positive := 5;     -- ciclos en verde
    T_AMBAR : positive := 2;     -- ciclos en ámbar
    T_ROJO  : positive := 4      -- ciclos en rojo
  );
  port (
    clk, rst  : in  std_logic;   -- reloj y reset síncrono
    luz_verde : out std_logic;   -- 1 = luz encendida
    luz_ambar : out std_logic;
    luz_roja  : out std_logic
  );
end entity semaforo;

architecture rtl of semaforo is
  -- --- PASO 2: tipo enumerado y señales -----------------------------------
  type tipo_estado is (VERDE, AMBAR, ROJO);         -- un nombre por estado
  signal estado, estado_sig : tipo_estado;          -- estado actual y el del próximo flanco
  signal cuenta : natural range 0 to 1023 := 0;     -- ciclos que lleva en el estado actual
begin

  -- --- PASO 3: registro de estado y contador de tiempo --------------------
  registro: process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        estado <= VERDE;
        cuenta <= 0;
      else
        estado <= estado_sig;
        if estado_sig /= estado then
          cuenta <= 0;                              -- cambia de estado: el tiempo empieza de cero
        else
          cuenta <= cuenta + 1;                     -- sigue en el estado: un ciclo más
        end if;
      end if;
    end if;
  end process registro;

  -- --- PASO 4: salidas (Moore: dependen solo del estado) ------------------
  luz_verde <= '1' when estado = VERDE else '0';
  luz_ambar <= '1' when estado = AMBAR else '0';
  luz_roja  <= '1' when estado = ROJO  else '0';

  -- --- PASO 5: lógica de siguiente estado ---------------------------------
  siguiente: process (all)
  begin
    estado_sig <= estado;                           -- por defecto: quedarse (evita latches)
    case estado is
      when VERDE => if cuenta = T_VERDE - 1 then estado_sig <= AMBAR; end if;
      when AMBAR => if cuenta = T_AMBAR - 1 then estado_sig <= ROJO;  end if;
      when ROJO  => if cuenta = T_ROJO  - 1 then estado_sig <= VERDE; end if;
    end case;
  end process siguiente;

end architecture rtl;
