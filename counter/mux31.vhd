LIBRARY ieee;
USE ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
use ieee.std_logic_arith.all;

ENTITY mux31 IS
    PORT
	(		inclk   		: IN	STD_LOGIC;---input clock
	      inputdatasingle,inputdataten,inputdatahundred,inputdatathousand: in integer range 0 to 9;
			com		: OUT 	std_logic_vector(7 downto 0);---the 8 public signal of the seven digital tube
		   number  : out    integer range 0 to 9	);---the value to be displayed
END ;
ARCHITECTURE a OF mux31 IS
	signal countbuffer : integer range 0 to 7:=1;---Counting buffer
BEGIN
	counter: PROCESS (inclk)
	BEGIN
		IF (inclk'EVENT AND inclk= '1') THEN
			case countbuffer is
				when 	1=> countbuffer<=2;
				when 	2=> countbuffer<=3;
				when 	3=> countbuffer<=4;
				when 	4=> countbuffer<=1;
				when 	others=> null;
			end case;
		END IF;
	END PROCESS;

   mux81:PROCESS (countbuffer)---D1(thousand), D2(hundreds), D3(tens), D4(ones)
	BEGIN
		case countbuffer is
			when 	1=> com<="01111111"; number<=inputdatathousand; ---D1=com[7]=PIN_N1
			when 	2=> com<="10111111"; number<=inputdatahundred;  ---D2=com[6]=PIN_N2
			when 	3=> com<="11011111"; number<=inputdataten;      ---D3=com[5]=PIN_L1
			when 	4=> com<="11101111"; number<=inputdatasingle;   ---D4=com[4]=PIN_P3
			when 	others=> null;
		end case;
	END PROCESS;
END a;