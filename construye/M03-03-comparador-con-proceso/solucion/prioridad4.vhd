-- Solución: codificador de prioridad de 4 entradas con process(all), valores por defecto e if/elsif.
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
    -- Valores por defecto: lo que sale si ninguna rama dice otra cosa (r = "0000")
    idx    <= "00";
    valido <= '0';

    -- if/elsif mira las condiciones EN ORDEN: la primera que se cumple gana.
    -- Aquí la prioridad es justo lo que queremos: r(3) se mira primero.
    if r(3) = '1' then
      idx <= "11"; valido <= '1';
    elsif r(2) = '1' then
      idx <= "10"; valido <= '1';
    elsif r(1) = '1' then
      idx <= "01"; valido <= '1';
    elsif r(0) = '1' then
      idx <= "00"; valido <= '1';
    end if;                       -- sin else: con r = "0000" se quedan los valores por defecto
  end process codificar;

end architecture rtl;
