LIBRARY ieee;
USE ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
use ieee.std_logic_arith.all;

ENTITY mux61 IS
    generic(hour_mode : integer := 1);
    PORT
    (
        hourten, hoursingle, minuteten, minutesingle,
        secondten, secondsingle : in integer range 0 to 9;
        inclk  : IN  STD_LOGIC;
        com    : OUT std_logic_vector(7 downto 0);
        number : OUT integer range 0 to 15
    );
END;

ARCHITECTURE a OF mux61 IS
    signal cnt : integer range 0 to 7 := 0;
    signal hour24 : integer range 0 to 23;
    signal hour12 : integer range 0 to 15;
    signal ampm   : integer range 10 to 11;  -- 10=A, 11=P
BEGIN

    -- 还原24小时值
    hour24 <= hourten * 10 + hoursingle;

    -- 12小时制转换
    process(hour24)
    begin
        if hour24 = 0 then
            hour12 <= 12; ampm <= 10;      -- 0点 → 12A
        elsif hour24 < 12 then
            hour12 <= hour24; ampm <= 10;  -- 1~11 → A
        elsif hour24 = 12 then
            hour12 <= 12; ampm <= 11;      -- 12点 → 12P
        else
            hour12 <= hour24 - 12; ampm <= 11; -- 13~23 → P
        end if;
    end process;

    counter: PROCESS (inclk)
    BEGIN
        IF rising_edge(inclk) THEN
            if cnt = 7 then
                cnt <= 0;
            else
                cnt <= cnt + 1;
            end if;
        END IF;
    END PROCESS;

    mux: PROCESS (cnt, hourten, hoursingle, minuteten, minutesingle,
                  secondten, secondsingle, hour12, ampm)
    BEGIN
        com    <= "11111111";
        number <= 0;
        case cnt is
            when 0 =>
                com <= "01111111";
                if hour_mode = 0 then
                    number <= hourten;
                else
                    number <= hour12 / 10;
                end if;
            when 1 =>
                com <= "10111111";
                if hour_mode = 0 then
                    number <= hoursingle;
                else
                    number <= hour12 rem 10;
                end if;
            when 2 => com <= "11011111"; number <= minuteten;
            when 3 => com <= "11101111"; number <= minutesingle;
            when 4 => com <= "11110111"; number <= secondten;
            when 5 => com <= "11111011"; number <= secondsingle;
            when 6 =>
                -- 12制时显示 A 或 P，24制时灭
                if hour_mode = 1 then
                    com <= "11111101"; number <= ampm;
                end if;
            when 7 =>
                -- 不使用，保持灭
                null;
            when others => null;
        end case;
    END PROCESS;

END a;
