-- Constrúyelo tú: un sumador de N bits (ripple carry) que REUTILIZA sumador_completo.
--   a + b + cin = (cout s) en binario, con a, b y s de N bits.
-- En vez de escribir N instancias a mano (como sumador_tresbits), un for ... generate
-- las repite: una columna por bit, y el acarreo de cada una entra en la siguiente.
--
-- Simúlalo desde esta carpeta (construye/M07-01-modularidad-y-reutilizacion):
--   mkdir -p build
--   ghdl -a --std=08 --workdir=build semisumador.vhd sumador_completo.vhd sumador_n.vhd sumador_n_tb.vhd
--   ghdl -e --std=08 --workdir=build sumador_n_tb
--   ghdl -r --std=08 --workdir=build sumador_n_tb --assert-level=error --wave=build/wave.ghw
library ieee;
use ieee.std_logic_1164.all;

entity sumador_n is
  generic (
    N : positive := 4                            -- número de bits de a, b y s
  );
  port (
    a, b : in  std_logic_vector(N-1 downto 0);   -- números de N bits a sumar
    cin  : in  std_logic;                        -- acarreo que llega de un bloque anterior
    s    : out std_logic_vector(N-1 downto 0);   -- suma (N bits bajos del resultado)
    cout : out std_logic                         -- acarreo de salida (bit N del resultado)
  );
end entity sumador_n;

architecture estructural of sumador_n is

  -- --- PASO 2: la señal de acarreos ------------------------------------
  -- (pega aquí el bloque del paso 2)

begin

  -- --- PASO 3: el acarreo de entrada -----------------------------------
  -- (pega aquí el bloque del paso 3)

  -- --- PASO 4: una columna por bit con for ... generate -----------------
  -- (pega aquí el bloque del paso 4)

  -- --- PASO 5: el acarreo de salida ------------------------------------
  -- (pega aquí el bloque del paso 5)

end architecture estructural;
