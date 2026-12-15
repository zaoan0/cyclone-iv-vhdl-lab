library ieee;
use ieee.std_logic_1164.all;
entity ch61a is
    port(
         d0,d1,d2,d3,d4,d5:in std_logic_vector(7 downto 0);
			sel:in std_logic_vector(2 downto 0);
         q:out std_logic_vector(7 downto 0));
end ;
architecture a of ch61a is 
begin
   process(sel)                                         
   begin
     case sel is
       when "000"=>q<=d0;
       when "001"=>q<=d1;
       when "010"=>q<=d2;
       when "011"=>q<=d3;
       when "100"=>q<=d4;
       when "101"=>q<=d5;
       when others=>null;
     end case;
   end process;
end ;

