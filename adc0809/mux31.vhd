LIBRARY ieee;
USE ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
use ieee.std_logic_arith.all;

ENTITY mux31 IS
    PORT
    (
        inclk               : IN    STD_LOGIC;  -- systemclk 50MHz
        reset               : IN    STD_LOGIC;  -- active low
        inputdatasingle     : in    integer range 0 to 9;
        inputdataten        : in    integer range 0 to 9;
        inputdatahundred    : in    integer range 0 to 9;
        com                 : OUT   std_logic_vector(7 downto 0);
        number              : out   integer range 0 to 9
    );
END ;

ARCHITECTURE a OF mux31 IS
    signal countbuffer : integer range 0 to 2 := 0;
    signal prescaler   : integer range 0 to 49999 := 0;
BEGIN
    PROCESS (inclk, reset)
    BEGIN
        IF reset = '0' THEN
            prescaler   <= 0;
            countbuffer <= 0;
        ELSIF (inclk'EVENT AND inclk = '1') THEN
            IF prescaler < 49999 THEN
                prescaler <= prescaler + 1;
            ELSE
                prescaler <= 0;
                IF countbuffer < 2 THEN
                    countbuffer <= countbuffer + 1;
                ELSE
                    countbuffer <= 0;
                END IF;
            END IF;
        END IF;
    END PROCESS;

    PROCESS (countbuffer, inputdatasingle, inputdataten, inputdatahundred)
    BEGIN
        case countbuffer is
            when 0 => com <= "01111111"; number <= inputdatahundred;
            when 1 => com <= "10111111"; number <= inputdataten;
            when 2 => com <= "11011111"; number <= inputdatasingle;
            when others => com <= "11111111"; number <= 0;
        end case;
    END PROCESS;
END a;
