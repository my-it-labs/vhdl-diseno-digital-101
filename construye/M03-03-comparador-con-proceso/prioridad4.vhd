-- Constrúyelo tú: un CODIFICADOR DE PRIORIDAD de 4 entradas, con un proceso combinacional.
--   r      : cuatro peticiones (r(3) es la más prioritaria, r(0) la que menos)
--   idx    : el número (0..3) de la petición activa MÁS ALTA
--   valido : '1' si hay alguna petición; con r = "0000", valido = '0' e idx = "00"
--   Ejemplo: r = "0110" -> idx = "10" (gana r(2)), valido = '1'
-- Simúlalo (en esta carpeta):
--   mkdir -p build
--   ghdl -a --std=08 --workdir=build prioridad4.vhd prioridad4_tb.vhd
--   ghdl -e --std=08 --workdir=build prioridad4_tb
--   ghdl -r --std=08 --workdir=build prioridad4_tb --assert-level=error --wave=build/wave.ghw
library ieee;
use ieee.std_logic_1164.all;

entity prioridad4 is
  port (
    r      : in  std_logic_vector(3 downto 0);   -- peticiones
    idx    : out std_logic_vector(1 downto 0);   -- cuál gana
    valido : out std_logic                       -- hay alguna petición
  );
end entity prioridad4;

architecture rtl of prioridad4 is
begin

  codificar: process(all)
  begin
    -- --- PASO 2: valores por defecto -----------------------------------
    -- (pega aquí el bloque del paso 2)

    -- --- PASO 3: quién gana (if/elsif, del bit más alto al más bajo) -----
    -- (pega aquí el bloque del paso 3)
  end process codificar;

end architecture rtl;
