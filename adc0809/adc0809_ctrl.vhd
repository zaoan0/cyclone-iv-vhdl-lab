library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;

entity adc0809_ctrl is
    port (
        clk       : in  std_logic;  -- 系统时钟
        reset     : in  std_logic;  -- 复位信号，低电平有效
        start_req : in  std_logic;  -- 启动转换请求
        eoc       : in  std_logic;  -- ADC0809转换结束信号
        channel   : in  std_logic_vector(2 downto 0);  -- 通道选择
        data_in   : in  std_logic_vector(7 downto 0);  -- ADC数据输入
        start     : out std_logic;  -- ADC START信号
        ale       : out std_logic;  -- ADC地址锁存信号
        oe        : out std_logic;  -- ADC输出使能
        addr      : out std_logic_vector(2 downto 0);  -- ADC通道地址
        data_out  : out std_logic_vector(7 downto 0);  -- 转换结果
        data_valid: out std_logic   -- 数据有效标志
    );
end adc0809_ctrl;

architecture rtl of adc0809_ctrl is
    type state_type is (IDLE, ADDR_LATCH, START_PULSE, WAIT_EOC, READ_DATA, DONE);
    signal state : state_type;
    signal counter : integer range 0 to 15;

begin

    process(clk, reset)
    begin
        if reset = '0' then
            state <= IDLE;
            start <= '0';
            ale <= '0';
            oe <= '0';
            addr <= "000";
            data_out <= (others => '0');
            data_valid <= '0';
            counter <= 0;

        elsif rising_edge(clk) then
            case state is
                when IDLE =>
                    start <= '0';
                    ale <= '0';
                    oe <= '0';
                    data_valid <= '0';
                    counter <= 0;
                    if start_req = '1' then
                        state <= ADDR_LATCH;
                        addr <= channel;
                    end if;

                when ADDR_LATCH =>
                    -- ALE高电平，锁存地址
                    ale <= '1';
                    counter <= counter + 1;
                    if counter >= 2 then  -- ALE保持至少2个时钟周期
                        state <= START_PULSE;
                        counter <= 0;
                    end if;

                when START_PULSE =>
                    -- START脉冲，启动转换
                    ale <= '0';
                    start <= '1';
                    counter <= counter + 1;
                    if counter >= 2 then  -- START保持至少2个时钟周期
                        state <= WAIT_EOC;
                        start <= '0';
                        counter <= 0;
                    end if;

                when WAIT_EOC =>
                    -- 等待EOC变高，表示转换完成
                    start <= '0';
                    ale <= '0';
                    if eoc = '1' then
                        state <= READ_DATA;
                        oe <= '1';  -- 使能输出
                    end if;

                when READ_DATA =>
                    -- 读取数据
                    oe <= '1';
                    counter <= counter + 1;
                    if counter >= 1 then  -- 等待数据稳定
                        data_out <= data_in;
                        data_valid <= '1';
                        state <= DONE;
                        counter <= 0;
                    end if;

                when DONE =>
                    -- 完成一次转换
                    oe <= '0';
                    data_valid <= '0';
                    counter <= counter + 1;
                    if counter >= 3 then  -- 保持一段时间
                        state <= IDLE;
                        counter <= 0;
                    end if;

            end case;
        end if;
    end process;

end rtl;
