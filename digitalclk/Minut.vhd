LIBRARY ieee;
USE ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
use ieee.std_logic_arith.all;

ENTITY Minut IS
    generic(number:integer:=59);
	PORT
	(inclksecond   		: IN	STD_LOGIC;---second clk
	 oneHz                : in std_logic;----one hz
	 addsub        : in  std_logic;---add or sub correct;
	 correct       : in  std_logic;---correct clk
	 enhour        : in std_logic;
	outputdata     : out INTEGER RANGE 0 to 59:=0;
	countoutput		: OUT 	std_logic);	---Output divider clock
END ;

ARCHITECTURE a OF minut IS
	SIGNAL	countbuffera,countbufferb	: INTEGER RANGE 0 to 59:=0;---Counting buffer 
   signal  countlogic: std_logic;---Output clock driving signal	
BEGIN
PROCESS (inclksecond,correct,addsub,countbufferb,countbuffera)
BEGIN	
if correct='0'  then
   countbufferb<=countbuffera;
elsiF (inclksecond'EVENT AND inclksecond= '1') THEN			
			IF (countbufferb<number) THEN---If less than number
					countbufferb<=countbufferb+1;---accumulation	
					countlogic<='0';
			else	           
               countbufferb<=0;---If count to number, the count buffer is cleared
					countlogic<='1';
         END IF;		
END IF;
END PROCESS;

--process(correct, addsub,countbuffera)
--begin
 --if correct='0' and addsub='0' then
  -- if onehz'event and onehz='1' then
	--   if countbuffera<=59 then
	--	   countbuffera<=countbuffera+1;
	--	else
	--	   countbuffera<=0;
	--	end if;
	--end if;
--end if;
--end process; 

PROCESS (addsub,correct)---set alarm clock minute
BEGIN	
if correct='0'  and enhour ='1' then
   if onehz'event and 	onehz='1' then
       if addsub='1' then
		     if countbuffera<59 then
			     countbuffera<=countbuffera+1;
				else
				  countbuffera<=0;
				end if;
		 else
		     if countbuffera>0 then
			     countbuffera<=countbuffera-1;
				else
				  countbuffera<=59;
				end if;
		 end if;
	end if;	 
end if;	
end process;	  
countoutput<= countlogic;---output signal
outputdata<=countbufferb;	
END a;