LIBRARY ieee;
USE ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
use ieee.std_logic_arith.all;

ENTITY counter IS
 	PORT
		(inclk   		: IN	STD_LOGIC;---input clock(1Hz)
		indata         : integer range 0 to 9999 := 60;
		addsubcontrol  : in std_logic;--Addition and subtraction control
		countoutput		: OUT integer range 0 to 9999);	---Output divider clock
END ;

ARCHITECTURE a OF counter IS
	SIGNAL	countbuffer	: INTEGER RANGE 0 to 9999;---Counting buffer
   BEGIN
	PROCESS (inclk,addsubcontrol)
	BEGIN	
		IF (inclk'EVENT AND inclk= '1') THEN			
				IF (addsubcontrol='1') THEN
			      if countbuffer<indata  then	
						countbuffer<=countbuffer+1;---Addition	
					else
					   countbuffer<=0;
					end if;
				else
					if countbuffer>0  then	
						countbuffer<=countbuffer-1;---subtraction	
					else
					   countbuffer<=indata;
					end if;
             END IF;
		 end if;			
	END PROCESS;
countoutput<= countbuffer;---output count value	
END a;