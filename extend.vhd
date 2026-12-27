--------------------------------------------------------------------------------
-- Module   : extend
-- Mo ta    : Mo rong hang so tuc thi.
--            ImmSrc 00: zero-extend imm8  (xu ly du lieu)
--            ImmSrc 01: zero-extend imm12 (LDR/STR)
--            ImmSrc 10: sign-extend imm24 va dich trai 2 (B)
--------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity extend is
    Port (
        Instr  : in  STD_LOGIC_VECTOR(23 downto 0);
        ImmSrc : in  STD_LOGIC_VECTOR(1 downto 0);
        ExtImm : out STD_LOGIC_VECTOR(31 downto 0)
    );
end extend;

architecture Behavioral of extend is
begin
    process(Instr, ImmSrc)
    begin
        case ImmSrc is
            when "00"   => ExtImm <= x"000000" & Instr(7 downto 0);
            when "01"   => ExtImm <= x"00000" & Instr(11 downto 0);
            when "10"   => ExtImm <= (31 downto 26 => Instr(23)) & Instr(23 downto 0) & "00";
            when others => ExtImm <= x"00" & Instr;
        end case;
    end process;
end Behavioral;