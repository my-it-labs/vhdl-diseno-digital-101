-- Registro de desplazamiento de 4 bits (solución de referencia).
--   En cada flanco de subida de clk:
--     rst = '1' -> q = "0000"
--     rst = '0' -> todos los bits se mueven una posición a la IZQUIERDA y din ENTRA POR LA DERECHA
--                  (por q(0)); el bit q(3) sale y se pierde.
--       q = 0000, din = 1  ->  0001  ->  (din = 0)  0010  ->  (din = 1)  0101
library ieee;
use ieee.std_logic_1164.all;

entity desplazamiento4 is
  port (
    clk : in  std_logic;                      -- reloj
    rst : in  std_logic;                      -- reset síncrono, activo a '1'
    din : in  std_logic;                      -- bit que entra por la derecha
    q   : out std_logic_vector(3 downto 0)    -- los 4 últimos bits que han entrado
  );
end entity desplazamiento4;

architecture rtl of desplazamiento4 is
  signal r         : std_logic_vector(3 downto 0);   -- lo que guardan los 4 flip-flops
  signal siguiente : std_logic_vector(3 downto 0);   -- lo que guardarán en el próximo flanco
begin

  -- Salida: q es una copia de lo que guardan los flip-flops
  q <= r;

  -- Registro: 4 flip-flops que, en cada flanco de subida, guardan "siguiente" (o 0 con reset)
  registro: process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        r <= (others => '0');
      else
        r <= siguiente;
      end if;
    end if;
  end process registro;

  -- Desplazamiento (combinacional): los 3 bits de abajo suben una posición y din entra por la derecha
  siguiente <= r(2 downto 0) & din;

end architecture rtl;
