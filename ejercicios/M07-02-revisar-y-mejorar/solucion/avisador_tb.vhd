-- Testbench del avisador: con la habilitación activa (en = '1'), la cuenta avanza un paso
-- cada 50 ciclos de reloj, va de 0 a 20 y vuelve a 0; el aviso se enciende de 15 a 20.
-- Es la ESPECIFICACIÓN: si un caso falla, se arregla el diseño, no el testbench.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity avisador_tb is
end entity avisador_tb;

architecture sim of avisador_tb is
  constant T    : time := 10 ns;                 -- periodo del reloj
  constant PASO : time := 50 * T;                -- la cuenta avanza cada 50 ciclos
  signal clk    : std_logic := '0';
  signal rst    : std_logic := '1';
  signal en     : std_logic := '1';
  signal cuenta : std_logic_vector(4 downto 0);
  signal aviso  : std_logic;
  signal fin    : boolean := false;
begin

  clk <= not clk after T/2 when not fin;         -- reloj de 100 MHz mientras dure la prueba

  dut: entity work.avisador
    port map (clk => clk, rst => rst, en => en, cuenta => cuenta, aviso => aviso);

  estimulos: process
    variable casos : natural := 0;               -- casos comprobados

    -- Compara la cuenta y el aviso con lo esperado
    procedure probar(ecuenta : natural; eaviso : std_logic) is
    begin
      assert to_integer(unsigned(cuenta)) = ecuenta and aviso = eaviso
        report "en=" & to_string(en)
             & ": se esperaba cuenta=" & to_string(ecuenta) & " aviso=" & to_string(eaviso)
             & " pero el circuito da cuenta=" & to_string(to_integer(unsigned(cuenta)))
             & " aviso=" & to_string(aviso)
        severity error;
      casos := casos + 1;
    end procedure;

    -- Espera a que la cuenta cambie y se coloca en mitad de ese valor
    procedure siguiente is
    begin
      wait on cuenta for 2 * PASO;               -- si no cambia en 2 pasos, sigue (y falla)
      wait for PASO / 2;
    end procedure;

  begin
    wait for 2 * T;                              -- reset durante dos ciclos
    rst <= '0';
    wait for PASO / 2;
    probar(0, '0');                              -- tras el reset: cuenta 0, aviso apagado

    for n in 1 to 20 loop                        -- cuenta 1..20: aviso de 15 en adelante
      siguiente;
      if n >= 15 then probar(n, '1'); else probar(n, '0'); end if;
    end loop;

    for n in 0 to 3 loop                         -- vuelve a 0 y sigue: aviso apagado
      siguiente;
      probar(n, '0');
    end loop;

    -- Caso que faltaba: con la habilitación apagada, el aviso no se enciende
    en <= '0';
    for n in 4 to 16 loop                        -- ni por debajo ni por encima de 15
      siguiente;
      probar(n, '0');
    end loop;
    en <= '1';                                   -- al volver a habilitar, avisa
    wait for T;
    probar(16, '1');

    wait for T;
    report "avisador: " & to_string(casos) & " casos OK";
    fin <= true;
    std.env.finish;
  end process estimulos;

end architecture sim;
