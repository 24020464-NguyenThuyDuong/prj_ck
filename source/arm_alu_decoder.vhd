--------------------------------------------------------------------------------
-- Module   : arm_alu_decoder
-- Mo ta    : ALU Decoder - tao ALUControl va FlagW tu Funct(4:0).
--            FlagW(1) = 1: luu N,Z ; FlagW(0) = 1: luu C,V
--------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity arm_alu_decoder is
    Port (
        ALUOp      : in  STD_LOGIC;
        Funct      : in  STD_LOGIC_VECTOR(5 downto 0);
        ALUControl : out STD_LOGIC_VECTOR(1 downto 0);
        FlagW      : out STD_LOGIC_VECTOR(1 downto 0)
    );
end arm_alu_decoder;

architecture Behavioral of arm_alu_decoder is
begin
    process(ALUOp, Funct)
    begin
        ALUControl <= "00";
        FlagW      <= "00";
        if ALUOp = '1' then
            case Funct(4 downto 1) is            -- truong cmd
                when "0100" =>                   -- ADD
                    ALUControl <= "00";
                    if Funct(0) = '1' then FlagW <= "11"; end if;
                when "0010" =>                   -- SUB
                    ALUControl <= "01";
                    if Funct(0) = '1' then FlagW <= "11"; end if;
                when "0000" =>                   -- AND
                    ALUControl <= "10";
                    if Funct(0) = '1' then FlagW <= "10"; end if;
                when "1100" =>                   -- ORR
                    ALUControl <= "11";
                    if Funct(0) = '1' then FlagW <= "10"; end if;
                when others =>
                    null;
            end case;
        end if;                                  -- ALUOp = 0: LDR/STR/B dung ADD
    end process;
end Behavioral;