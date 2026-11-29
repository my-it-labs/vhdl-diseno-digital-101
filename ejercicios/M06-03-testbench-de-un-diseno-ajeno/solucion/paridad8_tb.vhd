-- Testbench de paridad8, COMPLETO (solución del lab M06-03): ejemplos de la especificación,
-- esquinas, barrido exhaustivo de 256 bytes contra un modelo de referencia y cobertura.
-- Se escribe a partir de la ESPECIFICACIÓN de la cabecera de paridad8.vhd, no de su código.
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

    -- Aplica un byte, espera y compara par e impar con lo esperado; cuenta el caso
    procedure probar(vd : std_logic_vector(7 downto 0); epar : std_logic) is
    begin
      d <= vd;
      wait for T;               -- el tiempo solo avanza con wait
      assert par = epar and impar = not epar
        report "d=" & to_string(vd) & ": se esperaba par=" & to_string(epar) & " impar=" & to_string(not epar)
             & ", pero el circuito da par=" & to_string(par) & " impar=" & to_string(impar)
        severity error;
      casos := casos + 1;
    end procedure;

    -- Modelo de referencia: cuenta los bits a '1' (otra forma de calcularlo, no la del diseño)
    function unos(v : std_logic_vector) return natural is
      variable n : natural := 0;
    begin
      for i in v'range loop     -- v'range = los índices de v, sean cuantos sean
        if v(i) = '1' then
          n := n + 1;
        end if;
      end loop;
      return n;
    end function;

    variable v    : std_logic_vector(7 downto 0);   -- byte del barrido
    variable epar : std_logic;                      -- par esperado según el modelo

  begin

    -- CASOS: aquí van tus casos de prueba

    -- Los ejemplos de la especificación
    --       d          par
    probar("00000000", '1');    -- 0 unos
    probar("00000111", '0');    -- 3 unos
    probar("00011000", '1');    -- 2 unos

    -- Esquinas: un solo 1 en cada posición (1 uno -> impar) y todos a 1 (8 unos -> par)
    probar("00000001", '0');
    probar("00000010", '0');
    probar("00000100", '0');
    probar("00001000", '0');
    probar("00010000", '0');
    probar("00100000", '0');
    probar("01000000", '0');
    probar("10000000", '0');
    probar("11111111", '1');
    report "dirigidos: " & to_string(casos) & " casos";

    -- Barrido exhaustivo: los 256 bytes contra el modelo de referencia
    for n in 0 to 255 loop
      v := std_logic_vector(to_unsigned(n, 8));     -- entero -> bits
      epar := '1' when unos(v) mod 2 = 0 else '0';   -- par si el número de unos es par
      probar(v, epar);
    end loop;
    report "barrido exhaustivo: 256 casos";

    -- Cobertura: 3 ejemplos + 9 esquinas + 256 del barrido
    assert casos = 3 + 9 + 256
      report "se esperaban " & to_string(3 + 9 + 256) & " casos y se han probado " & to_string(casos)
      severity error;

    wait for T;                 -- deja visible el último caso en las ondas
    report "paridad8: " & to_string(casos) & " casos OK";
    std.env.finish;             -- fin de la simulación
  end process estimulos;

end architecture sim;
