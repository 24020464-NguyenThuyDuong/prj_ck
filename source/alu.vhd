--------------------------------------------------------------------------------
-- Module   : alu
-- Mo ta    : ALU 32-bit. ALUControl: 00 ADD, 01 SUB, 10 AND, 11 ORR.
--            ALUFlags = N Z C V (bit 3..0).
--------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity alu is
    Port (
        SrcA       : in  STD_LOGIC_VECTOR(31 downto 0);
        SrcB       : in  STD_LOGIC_VECTOR(31 downto 0);
        ALUControl : in  STD_LOGIC_VECTOR(1 downto 0);
        ALUResult  : out STD_LOGIC_VECTOR(31 downto 0);
        ALUFlags   : out STD_LOGIC_VECTOR(3 downto 0)
    );
end alu;

architecture Behavioral of alu is
begin
    process(SrcA, SrcB, ALUControl)
        variable Result_temp : STD_LOGIC_VECTOR(31 downto 0);
        variable Flags_temp  : STD_LOGIC_VECTOR(3 downto 0);
        variable Sum_temp    : UNSIGNED(32 downto 0);
    begin
        Result_temp := (others => '0');
        Flags_temp  := (others => '0');
        Sum_temp    := (others => '0');
        case ALUControl is
            when "00" =>                                  -- ADD
                Sum_temp := ('0' & unsigned(SrcA)) + ('0' & unsigned(SrcB));
                Result_temp := STD_LOGIC_VECTOR(Sum_temp(31 downto 0));
                Flags_temp(1) := Sum_temp(32);            -- C
                Flags_temp(0) := not (SrcA(31) xor SrcB(31)) and
                                 (Result_temp(31) xor SrcA(31));   -- V
            when "01" =>                                  -- SUB
                Result_temp := STD_LOGIC_VECTOR(unsigned(SrcA) - unsigned(SrcB));
                if unsigned(SrcA) >= unsigned(SrcB) then  -- C = 1 khi khong muon
                    Flags_temp(1) := '1';
                else
                    Flags_temp(1) := '0';
                end if;
                Flags_temp(0) := (SrcA(31) xor SrcB(31)) and
                                 (Result_temp(31) xor SrcA(31));   -- V
            when "10" =>                                  -- AND
                Result_temp := SrcA and SrcB;
            when others =>                                -- ORR
                Result_temp := SrcA or SrcB;
        end case;
        Flags_temp(3) := Result_temp(31);                 -- N
        if Result_temp = x"00000000" then                 -- Z
            Flags_temp(2) := '1';
        else
            Flags_temp(2) := '0';
        end if;
        ALUResult <= Result_temp;
        ALUFlags  <= Flags_temp;
    end process;
end Behavioral;