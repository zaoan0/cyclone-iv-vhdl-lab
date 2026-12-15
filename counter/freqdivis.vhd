LIBRARY ieee;
USE ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
use ieee.std_logic_arith.all;

ENTITY freqdivis IS
    generic(number:integer:=5000000);
	PORT
	(inclk   		: IN	STD_LOGIC;---50MHz system clock on circuit board
	countoutput		: OUT 	std_logic);	---Output divider clock
END ;

ARCHITECTURE a OF freqdivis IS
	SIGNAL	countbuffer	: INTEGER RANGE 0 to NUMBER;---Counting buffer 
   signal  countlogic: std_logic;---Output clock driving signal	
BEGIN
	PROCESS (inclk)
	BEGIN	
		IF (inclk'EVENT AND inclk= '1') THEN			
			IF (countbuffer<number) THEN---If less than number
					countbuffer<=countbuffer+1;---accumulation				
			else	           
               countbuffer<=1;---If count to number, the count buffer is cleared
               countlogic<=not countlogic;---signal flip    				
			END IF;		
      END IF;			
	END PROCESS;
countoutput<= countlogic;---output signal	
END a;