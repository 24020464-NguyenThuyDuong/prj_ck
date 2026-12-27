--------------------------------------------------------------------------------
-- Module   : arm_flags_register
-- Mo ta    : Thanh ghi trang thai Flags(3:0) = N Z C V.
--            Chi cap nhat khi lenh duoc thuc thi (CondEx = 1) va S = 1.
--            Flags(3:2) ghi khi FlagW(1) = 1, Flags(1:0) ghi khi FlagW(0) = 1.
--------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity arm_flags_register is
    Port (
        clk      : in  STD_LOGIC;
        reset    : in  STD_LOGIC;
        CondEx   : in  STD_LOGIC;
        FlagW    : in  STD_LOGIC_VECTOR(1 downto 0);
        ALUFlags : in  STD_LOGIC_VECTOR(3 downto 0);
        Flags    : out STD_LOGIC_VECTOR(3 downto 0)
    );
end arm_flags_register;

architecture Behavioral of arm_flags_register is
    signal flags_reg : STD_LOGIC_VECTOR(3 downto 0) := (others => '0');
begin
    process(clk, reset)
    begin
        if reset = '1' then
            flags_reg <= (others => '0');
        elsif rising_edge(clk) then
            if CondEx = '1' then
                if FlagW(1) = '1' then
                    flags_reg(3 downto 2) <= ALUFlags(3 downto 2);   -- N, Z
                end if;
                if FlagW(0) = '1' then
                    flags_reg(1 downto 0) <= ALUFlags(1 downto 0);   -- C, V
                end if;
            end if;
        end if;
    end process;
    Flags <= flags_reg;
end Behavioral;