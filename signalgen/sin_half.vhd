library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;

-- 半波实现正弦全波：只存前半周期32点(从255下降到0)
-- 后半周期通过 255-data 镜像翻转得到(从0上升到255)
entity sin_half is
    port (
        clk, clr : in  std_logic;
        d        : out integer range 0 to 255
    );
end sin_half;

architecture a of sin_half is
    signal addr : integer range 0 to 63;
    signal half_data : integer range 0 to 255 := 255;
begin
    -- 地址计数器
    process(clk, clr)
    begin
        if clr = '0' then
            addr <= 0;
        elsif rising_edge(clk) then
            if addr = 63 then addr <= 0;
            else addr <= addr + 1; end if;
        end if;
    end process;

    -- 半波查找表(前半周期: 255->0, 对应原sin模块addr 0~31)
    process(addr)
        variable idx : integer range 0 to 31;
        variable raw : integer range 0 to 255;
    begin
        if addr < 32 then
            idx := addr;
        else
            idx := addr - 32;
        end if;

        case idx is
            when 0  => raw := 255; when 1  => raw := 254; when 2  => raw := 252;
            when 3  => raw := 249; when 4  => raw := 245; when 5  => raw := 239;
            when 6  => raw := 233; when 7  => raw := 225; when 8  => raw := 217;
            when 9  => raw := 207; when 10 => raw := 197; when 11 => raw := 186;
            when 12 => raw := 174; when 13 => raw := 162; when 14 => raw := 150;
            when 15 => raw := 137; when 16 => raw := 124; when 17 => raw := 112;
            when 18 => raw := 99;  when 19 => raw := 87;  when 20 => raw := 75;
            when 21 => raw := 64;  when 22 => raw := 53;  when 23 => raw := 43;
            when 24 => raw := 34;  when 25 => raw := 26;  when 26 => raw := 19;
            when 27 => raw := 13;  when 28 => raw := 8;   when 29 => raw := 4;
            when 30 => raw := 1;   when 31 => raw := 0;
            when others => raw := 0;
        end case;

        -- 前半周期直接输出，后半周期镜像翻转
        if addr < 32 then
            half_data <= raw;
        else
            half_data <= 255 - raw;
        end if;
    end process;

    d <= half_data;
end a;
