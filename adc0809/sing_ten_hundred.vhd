lIBRARY ieee;
USE ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
use ieee.std_logic_arith.all;

ENTITY sing_ten_hundred IS
 	PORT
		(inputdata   		: IN	integer range 0 to 255;
		outputsingle,outputten,outputhundred		: OUT integer range 0 to 9);	---Output divider clock
END ;

ARCHITECTURE a OF sing_ten_hundred IS
	SIGNAL	q1,q2	: INTEGER RANGE 0 to 99;---Counting buffer 
   BEGIN
	q1<=inputdata/10;
	q2<=q1/10;
	outputsingle<=inputdata rem 10;
	outputten<=q1 rem 10;
	outputhundred<=q2 rem 10;
END a;