library ieee;
use ieee.std_logic_1164.all;

entity sevsegment is
  port (data: in std_logic_vector(3 downto 0);
      ABCDEFG: out std_logic_vector(6 downto 0));
end;

architecture behav of sevsegment is
begin
-- 共阳极：0=亮, 1=灭
-- 段序: a b c d e f g
ABCDEFG <= "0000001" when data="0000" else  -- 0
           "1001111" when data="0001" else  -- 1
           "0010010" when data="0010" else  -- 2
           "0000110" when data="0011" else  -- 3
           "1001100" when data="0100" else  -- 4
           "0100100" when data="0101" else  -- 5
           "0100000" when data="0110" else  -- 6
           "0001111" when data="0111" else  -- 7
           "0000000" when data="1000" else  -- 8
           "0000100" when data="1001" else  -- 9
           "0001000" when data="1010" else  -- A (10)
           "0011000" when data="1011" else  -- P (11)
           "1111111";                       -- 灭
end behav;
