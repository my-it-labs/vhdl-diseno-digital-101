-- Demo de tipos de datos: un testbench que no prueba ningún circuito, solo IMPRIME con report
-- ejemplos de cada tipo. Termina siempre bien: es un recorrido, no una comprobación.
--
--   mkdir -p build
--   ghdl -a --std=08 --workdir=build tipos_tb.vhd
--   ghdl -e --std=08 --workdir=build tipos_tb
--   ghdl -r --std=08 --workdir=build tipos_tb
library ieee;
use ieee.std_logic_1164.all;    -- std_logic, std_logic_vector
use ieee.numeric_std.all;       -- unsigned, signed, to_integer, to_unsigned...

entity tipos_tb is
end entity tipos_tb;

architecture sim of tipos_tb is
  -- std_logic: una señal sin valor inicial empieza en 'U' (sin inicializar)
  signal sin_valor : std_logic;
  -- dos sentencias que escriben la MISMA señal (dos drivers): la resolución decide
  signal choque    : std_logic;   -- '0' y '1' a la vez      -> 'X'
  signal bus_z     : std_logic;   -- 'Z' (suelto) y '1'      -> '1'

  -- integer con rango: el simulador vigila que no se salga
  subtype digito_t is integer range 0 to 9;

  -- tipo enumerado: una lista de nombres (así se escriben los estados de una FSM)
  type estado_t is (REPOSO, CONTANDO, FIN);

  -- array: una tabla de tamaño fijo; como constant es una ROM
  -- (segmentos "abcdefg" de los dígitos 0 a 3, activos a 1)
  type rom_t is array (0 to 3) of std_logic_vector(6 downto 0);
  constant ROM_7SEG : rom_t := ("1111110", "0110000", "1101101", "1111001");

  -- record: varios campos con nombre, de tipos distintos
  type muestra_t is record
    canal : natural range 0 to 7;
    valor : unsigned(7 downto 0);
    valida : boolean;
  end record;

  -- constant: un valor con nombre que no cambia
  constant ANCHO : positive := 8;
begin

  choque <= '0';                -- driver 1
  choque <= '1';                -- driver 2 (en un diseño real, un error)
  bus_z  <= 'Z';                -- driver 1: "no conduzco"
  bus_z  <= '1';                -- driver 2

  recorrido: process
    variable d   : digito_t := 7;
    variable n   : natural  := 0;
    variable e   : estado_t := REPOSO;
    variable m   : muestra_t;
    variable v8  : std_logic_vector(ANCHO - 1 downto 0) := x"A5";
    constant C4  : std_logic_vector(3 downto 0) := "1111";
  begin
    wait for 1 ns;              -- deja que las señales tomen su valor

    report "--- std_logic: 9 valores ---";
    for v in std_ulogic loop    -- recorre el tipo entero, de 'U' a '-'
      report "valor " & std_ulogic'image(v);
    end loop;
    report "sin_valor = " & to_string(sin_valor) & "   (nadie la ha escrito)";
    report "choque    = " & to_string(choque)    & "   ('0' y '1' a la vez)";
    report "bus_z     = " & to_string(bus_z)     & "   ('Z' y '1': gana '1')";

    report "--- std_logic_vector ---";
    report "v8 = " & to_string(v8) & "  hex " & to_hstring(v8)
         & "  longitud " & integer'image(v8'length)
         & "  rango " & integer'image(v8'left) & " downto " & integer'image(v8'right);
    report "v8(7) = " & to_string(v8(7)) & "  v8(3 downto 0) = " & to_string(v8(3 downto 0));

    report "--- unsigned / signed: los mismos bits, otro número ---";
    report "C4 = " & to_string(C4)
         & "  unsigned -> " & integer'image(to_integer(unsigned(C4)))
         & "  signed -> "   & integer'image(to_integer(signed(C4)));

    report "--- integer, natural, boolean ---";
    report "d (digito_t, 0 a 9) = " & integer'image(d)
         & "  natural n = " & integer'image(n)
         & "  integer'high = " & integer'image(integer'high);
    report "(3 <= 5) = " & boolean'image(3 <= 5)
         & "   (3 /= 3) = " & boolean'image(3 /= 3);

    report "--- tipo enumerado ---";
    report "e = " & estado_t'image(e) & "  posicion " & integer'image(estado_t'pos(e))
         & "  siguiente " & estado_t'image(estado_t'succ(e))
         & "  ultimo " & estado_t'image(estado_t'high);

    report "--- array (ROM constante) ---";
    for i in ROM_7SEG'range loop
      report "ROM_7SEG(" & integer'image(i) & ") = " & to_string(ROM_7SEG(i));
    end loop;

    report "--- record ---";
    m := (canal => 3, valor => x"2A", valida => true);
    report "m.canal = " & integer'image(m.canal)
         & "  m.valor = " & integer'image(to_integer(m.valor))
         & "  m.valida = " & boolean'image(m.valida);

    report "--- conversiones ---";
    report "to_integer(unsigned(""0110"")) = " & integer'image(to_integer(unsigned'("0110")));
    report "std_logic_vector(to_unsigned(5, 4)) = " & to_string(std_logic_vector(to_unsigned(5, 4)));
    report "std_logic_vector(to_signed(-3, 4))  = " & to_string(std_logic_vector(to_signed(-3, 4)));
    report "ROM_7SEG(to_integer(unsigned(""10""))) = "
         & to_string(ROM_7SEG(to_integer(unsigned'("10"))));

    report "tipos_tb: recorrido terminado";
    std.env.finish;
  end process recorrido;

end architecture sim;
