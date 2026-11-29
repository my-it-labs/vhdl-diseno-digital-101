-- Contador binario de 4 bits con reset síncrono y enable.
--   En cada flanco de subida de clk:
--     rst = '1'            -> q = 0
--     rst = '0', en = '1'  -> q = q + 1   (después de 15 viene 0: desborda solo)
--     rst = '0', en = '0'  -> q no cambia
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;                   -- unsigned y su "+"

entity contador4 is
  port (
    clk : in  std_logic;                    -- reloj
    rst : in  std_logic;                    -- reset síncrono, activo a '1'
    en  : in  std_logic;                    -- enable: '1' = cuenta en el flanco
    q   : out unsigned(3 downto 0)          -- la cuenta, de 0 a 15
  );
end entity contador4;

architecture rtl of contador4 is
  signal cuenta : unsigned(3 downto 0) := (others => '0');   -- 4 flip-flops
begin

  -- Proceso síncrono: todo lo asignado dentro de "if rising_edge(clk)" son flip-flops.
  contador: process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        cuenta <= (others => '0');          -- reset síncrono
      elsif en = '1' then
        cuenta <= cuenta + 1;               -- 15 + 1 = 0: un unsigned de 4 bits no tiene más
      end if;                               -- si en = '0', cuenta conserva su valor: memoria
    end if;
  end process contador;

  q <= cuenta;                              -- la salida es lo que guardan los flip-flops

end architecture rtl;
