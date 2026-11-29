-- Restador completo (solución): a - b - bin = d, con préstamo de salida bout.
-- Dos semirrestadores escritos como puertas, unidos por cables internos.
library ieee;
use ieee.std_logic_1164.all;

entity restador_completo is
  port (
    a, b : in  std_logic;       -- minuendo y sustraendo
    bin  : in  std_logic;       -- préstamo que pide la columna anterior
    d    : out std_logic;       -- diferencia
    bout : out std_logic        -- préstamo que se pide a la columna siguiente
  );
end entity restador_completo;

architecture rtl of restador_completo is
  -- --- PASO 2: los cables internos ------------------------------------
  signal d1 : std_logic;        -- a - b       (diferencia del primer semirrestador)
  signal p1 : std_logic;        -- préstamo de a - b
  signal p2 : std_logic;        -- préstamo de d1 - bin
begin

  -- --- PASO 3: la diferencia d -----------------------------------------
  d1 <= a xor b;                -- primer semirrestador: a - b
  d  <= d1 xor bin;             -- segundo semirrestador: d1 - bin

  -- --- PASO 4: el préstamo bout ----------------------------------------
  p1   <= (not a) and b;        -- 0 - 1 en la primera resta
  p2   <= (not d1) and bin;     -- 0 - 1 en la segunda resta
  bout <= p1 or p2;             -- se pide prestado si lo pide alguna de las dos

end architecture rtl;
