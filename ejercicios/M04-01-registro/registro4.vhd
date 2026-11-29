-- Registro de 4 bits con reset síncrono y enable de carga.
--   En cada flanco de subida de clk:
--     rst = '1'            -> q = "0000"        (el reset gana)
--     rst = '0', en = '1'  -> q = d             (carga)
--     rst = '0', en = '0'  -> q no cambia       (memoria)
--   Entre flancos, q no cambia aunque d cambie.
library ieee;
use ieee.std_logic_1164.all;

entity registro4 is
  port (
    clk : in  std_logic;                      -- reloj
    rst : in  std_logic;                      -- reset síncrono, activo a '1'
    en  : in  std_logic;                      -- enable: '1' = carga d en el flanco
    d   : in  std_logic_vector(3 downto 0);   -- dato que se quiere guardar
    q   : out std_logic_vector(3 downto 0)    -- dato guardado
  );
end entity registro4;

architecture rtl of registro4 is
begin

  -- Proceso síncrono: la lista de sensibilidad (clk) lo DESPIERTA en cada cambio de clk;
  -- rising_edge(clk) FILTRA y solo deja pasar el flanco de subida.
  -- Todo lo que se asigna dentro del "if rising_edge" son flip-flops: aquí, 4.
  registro: process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        q <= (others => '0');                 -- reset síncrono: se mira solo en el flanco
      elsif en = '1' then
        q <= d;                               -- carga
      end if;                                 -- si en = '0', q conserva su valor: memoria
    end if;
  end process registro;

end architecture rtl;
