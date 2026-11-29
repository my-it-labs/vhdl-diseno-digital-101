-- Un flip-flop que se copia a sí mismo negado: q <= not q en cada flanco de subida.
-- Es un contador de 1 bit: 0, 1, 0, 1... y su salida tiene la mitad de frecuencia que clk.
library ieee;
use ieee.std_logic_1164.all;

entity conmuta is
  port (
    clk : in  std_logic;
    rst : in  std_logic;          -- reset síncrono
    q   : out std_logic
  );
end entity conmuta;

architecture rtl of conmuta is
  signal r : std_logic;           -- el flip-flop (q es una salida: se lee r)
begin
  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        r <= '0';
      else
        r <= not r;               -- lo que valga ahora, negado, en el próximo flanco
      end if;
    end if;
  end process;
  q <= r;
end architecture rtl;
