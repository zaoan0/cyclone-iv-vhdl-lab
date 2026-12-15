library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;

entity channel_selector is
    port (
        clk       : in  std_logic;
        reset     : in  std_logic;  -- 低电平有效
        btn_next  : in  std_logic;  -- 下一个通道按键
        btn_prev  : in  std_logic;  -- 上一个通道按键
        channel   : out std_logic_vector(2 downto 0);  -- 当前通道 0-7
        led_ch    : out std_logic_vector(7 downto 0)   -- 通道指示灯
    );
end channel_selector;

architecture rtl of channel_selector is
    signal ch_reg : std_logic_vector(2 downto 0);
    signal btn_next_d, btn_prev_d : std_logic;
    signal btn_next_pulse, btn_prev_pulse : std_logic;

begin

    -- 按键边沿检测
    process(clk, reset)
    begin
        if reset = '0' then
            btn_next_d <= '0';
            btn_prev_d <= '0';
            btn_next_pulse <= '0';
            btn_prev_pulse <= '0';
        elsif rising_edge(clk) then
            btn_next_d <= btn_next;
            btn_prev_d <= btn_prev;
            btn_next_pulse <= btn_next and (not btn_next_d);
            btn_prev_pulse <= btn_prev and (not btn_prev_d);
        end if;
    end process;

    -- 通道选择逻辑
    process(clk, reset)
    begin
        if reset = '0' then
            ch_reg <= "000";
        elsif rising_edge(clk) then
            if btn_next_pulse = '1' then
                if ch_reg = "111" then
                    ch_reg <= "000";
                else
                    ch_reg <= ch_reg + 1;
                end if;
            elsif btn_prev_pulse = '1' then
                if ch_reg = "000" then
                    ch_reg <= "111";
                else
                    ch_reg <= ch_reg - 1;
                end if;
            end if;
        end if;
    end process;

    channel <= ch_reg;

    -- LED指示灯译码（独热码）
    process(ch_reg)
    begin
        case ch_reg is
            when "000" => led_ch <= "00000001";
            when "001" => led_ch <= "00000010";
            when "010" => led_ch <= "00000100";
            when "011" => led_ch <= "00001000";
            when "100" => led_ch <= "00010000";
            when "101" => led_ch <= "00100000";
            when "110" => led_ch <= "01000000";
            when others => led_ch <= "10000000";
        end case;
    end process;

end rtl;
