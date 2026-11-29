-- Testbench de prioridad4: EXHAUSTIVO, las 16 combinaciones de r.
-- Modelo de referencia: recorrer los bits de arriba abajo y quedarse con el primero a '1'.
-- Es la ESPECIFICACIÓN: si un caso falla, se arregla el diseño, no el testbench.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity prioridad4_tb is
end entity prioridad4_tb;

architecture sim of prioridad4_tb is
  constant T : time := 10 ns;
  signal r      : std_logic_vector(3 downto 0) := "0000";
  signal idx    : std_logic_vector(1 downto 0);
  signal valido : std_logic;
begin

  dut: entity work.prioridad4
    port map (r => r, idx => idx, valido => valido);

  estimulos: process
    variable casos : natural := 0;
    variable vr    : std_logic_vector(3 downto 0);
    variable eidx  : std_logic_vector(1 downto 0);
    variable ev    : std_logic;
  begin
    for i in 0 to 15 loop
      vr := std_logic_vector(to_unsigned(i, 4));
      r  <= vr;
      wait for T;
      -- Modelo de referencia: el bit '1' más alto
      eidx := "00";
      ev   := '0';
      for k in 0 to 3 loop                -- de abajo arriba: el último que encuentra es el más alto
        if vr(k) = '1' then
          eidx := std_logic_vector(to_unsigned(k, 2));
          ev   := '1';
        end if;
      end loop;
      assert idx = eidx and valido = ev
        report "r=" & to_string(vr) & ": se esperaba idx=" & to_string(eidx) & " valido=" & to_string(ev)
             & ", pero el circuito da idx=" & to_string(idx) & " valido=" & to_string(valido)
        severity error;
      casos := casos + 1;
    end loop;
    wait for T;                 -- deja visible el último caso en las ondas

    report "prioridad4: " & integer'image(casos) & " casos OK";
    std.env.finish;
  end process estimulos;

end architecture sim;
