-- Semáforo: una máquina de estados (FSM) de Moore con tiempo.  ESQUELETO de «Constrúyelo tú» (M05-01).
--   Pega en cada hueco «PASO N» el bloque de la página labs/M05-maquinas-de-estados/01-lab-cerradura.md.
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
  -- (pega aquí el bloque del paso 2)
begin

  -- --- PASO 3: registro de estado y contador de tiempo --------------------
  -- (pega aquí el bloque del paso 3)

  -- --- PASO 4: salidas (Moore: dependen solo del estado) ------------------
  -- (pega aquí el bloque del paso 4)

  -- --- PASO 5: lógica de siguiente estado ---------------------------------
  -- (pega aquí el bloque del paso 5)

end architecture rtl;
