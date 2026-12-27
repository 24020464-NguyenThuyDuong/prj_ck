--------------------------------------------------------------------------------
-- Module   : dmem
-- Mo ta    : Bo nho du lieu 64 x 32-bit. Doc to hop, ghi dong bo.
--            Dia chi theo word: Addr(7:2). Cong DbgAddr/DbgData de quan sat.
--------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity dmem is
    Port (
        clk       : in  STD_LOGIC;
        Addr      : in  STD_LOGIC_VECTOR(31 downto 0);
        WriteData : in  STD_LOGIC_VECTOR(31 downto 0);
        MemWrite  : in  STD_LOGIC;
        ReadData  : out STD_LOGIC_VECTOR(31 downto 0);
        DbgAddr   : in  STD_LOGIC_VECTOR(5 downto 0);
        DbgData   : out STD_LOGIC_VECTOR(31 downto 0)
    );
end dmem;

architecture Behavioral of dmem is
    type ram_array is array (0 to 63) of STD_LOGIC_VECTOR(31 downto 0);
    signal RAM : ram_array := (others => (others => '0'));
begin
    ReadData <= RAM(to_integer(unsigned(Addr(7 downto 2))));
    DbgData  <= RAM(to_integer(unsigned(DbgAddr)));

    process(clk)
    begin
        if rising_edge(clk) then
            if MemWrite = '1' then
                RAM(to_integer(unsigned(Addr(7 downto 2)))) <= WriteData;
            end if;
        end if;
    end process;
end Behavioral;