--------------------------------------------------------------------------------
-- Module   : pc_register
-- Mo ta    : Thanh ghi PC 32-bit. Reset bat dong bo ve 0.
--            en = 1: cap nhat PC <= PCNext tai canh len clk.
--------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity pc_register is
    Port (
        clk    : in  STD_LOGIC;
        reset  : in  STD_LOGIC;
        en     : in  STD_LOGIC;
        PCNext : in  STD_LOGIC_VECTOR(31 downto 0);
        PC     : out STD_LOGIC_VECTOR(31 downto 0)
    );
end pc_register;

architecture Behavioral of pc_register is
    signal PC_reg : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
begin
    process(clk, reset)
    begin
        if reset = '1' then
            PC_reg <= (others => '0');
        elsif rising_edge(clk) then
            if en = '1' then
                PC_reg <= PCNext;
            end if;
        end if;
    end process;
    PC <= PC_reg;
end Behavioral;