library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
use ieee.std_logic_arith.all;

entity adc0809_tb is
end adc0809_tb;

architecture sim of adc0809_tb is

    component adc0809_top
        port (
            systemclk   : in  std_logic;
            reset       : in  std_logic;
            btn_next    : in  std_logic;
            btn_prev    : in  std_logic;
            btn_start   : in  std_logic;
            adc_data    : in  std_logic_vector(7 downto 0);
            adc_eoc     : in  std_logic;
            adc_start   : out std_logic;
            adc_ale     : out std_logic;
            adc_oe      : out std_logic;
            adc_addr    : out std_logic_vector(2 downto 0);
            adc_clk     : out std_logic;
            led_ch      : out std_logic_vector(7 downto 0);
            com         : out std_logic_vector(7 downto 0);
            abcdefg     : out std_logic_vector(6 downto 0)
        );
    end component;

    signal systemclk   : std_logic := '0';
    signal reset       : std_logic := '0';
    signal btn_next    : std_logic := '0';
    signal btn_prev    : std_logic := '0';
    signal btn_start   : std_logic := '0';
    signal adc_data    : std_logic_vector(7 downto 0) := (others => '0');
    signal adc_eoc     : std_logic := '0';
    signal adc_start   : std_logic;
    signal adc_ale     : std_logic;
    signal adc_oe      : std_logic;
    signal adc_addr    : std_logic_vector(2 downto 0);
    signal adc_clk     : std_logic;
    signal led_ch      : std_logic_vector(7 downto 0);
    signal com         : std_logic_vector(7 downto 0);
    signal abcdefg     : std_logic_vector(6 downto 0);

    type channel_data_type is array (0 to 7) of std_logic_vector(7 downto 0);
    signal channel_data : channel_data_type := (
        "00000000",  -- CH0: 0
        "00110010",  -- CH1: 50
        "01100100",  -- CH2: 100
        "10010110",  -- CH3: 150
        "11001000",  -- CH4: 200
        "11111111",  -- CH5: 255
        "10000000",  -- CH6: 128
        "01010101"   -- CH7: 85
    );

    signal adc_converting : std_logic := '0';
    signal conversion_delay : integer := 0;
    constant CLK_PERIOD : time := 100 ns;

begin

    uut: adc0809_top
        port map (
            systemclk   => systemclk,
            reset       => reset,
            btn_next    => btn_next,
            btn_prev    => btn_prev,
            btn_start   => btn_start,
            adc_data    => adc_data,
            adc_eoc     => adc_eoc,
            adc_start   => adc_start,
            adc_ale     => adc_ale,
            adc_oe      => adc_oe,
            adc_addr    => adc_addr,
            adc_clk     => adc_clk,
            led_ch      => led_ch,
            com         => com,
            abcdefg     => abcdefg
        );

    clk_process: process
    begin
        systemclk <= '0';
        wait for CLK_PERIOD/2;
        systemclk <= '1';
        wait for CLK_PERIOD/2;
    end process;

    adc_model: process(adc_start, adc_ale, adc_oe, adc_clk)
        variable current_channel : integer range 0 to 7 := 0;
    begin
        if rising_edge(adc_ale) then
            current_channel := conv_integer(adc_addr);
        end if;

        if rising_edge(adc_start) then
            adc_converting <= '1';
            adc_eoc <= '0';
            conversion_delay <= 0;
        end if;

        if adc_converting = '1' then
            if rising_edge(adc_clk) then
                conversion_delay <= conversion_delay + 1;
                if conversion_delay >= 100 then
                    adc_eoc <= '1';
                    adc_converting <= '0';
                end if;
            end if;
        end if;

        if adc_oe = '1' and adc_eoc = '1' then
            adc_data <= channel_data(current_channel);
        else
            adc_data <= (others => 'Z');
        end if;
    end process;

    stimulus: process
    begin
        reset <= '0';
        wait for 200 ns;
        reset <= '1';
        wait for 500 ns;

        report "=== Test Start ===";

        report "Test 1: Channel 0 sampling";
        btn_start <= '1';
        wait for 1 us;
        btn_start <= '0';
        wait for 50 us;

        report "Test 2: Switch to channel 1";
        btn_next <= '1';
        wait for 1 us;
        btn_next <= '0';
        wait for 10 us;
        btn_start <= '1';
        wait for 1 us;
        btn_start <= '0';
        wait for 50 us;

        report "Test 3: Switch to channel 2";
        btn_next <= '1';
        wait for 1 us;
        btn_next <= '0';
        wait for 10 us;
        btn_start <= '1';
        wait for 1 us;
        btn_start <= '0';
        wait for 50 us;

        report "Test 4: Switch to channel 5";
        for i in 1 to 3 loop
            btn_next <= '1';
            wait for 1 us;
            btn_next <= '0';
            wait for 10 us;
        end loop;
        btn_start <= '1';
        wait for 1 us;
        btn_start <= '0';
        wait for 50 us;

        report "Test 5: Switch to channel 4";
        btn_prev <= '1';
        wait for 1 us;
        btn_prev <= '0';
        wait for 10 us;
        btn_start <= '1';
        wait for 1 us;
        btn_start <= '0';
        wait for 50 us;

        report "Test 6: Wait for auto sampling";
        wait for 200 us;

        report "=== Test Complete ===";
        wait;
    end process;

end sim;
