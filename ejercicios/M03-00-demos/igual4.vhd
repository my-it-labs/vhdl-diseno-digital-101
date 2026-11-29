-- Demo del M03: la misma salida «a = b» descrita dos veces, fuera y dentro de un proceso.
library ieee;
use ieee.std_logic_1164.all;

entity igual4 is
  port (
    a, b     : in  std_logic_vector(3 downto 0);
    igual_c  : out std_logic;   -- con una asignación concurrente
    igual_p  : out std_logic    -- con un proceso combinacional
  );
end entity igual4;

architecture rtl of igual4 is
begin
  igual_c <= '1' when a = b else '0';

  comparar: process(all)
  begin
    igual_p <= '0';             -- valor por defecto
    if a = b then
      igual_p <= '1';           -- asignada dos veces: gana la última que se ejecuta
    end if;
  end process comparar;
end architecture rtl;
