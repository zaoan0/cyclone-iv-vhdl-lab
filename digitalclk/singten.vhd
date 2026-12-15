lIBRARY ieee;
USE ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
use ieee.std_logic_arith.all;

ENTITY singten IS
 	PORT
		(inputdata   		: IN	integer range 0 to 59;
		outputten,outputsingle		: OUT integer range 0 to 9);	---Output divider clock
END ;

ARCHITECTURE a OF singten IS
	SIGNAL	q1,q2	: INTEGER RANGE 0 to 9;---Counting buffer 
   BEGIN
	q1<=inputdata/10;
	outputsingle<=inputdata rem 10;
	outputten<=q1 rem 10;
END a;