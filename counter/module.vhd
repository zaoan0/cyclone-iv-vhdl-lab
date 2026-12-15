LIBRARY ieee;
USE ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
use ieee.std_logic_arith.all;

ENTITY module IS
 	PORT
		(inclk   		: IN	STD_LOGIC;---input clock(1Hz)
		Enableswitch   : in std_logic;---enable switch signal;
		addsubcontrol  : in std_logic;--Addition and subtraction control
		countoutput		: OUT integer range 0 to 9999);	---Output divider clock
END ;

ARCHITECTURE a OF module IS
	SIGNAL	countbuffer	: INTEGER RANGE 0 to 9999:=0116;---Counting buffer(initial modulus)
   BEGIN
	PROCESS (inclk,Enableswitch,addsubcontrol)
	BEGIN	
		IF (inclk'EVENT AND inclk= '1') THEN			
			IF (Enableswitch='0') THEN ---If less than number
				IF (addsubcontrol='1') THEN	
				  countbuffer<=countbuffer+1;---Addition				
				else	           
              countbuffer<=countbuffer-1;---subtraction
            END IF;
		   END IF;
      end if;			
	END PROCESS;
countoutput<= countbuffer;---output module value	
END a;