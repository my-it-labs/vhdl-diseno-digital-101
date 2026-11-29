-- Testbench de semaforo: comprueba la secuencia verde -> ámbar -> rojo -> verde y cuántos ciclos dura
-- cada luz (4 fases). Es la ESPECIFICACIÓN: si una fase falla, se arregla el diseño, no el testbench.
-- Las duraciones son generics del testbench y se pasan al diseño: se pueden cambiar sin editar nada
--   ghdl -r --std=08 --workdir=build semaforo_tb -gT_AMBAR=3 --assert-level=error
library ieee;
use ieee.std_logic_1164.all;

entity semaforo_tb is
  generic (
    T_VERDE : positive := 5;     -- ciclos que debe durar cada luz
    T_AMBAR : positive := 2;
    T_ROJO  : positive := 4
  );
end entity semaforo_tb;

architecture sim of semaforo_tb is
  constant T : time := 10 ns;                  -- periodo del reloj
  signal clk       : std_logic := '0';
  signal rst       : std_logic := '0';
  signal luz_verde, luz_ambar, luz_roja : std_logic;
  signal fin       : boolean := false;
begin

  clk <= not clk after T/2 when not fin;       -- reloj de 10 ns hasta que acaba la prueba

  dut: entity work.semaforo
    generic map (T_VERDE => T_VERDE, T_AMBAR => T_AMBAR, T_ROJO => T_ROJO)
    port map (clk => clk, rst => rst, luz_verde => luz_verde, luz_ambar => luz_ambar, luz_roja => luz_roja);

  estimulos: process
    -- Las tres luces como texto: "verde=1 ambar=0 rojo=0"
    impure function luces return string is
    begin
      return "verde=" & to_string(luz_verde) & " ambar=" & to_string(luz_ambar) & " rojo=" & to_string(luz_roja);
    end function;

    -- Una fase: cuenta los ciclos que las luces se quedan en (v, a, r) y lo compara con lo esperado
    procedure fase(nombre : string; v, a, r : std_logic; ciclos : positive) is
      variable n      : natural := 0;
      variable inicio : time;
    begin
      inicio := now;
      while luz_verde = v and luz_ambar = a and luz_roja = r and n <= ciclos loop
        wait until rising_edge(clk);
        wait for 1 ns;                         -- mira las luces 1 ns después de cada flanco
        n := n + 1;
      end loop;
      if n > ciclos then
        report nombre & ": se esperaban " & to_string(ciclos) & " ciclos, pero el circuito sigue en "
             & nombre & " despues de " & to_string(n) & " ciclos (" & luces & ")"
          severity error;
      else
        assert n = ciclos
          report nombre & ": se esperaban " & to_string(ciclos) & " ciclos con verde=" & to_string(v)
               & " ambar=" & to_string(a) & " rojo=" & to_string(r)
               & ", pero el circuito da " & to_string(n) & " ciclos (" & luces & ")"
          severity error;
        report nombre & ": " & to_string(n) & " ciclos, de " & to_string(inicio, ns) & " a " & to_string(now, ns);
      end if;
    end procedure;
  begin
    rst <= '1';                                -- reset síncrono: un flanco con rst = 1
    wait until rising_edge(clk);
    wait for 1 ns;
    rst <= '0';

    --    fase       verde ambar rojo  ciclos
    fase("verde",    '1',  '0',  '0',  T_VERDE);
    fase("ambar",    '0',  '1',  '0',  T_AMBAR);
    fase("rojo",     '0',  '0',  '1',  T_ROJO);
    fase("verde",    '1',  '0',  '0',  T_VERDE);   -- vuelve a empezar
    wait for T;                                -- deja visible el último ciclo en las ondas

    report "semaforo: 4 fases OK";
    fin <= true;
    std.env.finish;
  end process estimulos;

end architecture sim;
