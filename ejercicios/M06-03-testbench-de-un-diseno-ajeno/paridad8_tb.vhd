-- Testbench de paridad8: lo escribes tú, paso a paso, a partir de la ESPECIFICACIÓN de la cabecera de
-- paridad8.vhd (no de su código: el diseño es una caja negra).
--
-- Tal como está, analiza, simula y pasa... sin probar nada: dice «0 casos OK».
--   cd ejercicios/M06-03-testbench-de-un-diseno-ajeno
--   mkdir -p build
--   ghdl -a --std=08 --workdir=build paridad8.vhd paridad8_tb.vhd
--   ghdl -e --std=08 --workdir=build paridad8_tb
--   ghdl -r --std=08 --workdir=build paridad8_tb --assert-level=error --wave=build/wave.ghw
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity paridad8_tb is           -- sin puertos: el testbench es el mundo exterior
end entity paridad8_tb;

architecture sim of paridad8_tb is
  constant T : time := 10 ns;   -- duración de cada caso
  signal d          : std_logic_vector(7 downto 0) := (others => '0');
  signal par, impar : std_logic;
begin

  dut: entity work.paridad8     -- DUT = Device Under Test, el circuito que se prueba
    port map (d => d, par => par, impar => impar);

  estimulos: process
    variable casos : natural := 0;   -- cuántos casos se han comprobado

    -- DECLARACIONES: aquí van tus procedimientos, funciones y variables

  begin

    -- CASOS: aquí van tus casos de prueba

    wait for T;                 -- deja visible el último caso en las ondas
    report "paridad8: " & to_string(casos) & " casos OK";
    std.env.finish;             -- fin de la simulación
  end process estimulos;

end architecture sim;
