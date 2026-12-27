--------------------------------------------------------------------------------
-- Module   : arm_decoder
-- Mo ta    : Decoder = Main Decoder + ALU Decoder + PC Logic.
--            PC Logic: PCS = ((Rd = 15) and RegW) or Branch
--------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity arm_decoder is
    Port (
        Op          : in  STD_LOGIC_VECTOR(1 downto 0);
        Funct       : in  STD_LOGIC_VECTOR(5 downto 0);
        Rd          : in  STD_LOGIC_VECTOR(3 downto 0);
        RegW        : out STD_LOGIC;
        MemW        : out STD_LOGIC;
        MemtoReg    : out STD_LOGIC;
        ALUSrc      : out STD_LOGIC;
        ImmSrc      : out STD_LOGIC_VECTOR(1 downto 0);
        RegSrc      : out STD_LOGIC_VECTOR(1 downto 0);
        ALUControl  : out STD_LOGIC_VECTOR(1 downto 0);
        FlagW       : out STD_LOGIC_VECTOR(1 downto 0);
        PCS         : out STD_LOGIC
    );
end arm_decoder;

architecture Structural of arm_decoder is
    component arm_main_decoder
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
    end component;

    component arm_alu_decoder
        Port (
            ALUOp      : in  STD_LOGIC;
            Funct      : in  STD_LOGIC_VECTOR(5 downto 0);
            ALUControl : out STD_LOGIC_VECTOR(1 downto 0);
            FlagW      : out STD_LOGIC_VECTOR(1 downto 0)
        );
    end component;

    signal ALUOp_s  : STD_LOGIC;
    signal Branch_s : STD_LOGIC;
    signal RegW_s   : STD_LOGIC;
begin
    U_MAIN: arm_main_decoder
        port map (
            Op       => Op,
            Funct    => Funct,
            RegW     => RegW_s,
            MemW     => MemW,
            MemtoReg => MemtoReg,
            ALUSrc   => ALUSrc,
            ImmSrc   => ImmSrc,
            RegSrc   => RegSrc,
            ALUOp    => ALUOp_s,
            Branch   => Branch_s
        );

    U_ALUDEC: arm_alu_decoder
        port map (
            ALUOp      => ALUOp_s,
            Funct      => Funct,
            ALUControl => ALUControl,
            FlagW      => FlagW
        );

    RegW <= RegW_s;

    -- PC Logic
    PCS <= '1' when (Branch_s = '1') or (Rd = "1111" and RegW_s = '1') else '0';
end Structural;