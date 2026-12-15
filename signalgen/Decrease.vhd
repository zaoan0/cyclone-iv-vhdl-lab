library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
entity Decrease is
  port(clk,reset:in std_logic;
       q:out std_logic_vector(7 downto 0));
end ;
architecture a of Decrease is
   signal tmp:std_logic_vector(7 downto 0);
begin
     process(clk,reset)
     begin
    if reset='0' then
       tmp<="11111111";
    elsif clk'event and clk='1' then
      if tmp="00000000"then
         tmp<="11111111";
     else
       tmp<=tmp-1;
    end if;
  end if;
  q<=tmp; 
 end process;
end;

