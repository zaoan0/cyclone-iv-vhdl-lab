library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;

entity wave_offset is
    port (
        clk        : in  std_logic;
        reset      : in  std_logic;
        btn_offset : in  std_logic;
        din        : in  std_logic_vector(7 downto 0);
        offset_sel : out std_logic_vector(1 downto 0);
        dout       : out std_logic_vector(7 downto 0)
    );
end wave_offset;

architecture a of wave_offset is
    signal sel    : std_logic_vector(1 downto 0) := "00";
    signal db_cnt : integer range 0 to 255;
    signal stable : std_logic;
    signal prev   : std_logic;
begin
    process(clk, reset)
    begin
        if reset = '0' then
            db_cnt <= 0; stable <= '0'; prev <= '0'; sel <= "00";
        elsif rising_edge(clk) then
            if btn_offset = '1' then
                if db_cnt < 255 then db_cnt <= db_cnt + 1; end if;
            else
                db_cnt <= 0;
            end if;
            if db_cnt = 255 then stable <= '1';
            else stable <= '0'; end if;
            if stable = '1' and prev = '0' then
                sel <= sel + 1;
            end if;
            prev <= stable;
        end if;
    end process;

    process(din, sel)
        variable tmp9 : std_logic_vector(8 downto 0);
    begin
        case sel is
            when "00" =>
                dout <= din;
            when "01" =>
                tmp9 := ("0" & din) + "000100000";
                if tmp9(8) = '1' then dout <= "11111111";
                else dout <= tmp9(7 downto 0); end if;
            when "10" =>
                tmp9 := ("0" & din) + "001000000";
                if tmp9(8) = '1' then dout <= "11111111";
                else dout <= tmp9(7 downto 0); end if;
            when others =>
                if din < "01000000" then dout <= "00000000";
                else dout <= din - "01000000"; end if;
        end case;
    end process;

    offset_sel <= sel;
end a;
