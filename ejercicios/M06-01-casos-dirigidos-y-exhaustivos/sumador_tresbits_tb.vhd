-- Testbench del sumador de tres bits. Es la ESPECIFICACIÓN: si un caso falla, se arregla el diseño.
--   a + b + cin = (cout s) en binario
--   Entradas: a, b (3 bits) + cin (1 bit) = 7 bits  -> 2^7 = 128 combinaciones
--   Salida:   cout & s = 4 bits (0..15)
--
-- Dos fases:
--   1. Casos dirigidos: escritos a mano, agrupados por lo que comprueban.
--   2. Barrido exhaustivo: las 128 combinaciones con bucles y un modelo de referencia.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity sumador_tresbits_tb is   -- sin puertos: el testbench es el mundo exterior
end entity sumador_tresbits_tb;

architecture sim of sumador_tresbits_tb is
  constant T : time := 10 ns;                   -- duración de cada caso
  signal a, b : std_logic_vector(2 downto 0);   -- números de 3 bits a sumar
  signal cin  : std_logic;                      -- acarreo que llega de un bloque anterior
  signal s    : std_logic_vector(2 downto 0);   -- suma (3 bits bajos del resultado)
  signal cout : std_logic;                      -- acarreo de salida (4.º bit del resultado)
begin

  dut: entity work.sumador_tresbits             -- DUT = Device Under Test, el circuito que se prueba
    port map (a => a, b => b, cin => cin, s => s, cout => cout);

  estimulos: process

    -- Aplica un caso y comprueba el resultado esperado (ecout & es)
    procedure probar(va, vb : std_logic_vector(2 downto 0); vcin : std_logic;
                     ecout : std_logic; es : std_logic_vector(2 downto 0)) is
    begin
      a   <= va;
      b   <= vb;
      cin <= vcin;
      wait for T;                               -- el tiempo solo avanza con wait
      assert cout = ecout and s = es
        report "a=" & to_string(va) & " b=" & to_string(vb) & " cin=" & to_string(vcin)
             & ": se esperaba " & to_string(ecout & es)
             & ", pero el circuito da " & to_string(cout & s)
        severity error;
    end procedure;

    variable esperado, obtenido : natural;      -- para el barrido exhaustivo

  begin

    ----------------------------------------------------------------------------
    -- FASE 1: casos dirigidos
    --         a      b     cin   cout  s          a + b + cin = n   (cout) s
    ----------------------------------------------------------------------------

    -- Neutro: sumar cero no cambia nada
    probar("000", "000", '0',  '0', "000");  --  0 + 0 + 0 =  0   (0) 000
    probar("101", "000", '0',  '0', "101");  --  5 + 0 + 0 =  5   (0) 101
    probar("000", "101", '0',  '0', "101");  --  0 + 5 + 0 =  5   (0) 101

    -- Acarreo de entrada: cin suma 1
    probar("000", "000", '1',  '0', "001");  --  0 + 0 + 1 =  1   (0) 001
    probar("010", "001", '1',  '0', "100");  --  2 + 1 + 1 =  4   (0) 100

    -- Sumas sin acarreo entre columnas
    probar("001", "010", '0',  '0', "011");  --  1 + 2 + 0 =  3   (0) 011
    probar("100", "010", '0',  '0', "110");  --  4 + 2 + 0 =  6   (0) 110

    -- Acarreo interno: se genera en una columna y pasa a la siguiente
    probar("001", "001", '0',  '0', "010");  --  1 + 1 + 0 =  2   (0) 010
    probar("011", "011", '0',  '0', "110");  --  3 + 3 + 0 =  6   (0) 110

    -- Propagación: el acarreo recorre las tres columnas
    probar("111", "001", '0',  '1', "000");  --  7 + 1 + 0 =  8   (1) 000
    probar("111", "000", '1',  '1', "000");  --  7 + 0 + 1 =  8   (1) 000

    -- Desbordamiento: el resultado no cabe en 3 bits -> cout = 1
    probar("100", "100", '0',  '1', "000");  --  4 + 4 + 0 =  8   (1) 000
    probar("110", "011", '0',  '1', "001");  --  6 + 3 + 0 =  9   (1) 001

    -- Máximos
    probar("111", "111", '0',  '1', "110");  --  7 + 7 + 0 = 14   (1) 110
    probar("111", "111", '1',  '1', "111");  --  7 + 7 + 1 = 15   (1) 111

    report "fase 1: 15 casos dirigidos OK";

    ----------------------------------------------------------------------------
    -- FASE 2: barrido exhaustivo (128 casos) contra el modelo de referencia
    ----------------------------------------------------------------------------
    for va in 0 to 7 loop
      for vb in 0 to 7 loop
        for vc in 0 to 1 loop
          a   <= std_logic_vector(to_unsigned(va, 3));   -- entero -> bits
          b   <= std_logic_vector(to_unsigned(vb, 3));
          cin <= '1' when vc = 1 else '0';
          wait for T;

          esperado := va + vb + vc;                      -- modelo de referencia
          obtenido := to_integer(unsigned(cout & s));    -- bits -> entero

          assert obtenido = esperado
            report to_string(va) & " + " & to_string(vb) & " + " & to_string(vc)
                 & ": se esperaba " & to_string(esperado)
                 & ", pero el circuito da " & to_string(obtenido)
            severity error;
        end loop;
      end loop;
    end loop;

    report "fase 2: 128 casos exhaustivos OK";

    wait for T;                                          -- deja visible el último caso en las ondas
    report "sumador_tresbits: 143 casos OK";
    std.env.finish;                                      -- fin de la simulación
  end process estimulos;

end architecture sim;
