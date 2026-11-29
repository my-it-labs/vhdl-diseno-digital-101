library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity avisador is
  port (
    clk : in  std_logic;
    r   : in  std_logic;
    e   : in  std_logic;
    q   : out std_logic_vector(4 downto 0);
    s   : out std_logic
  );
end entity;

architecture a of avisador is
  signal x1  : integer range 0 to 49;
  signal x2  : unsigned(4 downto 0);
  signal t   : std_logic;
  signal tmp : std_logic;
begin

  process(clk)
  begin
    if rising_edge(clk) then
      if r = '1' then
        x1 <= 0;
        x2 <= (others => '0');
        t  <= '0';
      else
        t <= '0';
        if x1 = 49 then
          x1 <= 0;
          t  <= '1';
        else
          x1 <= x1 + 1;
        end if;
        if t = '1' then
          if x2 = 20 then
            x2 <= (others => '0');
          else
            x2 <= x2 + 1;
          end if;
        end if;
      end if;
    end if;
  end process;

  process(x2)
  begin
    if x2 >= 15 then
      tmp <= '1';
      s   <= '1';
    elsif x2 = 0 then
      tmp <= '0';
      s   <= '0';
    end if;
  end process;

  q <= std_logic_vector(x2);
  s <= tmp and e;

end architecture;
