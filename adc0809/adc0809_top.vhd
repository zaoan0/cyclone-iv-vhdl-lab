library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
use ieee.std_logic_arith.all;

entity adc0809_top is
    port (
        systemclk   : in  std_logic;                      -- 系统时钟 10MHz
        reset       : in  std_logic;                      -- 复位，低电平有效
        btn_next    : in  std_logic;                      -- 下一通道按键
        btn_prev    : in  std_logic;                      -- 上一通道按键
        btn_start   : in  std_logic;                      -- 启动转换按键
        -- ADC0809接口
        adc_data    : in  std_logic_vector(7 downto 0);   -- ADC数据输入
        adc_eoc     : in  std_logic;                      -- 转换结束信号
        adc_start   : out std_logic;                      -- 启动转换
        adc_ale     : out std_logic;                      -- 地址锁存
        adc_oe      : out std_logic;                      -- 输出使能
        adc_addr    : out std_logic_vector(2 downto 0);   -- 通道地址
        adc_clk     : out std_logic;                      -- ADC时钟
        -- 显示和指示
        led_ch      : out std_logic_vector(7 downto 0);   -- 通道指示灯
        com         : out std_logic_vector(7 downto 0);   -- 数码管位选
        abcdefg     : out std_logic_vector(6 downto 0)    -- 数码管段选
    );
end adc0809_top;

architecture rtl of adc0809_top is

    -- 分频器组件
    component freqdivis
        generic (number : integer := 50000);
        port (inclk : in std_logic; countoutput : out std_logic);
    end component;

    -- ADC控制器组件
    component adc0809_ctrl
        port (
            clk       : in  std_logic;
            reset     : in  std_logic;
            start_req : in  std_logic;
            eoc       : in  std_logic;
            channel   : in  std_logic_vector(2 downto 0);
            data_in   : in  std_logic_vector(7 downto 0);
            start     : out std_logic;
            ale       : out std_logic;
            oe        : out std_logic;
            addr      : out std_logic_vector(2 downto 0);
            data_out  : out std_logic_vector(7 downto 0);
            data_valid: out std_logic
        );
    end component;

    -- 通道选择器组件
    component channel_selector
        port (
            clk       : in  std_logic;
            reset     : in  std_logic;
            btn_next  : in  std_logic;
            btn_prev  : in  std_logic;
            channel   : out std_logic_vector(2 downto 0);
            led_ch    : out std_logic_vector(7 downto 0)
        );
    end component;

    -- BCD转换组件
    component sing_ten_hundred
        port (
            inputdata : in integer range 0 to 255;
            outputsingle, outputten, outputhundred : out integer range 0 to 9
        );
    end component;

    -- 数码管多路复用组件
    component mux31
        port (
            inclk, reset : in std_logic;
            inputdatasingle, inputdataten, inputdatahundred : in integer range 0 to 9;
            com : out std_logic_vector(7 downto 0);
            number : out integer range 0 to 9
        );
    end component;

    -- 七段译码器组件
    component sevsegment
        port (
            data : in std_logic_vector(3 downto 0);
            ABCDEFG : out std_logic_vector(6 downto 0)
        );
    end component;

    -- 内部信号
    signal clk_1khz      : std_logic;  -- 1kHz时钟，用于消抖和显示
    signal clk_500khz    : std_logic;  -- 500kHz时钟，用于ADC
    signal clk_10hz      : std_logic;  -- 10Hz时钟，用于自动采样

    signal channel_sel   : std_logic_vector(2 downto 0);
    signal adc_result    : std_logic_vector(7 downto 0);
    signal data_valid    : std_logic;
    signal adc_data_int  : integer range 0 to 255;

    signal start_pulse   : std_logic;
    signal btn_start_d   : std_logic;
    signal auto_start    : std_logic;

    signal dig_single    : integer range 0 to 9;
    signal dig_ten       : integer range 0 to 9;
    signal dig_hundred   : integer range 0 to 9;
    signal digit_int     : integer range 0 to 9;
    signal digit_slv     : std_logic_vector(3 downto 0);

begin

    -- 分频器：生成1kHz用于消抖和显示
    u_div_1khz: freqdivis
        generic map(number => 10000)  -- 10MHz / 10000 = 1kHz
        port map(inclk => systemclk, countoutput => clk_1khz);

    -- 分频器：生成500kHz用于ADC时钟
    u_div_500khz: freqdivis
        generic map(number => 20)     -- 10MHz / 20 = 500kHz
        port map(inclk => systemclk, countoutput => clk_500khz);

    -- 分频器：生成10Hz用于自动采样
    u_div_10hz: freqdivis
        generic map(number => 1000000) -- 10MHz / 1000000 = 10Hz
        port map(inclk => systemclk, countoutput => clk_10hz);

    -- ADC时钟输出
    adc_clk <= clk_500khz;

    -- 通道选择器
    u_channel_sel: channel_selector
        port map(
            clk      => clk_1khz,
            reset    => reset,
            btn_next => btn_next,
            btn_prev => btn_prev,
            channel  => channel_sel,
            led_ch   => led_ch
        );

    -- 启动信号生成：按键触发或自动触发
    process(clk_1khz, reset)
    begin
        if reset = '0' then
            btn_start_d <= '0';
            start_pulse <= '0';
            auto_start <= '0';
        elsif rising_edge(clk_1khz) then
            btn_start_d <= btn_start;
            -- 按键边沿检测
            start_pulse <= btn_start and (not btn_start_d);
            -- 自动采样信号
            auto_start <= clk_10hz;
        end if;
    end process;

    -- ADC控制器
    u_adc_ctrl: adc0809_ctrl
        port map(
            clk       => clk_500khz,
            reset     => reset,
            start_req => start_pulse or auto_start,
            eoc       => adc_eoc,
            channel   => channel_sel,
            data_in   => adc_data,
            start     => adc_start,
            ale       => adc_ale,
            oe        => adc_oe,
            addr      => adc_addr,
            data_out  => adc_result,
            data_valid=> data_valid
        );

    -- 数据转换为整数
    adc_data_int <= conv_integer(adc_result);

    -- BCD转换
    u_bcd: sing_ten_hundred
        port map(
            inputdata    => adc_data_int,
            outputsingle => dig_single,
            outputten    => dig_ten,
            outputhundred=> dig_hundred
        );

    -- 数码管多路复用
    u_mux31: mux31
        port map(
            inclk           => systemclk,
            reset           => reset,
            inputdatasingle => dig_single,
            inputdataten    => dig_ten,
            inputdatahundred=> dig_hundred,
            com             => com,
            number          => digit_int
        );

    -- 七段译码
    digit_slv <= conv_std_logic_vector(digit_int, 4);

    u_sevseg: sevsegment
        port map(
            data    => digit_slv,
            ABCDEFG => abcdefg
        );

end rtl;
