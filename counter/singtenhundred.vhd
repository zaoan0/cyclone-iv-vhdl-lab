lIBRARY ieee;
USE ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
use ieee.std_logic_arith.all;

ENTITY singtenhundred IS
 	PORT
		(inputdata   		: IN	integer range 0 to 9999;
		outputsingle,outputten,outputhundred,outputthousand		: OUT integer range 0 to 9);	---Output divider clock
END ;

ARCHITECTURE a OF singtenhundred IS
	SIGNAL	q1,q2,q3	: INTEGER RANGE 0 to 9;---Counting buffer
   BEGIN
	q1<=inputdata/10;
	q2<=q1/10;
	q3<=q2/10;
	outputsingle<=inputdata rem 10;
	outputten<=q1 rem 10;
	outputhundred<=q2 rem 10;
	outputthousand<=q3 rem 10;
END a;