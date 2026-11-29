-- Solución de «Constrúyelo tú» (M06-01): el testbench completo del comparador de 4 bits.
-- Para simularlo, cópialo encima de construye/M06-01-casos-dirigidos-y-exhaustivos/comparador4_tb.vhd:
--   cd construye/M06-01-casos-dirigidos-y-exhaustivos
--   mkdir -p build
--   ghdl -a --std=08 --workdir=build comparador4.vhd comparador4_tb.vhd
--   ghdl -e --std=08 --workdir=build comparador4_tb
--   ghdl -r --std=08 --workdir=build comparador4_tb --assert-level=error --wave=build/wave.ghw
--
-- Al final se comprueba la COBERTURA: que se han probado todos los casos que se esperaban
-- (los dirigidos + las 16 x 16 = 256 combinaciones del barrido exhaustivo).
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity comparador4_tb is        -- sin puertos: el testbench es el mundo exterior
end entity comparador4_tb;

architecture sim of comparador4_tb is
  constant T         : time    := 10 ns;   -- duración de cada caso
  constant DIRIGIDOS : natural := 8;       -- cuántos casos dirigidos escribes en el paso 2
  signal a, b               : unsigned(3 downto 0) := (others => '0');  -- valor inicial: sin avisos «metavalue» en 0 ns
  signal igual, mayor, menor : std_logic;
begin

  dut: entity work.comparador4  -- DUT = Device Under Test, el circuito que se prueba
    port map (a => a, b => b, igual => igual, mayor => mayor, menor => menor);

  estimulos: process
    variable casos         : natural := 0;   -- cobertura: cuántos casos se han comprobado
    variable eig, ema, eme : std_logic;      -- salidas esperadas (modelo de referencia, paso 3)

    -- Aplica a y b, espera y compara las tres salidas con lo esperado; cuenta el caso
    procedure probar(va, vb : natural; e_igual, e_mayor, e_menor : std_logic) is
    begin
      a <= to_unsigned(va, 4);
      b <= to_unsigned(vb, 4);
      wait for T;               -- el tiempo solo avanza con wait
      assert igual = e_igual and mayor = e_mayor and menor = e_menor
        report "a=" & to_string(va) & " b=" & to_string(vb)
             & ": se esperaba igual,mayor,menor = " & to_string(e_igual) & to_string(e_mayor) & to_string(e_menor)
             & ", pero el circuito da " & to_string(igual) & to_string(mayor) & to_string(menor)
        severity error;
      casos := casos + 1;
    end procedure;

  begin

    -- --- PASO 2: casos dirigidos ---------------------------------------------
    -- Casos dirigidos: los elige una persona, cada uno para comprobar algo concreto
    --      a   b   igual mayor menor
    probar( 0,  0,  '1',  '0',  '0');   -- iguales en el límite inferior
    probar(15, 15,  '1',  '0',  '0');   -- iguales en el límite superior
    probar( 9,  9,  '1',  '0',  '0');   -- iguales en medio
    probar( 0, 15,  '0',  '0',  '1');   -- extremos: el mínimo contra el máximo
    probar(15,  0,  '0',  '1',  '0');   -- y al revés
    probar( 7,  8,  '0',  '0',  '1');   -- vecinos que cambian todos los bits: 0111 / 1000
    probar( 8,  7,  '0',  '1',  '0');   -- y al revés
    probar( 1,  0,  '0',  '1',  '0');   -- diferencia mínima, en el bit de menos peso
    report "dirigidos: " & to_string(casos) & " casos";

    -- --- PASO 3: barrido exhaustivo con modelo de referencia -----------------
    -- Barrido exhaustivo: las 16 x 16 = 256 combinaciones de a y b
    for va in 0 to 15 loop
      for vb in 0 to 15 loop
        -- Modelo de referencia: lo que DEBE salir, calculado con enteros
        eig := '1' when va = vb else '0';
        ema := '1' when va > vb else '0';
        eme := '1' when va < vb else '0';
        probar(va, vb, eig, ema, eme);  -- aplica, compara y cuenta
      end loop;
    end loop;
    report "barrido exhaustivo: " & to_string(casos) & " casos en total";

    wait for T;                 -- deja visible el último caso en las ondas
    -- Cobertura: si falta un caso (o sobra), el testbench no ha probado lo que promete
    assert casos = DIRIGIDOS + 256
      report "se esperaban " & to_string(DIRIGIDOS + 256) & " casos y se han probado " & to_string(casos)
      severity error;
    report "comparador4: " & to_string(casos) & " casos OK";
    std.env.finish;             -- fin de la simulación
  end process estimulos;

end architecture sim;
