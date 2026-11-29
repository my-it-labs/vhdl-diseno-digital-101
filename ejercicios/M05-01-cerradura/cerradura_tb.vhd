-- Testbench de cerradura: pulsa secuencias de teclas y comprueba si se abre (5 casos).
-- Es la ESPECIFICACIÓN: si un caso falla, se arregla el diseño, no el testbench.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity cerradura_tb is          -- sin puertos: el testbench es el mundo exterior
end entity cerradura_tb;

architecture sim of cerradura_tb is
  constant T            : time     := 10 ns;   -- periodo del reloj
  constant CICLOS_PULSO : positive := 1;       -- ciclos que dura el pulso de cada tecla
  signal clk          : std_logic := '0';      -- con valor inicial: not 'U' = 'U' y no oscilaría
  signal rst          : std_logic := '0';
  signal tecla_valida : std_logic := '0';
  signal tecla        : std_logic_vector(3 downto 0) := x"0";
  signal abierta      : std_logic;
  signal fin          : boolean := false;
begin

  clk <= not clk after T/2 when not fin;       -- reloj de 10 ns hasta que acaba la prueba

  dut: entity work.cerradura                   -- DUT = Device Under Test, el circuito que se prueba
    port map (clk => clk, rst => rst, tecla_valida => tecla_valida, tecla => tecla, abierta => abierta);

  estimulos: process
    -- Pulsa una tecla: pone su valor y tecla_valida = 1 durante CICLOS_PULSO flancos, y luego la suelta
    procedure pulsar(k : natural) is
    begin
      tecla        <= std_logic_vector(to_unsigned(k, 4));
      tecla_valida <= '1';
      for i in 1 to CICLOS_PULSO loop
        wait until rising_edge(clk);
      end loop;
      wait for 1 ns;                           -- lejos del flanco, como hace la placa
      tecla_valida <= '0';
      wait until rising_edge(clk);
      wait for 1 ns;
    end procedure;

    -- Reset síncrono: rst = 1 durante un flanco
    procedure reset is
    begin
      rst <= '1';
      wait until rising_edge(clk);
      wait for 1 ns;
      rst <= '0';
    end procedure;

    -- Compara la salida con lo esperado después de una secuencia
    procedure comprobar(caso : string; esperado : std_logic) is
    begin
      assert abierta = esperado
        report caso & ": se esperaba abierta=" & to_string(esperado)
             & ", pero el circuito da abierta=" & to_string(abierta)
        severity error;
    end procedure;
  begin
    --  secuencia            abierta
    reset;
    pulsar(1); pulsar(2); pulsar(3);
    comprobar("1-2-3",            '1');      -- el código abre

    pulsar(9);
    comprobar("1-2-3 y luego 9",  '1');      -- abierta sigue abierta, pulses lo que pulses

    reset;
    comprobar("reset",            '0');      -- el reset la cierra

    pulsar(1); pulsar(2); pulsar(4);
    comprobar("1-2-4",            '0');      -- una tecla mal: no abre

    pulsar(1); pulsar(1); pulsar(2); pulsar(3);
    comprobar("1-1-2-3",          '0');      -- en esta versión no abre (ver el reto)
    wait for T;                              -- deja visible el último caso en las ondas

    report "cerradura: 5 casos OK";
    fin <= true;                             -- para el reloj
    std.env.finish;                          -- fin de la simulación
  end process estimulos;

end architecture sim;
