--------------------------------------------------------------------------------
-- Module   : arm_main_decoder
-- Mo ta    : Main Decoder - giai ma Op, Funct (Bang Main Decoder, Lecture 9).
--   Op Funct5 Funct0 | Branch MemtoReg MemW ALUSrc ImmSrc RegW RegSrc ALUOp
--   00   0     x     |   0      0       0     0     xx    1     00    1  DP Reg
--   00   1     x     |   0      0       0     1     00    1     x0    1  DP Imm
--   01   x     0     |   0      x       1     1     01    0     10    0  STR
--   01   x     1     |   0      1       0     1     01    1     x0    0  LDR
--   10   x     x     |   1      0       0     1     10    0     x1    0  B
--------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity arm_main_decoder is
    Port (
        Op       : in  STD_LOGIC_VECTOR(1 downto 0);
        Funct    : in  STD_LOGIC_VECTOR(5 downto 0);
        RegW     : out STD_LOGIC;
        MemW     : out STD_LOGIC;
        MemtoReg : out STD_LOGIC;
        ALUSrc   : out STD_LOGIC;
        ImmSrc   : out STD_LOGIC_VECTOR(1 downto 0);
        RegSrc   : out STD_LOGIC_VECTOR(1 downto 0);
        ALUOp    : out STD_LOGIC;
        Branch   : out STD_LOGIC
    );
end arm_main_decoder;

architecture Behavioral of arm_main_decoder is
begin
    process(Op, Funct)
    begin
        RegW     <= '0';
        MemW     <= '0';
        MemtoReg <= '0';
        ALUSrc   <= '0';
        ImmSrc   <= "00";
        RegSrc   <= "00";
        ALUOp    <= '0';
        Branch   <= '0';
        case Op is
            when "00" =>                     -- Data-processing
                RegW   <= '1';
                ALUSrc <= Funct(5);          -- bit I: 1 = Src2 tuc thi
                ALUOp  <= '1';
            when "01" =>                     -- LDR / STR
                ALUSrc <= '1';
                ImmSrc <= "01";
                if Funct(0) = '1' then       -- LDR (L = 1)
                    RegW     <= '1';
                    MemtoReg <= '1';
                else                         -- STR
                    MemW   <= '1';
                    RegSrc <= "10";          -- RA2 = Rd (du lieu can ghi)
                end if;
            when "10" =>                     -- B
                Branch <= '1';
                ALUSrc <= '1';
                ImmSrc <= "10";
                RegSrc <= "01";              -- RA1 = R15 (PC + 8)
            when others =>
                null;
        end case;
    end process;
end Behavioral;