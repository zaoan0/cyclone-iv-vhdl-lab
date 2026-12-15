library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;

entity amplitude_ctrl is
    port (
        clk     : in  std_logic;
        reset   : in  std_logic;
        btn_amp : in  std_logic;
        din     : in  std_logic_vector(7 downto 0);
        amp_sel : out std_logic_vector(1 downto 0);
        dout    : out std_logic_vector(7 downto 0)
    );
end amplitude_ctrl;

architecture a of amplitude_ctrl is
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
            if btn_amp = '1' then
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
    begin
        case sel is
            when "00"   => dout <= din;
            when "01"   => dout <= ("0" & din(7 downto 1)) + ("00" & din(7 downto 2));
            when "10"   => dout <= "0" & din(7 downto 1);
            when others => dout <= "00" & din(7 downto 2);
        end case;
    end process;

    amp_sel <= sel;
end a;
