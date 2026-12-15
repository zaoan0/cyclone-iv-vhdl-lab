LIBRARY ieee;
USE ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
use ieee.std_logic_arith.all;

ENTITY freqdivis IS
    generic(number:integer:=50000);
    PORT
    (inclk       : IN  STD_LOGIC;
     countoutput : OUT std_logic);
END;

ARCHITECTURE a OF freqdivis IS
    SIGNAL  countbuffer : INTEGER RANGE 0 to NUMBER := 0;
    signal  countlogic  : std_logic := '0';
BEGIN
    PROCESS (inclk)
    BEGIN
        IF rising_edge(inclk) THEN
            IF countbuffer < number THEN
                countbuffer <= countbuffer + 1;
            else
                countbuffer <= 0;
                countlogic  <= not countlogic;
            END IF;
        END IF;
    END PROCESS;
    countoutput <= countlogic;
END a;
