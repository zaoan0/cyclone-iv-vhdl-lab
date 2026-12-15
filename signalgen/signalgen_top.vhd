library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
use ieee.std_logic_arith.all;

entity signalgen_top is
    port (
        systemclk  : in  std_logic;
        reset      : in  std_logic;       -- 低电平有效
        btn_up     : in  std_logic;       -- 按下为高
        btn_down   : in  std_logic;       -- 按下为高
        btn_amp    : in  std_logic;       -- 按下为高
        btn_offset : in  std_logic;       -- 按下为高
        led_amp    : out std_logic_vector(1 downto 0);  -- 低电平亮
        led_offset : out std_logic_vector(1 downto 0);  -- 低电平亮
        led_wave   : out std_logic_vector(2 downto 0);  -- 高电平亮
        com        : out std_logic_vector(7 downto 0);
        abcdefg    : out std_logic_vector(6 downto 0)
    );
end signalgen_top;

architecture a of signalgen_top is

    component freqdivis
        generic (number : integer := 50000);
        port (inclk : in std_logic; countoutput : out std_logic);
    end component;

    component delta
        port (clk, reset : in std_logic; q : out std_logic_vector(7 downto 0));
    end component;

    component Decrease
        port (clk, reset : in std_logic; q : out std_logic_vector(7 downto 0));
    end component;

    component Increase
        port (clk, reset : in std_logic; q : out std_logic_vector(7 downto 0));
    end component;

    component ladder
        port (clk, reset : in std_logic; q : out std_logic_vector(7 downto 0));
    end component;

    component square
        port (clk, reset : in std_logic; q : out integer range 0 to 255);
    end component;

    component sin
        port (clk, clr : in std_logic; d : out integer range 0 to 255);
    end component;

    component sin_half
        port (clk, clr : in std_logic; d : out integer range 0 to 255);
    end component;

    component sin_quarter
        port (clk, clr : in std_logic; d : out integer range 0 to 255);
    end component;

    component wave_selector
        port (clk, reset, btn_up, btn_down : in std_logic;
              sel : out std_logic_vector(2 downto 0));
    end component;

    component amplitude_ctrl
        port (clk, reset : in std_logic; btn_amp : in std_logic;
              din : in std_logic_vector(7 downto 0);
              amp_sel : out std_logic_vector(1 downto 0);
              dout : out std_logic_vector(7 downto 0));
    end component;

    component wave_offset
        port (clk, reset : in std_logic; btn_offset : in std_logic;
              din : in std_logic_vector(7 downto 0);
              offset_sel : out std_logic_vector(1 downto 0);
              dout : out std_logic_vector(7 downto 0));
    end component;

    component sing_ten_hundred
        port (inputdata : in integer range 0 to 255;
              outputsingle, outputten, outputhundred : out integer range 0 to 9);
    end component;

    component mux31
        port (inclk, reset : in std_logic;
              inputdatasingle, inputdataten, inputdatahundred : in integer range 0 to 9;
              com : out std_logic_vector(7 downto 0);
              number : out integer range 0 to 9);
    end component;

    component sevsegment
        port (data : in std_logic_vector(3 downto 0);
              ABCDEFG : out std_logic_vector(6 downto 0));
    end component;

    signal clk_1khz    : std_logic;
    signal clk_2hz     : std_logic;
    signal delta_q, dec_q, inc_q, ladder_q : std_logic_vector(7 downto 0);
    signal square_q, sin_d, sinh_d, sinq_d : integer range 0 to 255;
    signal wave_sel    : std_logic_vector(2 downto 0);
    signal mux_out     : std_logic_vector(7 downto 0);
    signal amp_out     : std_logic_vector(7 downto 0);
    signal amp_sel_s   : std_logic_vector(1 downto 0);
    signal off_sel_s   : std_logic_vector(1 downto 0);
    signal final_out   : std_logic_vector(7 downto 0);
    signal final_int   : integer range 0 to 255;
    signal dig_single, dig_ten, dig_hundred : integer range 0 to 9;
    signal digit_int   : integer range 0 to 9;
    signal digit_slv   : std_logic_vector(3 downto 0);

begin

    -- 分频: 1kHz用于消抖, 2Hz用于波形步进
    u_div_1khz: freqdivis generic map(number => 50000)
        port map(inclk => systemclk, countoutput => clk_1khz);

    u_div_2hz: freqdivis generic map(number => 5000000)
        port map(inclk => systemclk, countoutput => clk_2hz);

    -- 8种波形发生器
    u_delta: delta port map(clk => clk_2hz, reset => reset, q => delta_q);
    u_decrease: Decrease port map(clk => clk_2hz, reset => reset, q => dec_q);
    u_increase: Increase port map(clk => clk_2hz, reset => reset, q => inc_q);
    u_ladder: ladder port map(clk => clk_2hz, reset => reset, q => ladder_q);
    u_square: square port map(clk => clk_2hz, reset => reset, q => square_q);
    u_sin: sin port map(clk => clk_2hz, clr => reset, d => sin_d);
    u_sin_half: sin_half port map(clk => clk_2hz, clr => reset, d => sinh_d);
    u_sin_quarter: sin_quarter port map(clk => clk_2hz, clr => reset, d => sinq_d);

    -- 波形选择
    u_wave_sel: wave_selector
        port map(clk => clk_1khz, reset => reset,
                 btn_up => btn_up, btn_down => btn_down, sel => wave_sel);

    -- 8选1 MUX
    process(wave_sel, delta_q, dec_q, inc_q, ladder_q, square_q, sin_d, sinh_d, sinq_d)
    begin
        case wave_sel is
            when "000" => mux_out <= delta_q;
            when "001" => mux_out <= dec_q;
            when "010" => mux_out <= inc_q;
            when "011" => mux_out <= ladder_q;
            when "100" => mux_out <= conv_std_logic_vector(square_q, 8);
            when "101" => mux_out <= conv_std_logic_vector(sin_d, 8);
            when "110" => mux_out <= conv_std_logic_vector(sinh_d, 8);
            when others => mux_out <= conv_std_logic_vector(sinq_d, 8);
        end case;
    end process;

    -- 幅度控制
    u_amp: amplitude_ctrl
        port map(clk => clk_1khz, reset => reset, btn_amp => btn_amp,
                 din => mux_out, amp_sel => amp_sel_s, dout => amp_out);

    -- 偏移控制
    u_offset: wave_offset
        port map(clk => clk_1khz, reset => reset, btn_offset => btn_offset,
                 din => amp_out, offset_sel => off_sel_s, dout => final_out);

    -- LED指示
    led_amp    <= not amp_sel_s;
    led_offset <= not off_sel_s;
    led_wave   <= wave_sel;

    -- 数码管显示
    final_int <= conv_integer(final_out);

    u_bcd: sing_ten_hundred
        port map(inputdata => final_int, outputsingle => dig_single,
                 outputten => dig_ten, outputhundred => dig_hundred);

    u_mux31: mux31
        port map(inclk => systemclk, reset => reset,
                 inputdatasingle => dig_single, inputdataten => dig_ten,
                 inputdatahundred => dig_hundred, com => com, number => digit_int);

    digit_slv <= conv_std_logic_vector(digit_int, 4);

    u_sevseg: sevsegment port map(data => digit_slv, ABCDEFG => abcdefg);

end a;
