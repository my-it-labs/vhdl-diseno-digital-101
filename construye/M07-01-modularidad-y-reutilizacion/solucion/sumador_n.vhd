-- Sumador de N bits (ripple carry) que reutiliza sumador_completo: solución.
--   a + b + cin = (cout s) en binario, con a, b y s de N bits.
-- Necesita: semisumador.vhd y sumador_completo.vhd analizados ANTES que este fichero.
library ieee;
use ieee.std_logic_1164.all;

entity sumador_n is
  generic (
    N : positive := 4                            -- número de bits de a, b y s
  );
  port (
    a, b : in  std_logic_vector(N-1 downto 0);   -- números de N bits a sumar
    cin  : in  std_logic;                        -- acarreo que llega de un bloque anterior
    s    : out std_logic_vector(N-1 downto 0);   -- suma (N bits bajos del resultado)
    cout : out std_logic                         -- acarreo de salida (bit N del resultado)
  );
end entity sumador_n;

architecture estructural of sumador_n is

  -- c(i) es el acarreo que ENTRA en la columna i; c(N) es el que sale de la última
  signal c : std_logic_vector(N downto 0);

begin

  c(0) <= cin;                                   -- la columna 0 recibe el cin de fuera

  columnas: for i in 0 to N-1 generate           -- N copias del mismo sumador completo
    sumador_columna: entity work.sumador_completo
      port map (a => a(i), b => b(i), cin => c(i), s => s(i), cout => c(i+1));
  end generate columnas;

  cout <= c(N);                                  -- el acarreo de la última columna sale fuera

end architecture estructural;
