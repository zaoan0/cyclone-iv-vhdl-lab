LIBRARY ieee;
USE ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
use ieee.std_logic_arith.all;

ENTITY mux21 IS
    PORT
	(enableswith   		: IN	STD_LOGIC;---50MHz system clock on circuit board
	 indataa,indatab     : in std_logic_vector(13 downto 0);  ---input data
	outputdata		: OUT 	std_logic_vector(13 downto 0));	---Output data
END ;

ARCHITECTURE a OF mux21 IS
BEGIN
	PROCESS (enableswith)
	BEGIN	
		IF (enableswith='1') THEN			
			outputdata<=indataa;---output module				
			else	           
              outputdata<=indatab;---output count value
      END IF;			
	END PROCESS;
END a;