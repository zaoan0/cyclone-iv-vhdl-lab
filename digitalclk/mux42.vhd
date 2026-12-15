lIBRARY ieee;
USE ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
use ieee.std_logic_arith.all;

ENTITY mux42 IS
 	PORT
		(inputalarmhour,inputalarmmin,inputtimehour,inputtimemin   		: IN	integer range 0 to 59;
		 selectout              :in std_logic;---high output time,lowe output alarm clock
		 beep                   : out std_logic;
		outputhour,outputmin		: OUT integer range 0 to 59);	---Output hour and minute
END ;

ARCHITECTURE a OF mux42 IS
	SIGNAL	q1,q2	: INTEGER RANGE 0 to 9;---Counting buffer 
   BEGIN
process(selectout,inputalarmhour,inputalarmmin,inputtimehour,inputtimemin)
begin
	if selectout='1' then
		outputhour<=inputtimehour;
		outputmin<=inputtimemin;
	else
		outputhour<=inputalarmhour;
		outputmin<=inputalarmmin;
	end if;
end process;

process (inputalarmhour,inputalarmmin,inputtimehour,inputtimemin)
begin
  if (inputalarmhour=inputtimehour and inputalarmmin=inputtimemin)
     or inputtimemin=0 then
		beep<='0';
	else
	   beep<='1';
	end if;
end process;
END a;