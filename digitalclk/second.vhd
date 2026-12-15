LIBRARY ieee;
USE ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
use ieee.std_logic_arith.all;

ENTITY second IS
    generic(number:integer:=59);
	PORT
	(inclk   		: IN	STD_LOGIC;---50MHz system clock on circuit board
	outputdata     : out INTEGER RANGE 0 to 59;
	countoutput		: OUT 	std_logic);	---Output divider clock
END ;

ARCHITECTURE a OF second IS
	SIGNAL	countbuffer	: INTEGER RANGE 0 to NUMBER;---Counting buffer 
   signal  countlogic: std_logic;---Output clock driving signal	
BEGIN
	PROCESS (inclk)
	BEGIN	
		IF (inclk'EVENT AND inclk= '0') THEN			
			IF (countbuffer<number) THEN---If less than number
					countbuffer<=countbuffer+1;---accumulation
	            countlogic<='0';				
			else	           
               countbuffer<=0;---If count to number, the count buffer is cleared
               countlogic<='1';---signal flip    				
			END IF;		
      END IF;			
	END PROCESS;
countoutput<= countlogic;---output signal	
outputdata<=countbuffer;
END a;