-- Sumador completo: suma tres bits.
--   a + b + cin = (cout s) en binario
-- Escrito con tres cables internos (s1, c1, c2) y cinco puertas:
--   a ──┬─ XOR ─ s1 ──┬─ XOR ─ s
--   b ──┘             │
--   cin ──────────────┴─ AND ─ c2 ──┐
--   a, b ─ AND ─ c1 ─────────────── OR ─ cout
library ieee;
use ieee.std_logic_1164.all;

entity sumador_completo is
  port (
    a, b : in  std_logic;       -- bits a sumar
    cin  : in  std_logic;       -- acarreo que llega de la columna anterior
    s    : out std_logic;       -- suma
    cout : out std_logic        -- acarreo que sale hacia la columna siguiente
  );
end entity sumador_completo;

architecture rtl of sumador_completo is
  -- zona de declaraciones: los cables internos (no son patillas)
  signal s1 : std_logic;        -- a XOR b
  signal c1 : std_logic;        -- acarreo de a + b
  signal c2 : std_logic;        -- acarreo de s1 + cin
begin
  -- cinco sentencias concurrentes = cinco puertas funcionando a la vez
  s1   <= a xor b;
  s    <= s1 xor cin;
  c1   <= a and b;
  c2   <= s1 and cin;
  cout <= c1 or c2;
end architecture rtl;
