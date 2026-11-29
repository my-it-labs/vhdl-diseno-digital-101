-- Testbench del sumador de N bits: barrido exhaustivo contra un modelo de referencia.
--   a + b + cin = (cout s) en binario
--   Con N = 4: a, b (4 bits) + cin (1 bit) = 9 bits -> 2^9 = 512 combinaciones
-- El tamaño del sumador lo fija la constante N de abajo: el mismo diseño vale para cualquier N.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity sumador_n_tb is
end entity sumador_n_tb;

architecture sim of sumador_n_tb is
  constant N : positive := 4;                   -- bits del sumador que se prueba
  constant T : time := 10 ns;                   -- duración de cada caso
  signal a, b : std_logic_vector(N-1 downto 0);
  signal cin  : std_logic;
  signal s    : std_logic_vector(N-1 downto 0);
  signal cout : std_logic;
begin

  dut: entity work.sumador_n
    generic map (N => N)                        -- el tb elige el tamaño
    port map (a => a, b => b, cin => cin, s => s, cout => cout);

  estimulos: process
    variable suma   : natural;                  -- modelo de referencia: a + b + cin
    variable es     : std_logic_vector(N-1 downto 0);
    variable ecout  : std_logic;
    variable casos  : natural := 0;
  begin
    for va in 0 to 2**N - 1 loop
      for vb in 0 to 2**N - 1 loop
        for vc in 0 to 1 loop
          a   <= std_logic_vector(to_unsigned(va, N));   -- entero -> bits
          b   <= std_logic_vector(to_unsigned(vb, N));
          cin <= '1' when vc = 1 else '0';
          wait for T;

          suma  := va + vb + vc;                          -- p. ej. 15 + 1 + 0 = 16 -> (1) 0000
          es    := std_logic_vector(to_unsigned(suma mod 2**N, N));
          ecout := '1' when suma >= 2**N else '0';

          assert s = es
            report to_string(va) & " + " & to_string(vb) & " + " & to_string(vc)
                 & ": se esperaba s=" & to_string(es)
                 & " pero el circuito da s=" & to_string(s)
            severity error;
          assert cout = ecout
            report to_string(va) & " + " & to_string(vb) & " + " & to_string(vc)
                 & ": se esperaba cout=" & to_string(ecout)
                 & " pero el circuito da cout=" & to_string(cout)
            severity error;
          casos := casos + 1;
        end loop;
      end loop;
    end loop;

    wait for T;                                  -- deja visible el último caso
    report "sumador_n (N=" & to_string(N) & "): " & to_string(casos) & " casos OK";
    std.env.finish;
  end process estimulos;

end architecture sim;
