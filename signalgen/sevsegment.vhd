library ieee;
use ieee.std_logic_1164.all;
entity sevsegment is
  port (data: in std_logic_vector(3 downto 0);---the value to be displayed
      ABCDEFG: out std_logic_vector(6 downto 0));---The seven section of digital tube ABCDEFG
end;
architecture behav of sevsegment is
  begin
ABCDEFG <= "0000001" when data="0000" else ---Common anode mode
         "1001111" when data="0001" else
         "0010010" when data="0010" else
         "0000110" when data="0011" else
         "1001100" when data="0100" else
         "0100100" when data="0101" else
         "0100000" when data="0110" else
         "0001111" when data="0111" else
         "0000000" when data="1000" else
			"0000100" when data="1001" else
         "1111111";
end behav;