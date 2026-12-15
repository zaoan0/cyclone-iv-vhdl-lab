library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;

-- 四分之一波实现正弦全波：只存16点，利用对称性生成完整64点
-- 对称性: table[i]+table[31-i]=255 (左右对称)
--         上半周期+下半周期=255 (上下对称)
entity sin_quarter is
    port (
        clk, clr : in  std_logic;
        d        : out integer range 0 to 255
    );
end sin_quarter;

architecture a of sin_quarter is
    signal addr : integer range 0 to 63;
begin
    process(clk, clr)
    begin
        if clr = '0' then
            addr <= 0;
        elsif rising_edge(clk) then
            if addr = 63 then addr <= 0;
            else addr <= addr + 1; end if;
        end if;
    end process;

    process(addr)
        variable idx : integer range 0 to 15;
        variable raw : integer range 0 to 255;
        variable flip_lr : boolean;  -- 左右翻转(255-raw)
        variable flip_ud : boolean;  -- 上下翻转(255-raw)
    begin
        -- 第1象限(0~15): 直接查表
        -- 第2象限(16~31): 左右镜像, 值=255-table[31-addr]
        -- 第3象限(32~47): 上下镜像, 值=255-table[addr-32]
        -- 第4象限(48~63): 左右+上下, 值=table[63-addr]

        if addr < 16 then
            idx := addr; flip_lr := false; flip_ud := false;
        elsif addr < 32 then
            idx := 31 - addr; flip_lr := true; flip_ud := false;
        elsif addr < 48 then
            idx := addr - 32; flip_lr := false; flip_ud := true;
        else
            idx := 63 - addr; flip_lr := true; flip_ud := true;
        end if;

        case idx is
            when 0  => raw := 255; when 1  => raw := 254; when 2  => raw := 253;
            when 3  => raw := 250; when 4  => raw := 245; when 5  => raw := 240;
            when 6  => raw := 234; when 7  => raw := 226; when 8  => raw := 218;
            when 9  => raw := 208; when 10 => raw := 198; when 11 => raw := 188;
            when 12 => raw := 176; when 13 => raw := 165; when 14 => raw := 152;
            when 15 => raw := 140;
            when others => raw := 128;
        end case;

        if flip_lr xor flip_ud then
            d <= 255 - raw;
        else
            d <= raw;
        end if;
    end process;
end a;
