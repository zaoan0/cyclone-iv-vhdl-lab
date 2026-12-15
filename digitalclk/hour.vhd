LIBRARY ieee;
USE ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
use ieee.std_logic_arith.all;

ENTITY hour IS
    generic(number:integer:=23);
	PORT
	(inclkmin   		: IN	STD_LOGIC;---second clk
	 onehz        : in  std_logic;---oneHz
	 addsub        : in  std_logic;---add or sub correct;
	 correct       : in  std_logic;---correct clk
	 enhour        : in std_logic;---correct hour low levle
	outputdata     : out INTEGER RANGE 0 to 59:=0
	);	---Output divider clock
END ;

ARCHITECTURE a OF hour IS
	SIGNAL	countbuffera,countbufferb	: INTEGER RANGE 0 to 59:=0;---Counting buffer 
   signal  countlogic: std_logic;---Output clock driving signal
   signal enabcorrecthour: std_logic;	
BEGIN
PROCESS (inclkmin,correct,addsub,countbufferb,countbuffera)
BEGIN	
if correct='0'  then
   countbufferb<=countbuffera;
elsiF (inclkmin'EVENT AND inclkmin= '1') THEN			
			IF (countbufferb<number) THEN---If less than number
					countbufferb<=countbufferb+1;---accumulation				
			else	           
               countbufferb<=0;---If count to number, the count buffer is cleared
         END IF;		
END IF;
END PROCESS;
 enabcorrecthour<=correct or enhour;
PROCESS (addsub,enabcorrecthour)---set alarm clock minute
BEGIN	
if enabcorrecthour='0'  then
   if onehz'event and 	onehz='1' then
       if addsub='1' then
		     if countbuffera<23 then
			     countbuffera<=countbuffera+1;
				else
				  countbuffera<=0;
				end if;
		 else
		     if countbuffera>0 then
			     countbuffera<=countbuffera-1;
				else
				  countbuffera<=23;
				end if;
		 end if;
	end if;	 
end if;	
end process;	  
--countoutput<= countlogic;---output signal
outputdata<=countbufferb;	
END a;