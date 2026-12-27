--------------------------------------------------------------------------------
-- Module   : regfile
-- Mo ta    : Tap thanh ghi 16 x 32-bit cua ARM.
--            R0..R14 luu trong flip-flop; doc R15 tra ve PC + 8 (PCPlus8).
--            2 cong doc to hop (RD1, RD2) + 1 cong ghi dong bo (WD3).
--            Cong doc thu 3 (DbgRA/DbgRD) chi phuc vu quan sat tren board.
--------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity regfile is
    Port (
        clk     : in  STD_LOGIC;
        RA1     : in  STD_LOGIC_VECTOR(3 downto 0);
        RA2     : in  STD_LOGIC_VECTOR(3 downto 0);
        A3      : in  STD_LOGIC_VECTOR(3 downto 0);
        WD3     : in  STD_LOGIC_VECTOR(31 downto 0);
        WE3     : in  STD_LOGIC;
        PCPlus8 : in  STD_LOGIC_VECTOR(31 downto 0);
        RD1     : out STD_LOGIC_VECTOR(31 downto 0);
        RD2     : out STD_LOGIC_VECTOR(31 downto 0);
        DbgRA   : in  STD_LOGIC_VECTOR(3 downto 0);
        DbgRD   : out STD_LOGIC_VECTOR(31 downto 0)
    );
end regfile;

architecture Behavioral of regfile is
    type reg_array is array (0 to 14) of STD_LOGIC_VECTOR(31 downto 0);
    signal registers : reg_array := (others => (others => '0'));
begin
    RD1 <= PCPlus8 when RA1 = "1111"
           else registers(to_integer(unsigned(RA1)));

    RD2 <= PCPlus8 when RA2 = "1111"
           else registers(to_integer(unsigned(RA2)));

    DbgRD <= PCPlus8 when DbgRA = "1111"
             else registers(to_integer(unsigned(DbgRA)));

    process(clk)
    begin
        if rising_edge(clk) then
            if WE3 = '1' and A3 /= "1111" then      -- ghi R15 do PC logic xu ly
                registers(to_integer(unsigned(A3))) <= WD3;
            end if;
        end if;
    end process;
end Behavioral;