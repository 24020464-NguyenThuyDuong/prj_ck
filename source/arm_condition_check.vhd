--------------------------------------------------------------------------------
-- Module   : arm_condition_check
-- Mo ta    : Kiem tra dieu kien Cond(3:0) voi co Flags = N Z C V.
--            CondEx = 1 neu lenh duoc phep thuc thi.
--------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity arm_condition_check is
    Port (
        Cond   : in  STD_LOGIC_VECTOR(3 downto 0);
        Flags  : in  STD_LOGIC_VECTOR(3 downto 0);
        CondEx : out STD_LOGIC
    );
end arm_condition_check;

architecture Behavioral of arm_condition_check is
    signal N, Z, C, V : STD_LOGIC;
begin
    N <= Flags(3);
    Z <= Flags(2);
    C <= Flags(1);
    V <= Flags(0);

    process(Cond, N, Z, C, V)
    begin
        case Cond is
            when "0000" => CondEx <= Z;                             -- EQ
            when "0001" => CondEx <= not Z;                         -- NE
            when "0010" => CondEx <= C;                             -- CS/HS
            when "0011" => CondEx <= not C;                         -- CC/LO
            when "0100" => CondEx <= N;                             -- MI
            when "0101" => CondEx <= not N;                         -- PL
            when "0110" => CondEx <= V;                             -- VS
            when "0111" => CondEx <= not V;                         -- VC
            when "1000" => CondEx <= C and (not Z);                 -- HI
            when "1001" => CondEx <= (not C) or Z;                  -- LS
            when "1010" => CondEx <= not (N xor V);                 -- GE
            when "1011" => CondEx <= N xor V;                       -- LT
            when "1100" => CondEx <= (not Z) and not (N xor V);     -- GT
            when "1101" => CondEx <= Z or (N xor V);                -- LE
            when "1110" => CondEx <= '1';                           -- AL
            when others => CondEx <= '0';
        end case;
    end process;
end Behavioral;