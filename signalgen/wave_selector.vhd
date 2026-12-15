library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
use ieee.std_logic_arith.all;

entity wave_selector is
    port (
        clk      : in  std_logic;   -- 1kHz debounce clock
        reset    : in  std_logic;   -- active low
        btn_up   : in  std_logic;   -- increment waveform
        btn_down : in  std_logic;   -- decrement waveform
        sel      : out std_logic_vector(2 downto 0)  -- 0~5 waveform select
    );
end wave_selector;

architecture a of wave_selector is
    signal up_db_cnt   : integer range 0 to 255;
    signal down_db_cnt : integer range 0 to 255;
    signal up_stable   : std_logic;
    signal down_stable : std_logic;
    signal up_prev     : std_logic;
    signal down_prev   : std_logic;
    signal cnt         : integer range 0 to 7;
begin
    process (clk, reset)
    begin
        if reset = '0' then
            up_db_cnt   <= 0;
            down_db_cnt <= 0;
            up_stable   <= '0';
            down_stable <= '0';
            up_prev     <= '0';
            down_prev   <= '0';
            cnt         <= 0;
        elsif rising_edge(clk) then
            -- debounce btn_up
            if btn_up = '1' then
                if up_db_cnt < 255 then
                    up_db_cnt <= up_db_cnt + 1;
                end if;
            else
                up_db_cnt <= 0;
            end if;

            -- debounce btn_down
            if btn_down = '1' then
                if down_db_cnt < 255 then
                    down_db_cnt <= down_db_cnt + 1;
                end if;
            else
                down_db_cnt <= 0;
            end if;

            -- stable signals
            if up_db_cnt = 255 then
                up_stable <= '1';
            else
                up_stable <= '0';
            end if;

            if down_db_cnt = 255 then
                down_stable <= '1';
            else
                down_stable <= '0';
            end if;

            -- edge detection and counter update
            if up_stable = '1' and up_prev = '0' then
                if cnt = 7 then
                    cnt <= 0;
                else
                    cnt <= cnt + 1;
                end if;
            elsif down_stable = '1' and down_prev = '0' then
                if cnt = 0 then
                    cnt <= 7;
                else
                    cnt <= cnt - 1;
                end if;
            end if;

            up_prev   <= up_stable;
            down_prev <= down_stable;
        end if;
    end process;

    sel <= conv_std_logic_vector(cnt, 3);
end a;
