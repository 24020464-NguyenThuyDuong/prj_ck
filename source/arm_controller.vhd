--------------------------------------------------------------------------------
-- Module   : arm_controller
-- Mo ta    : Control Unit = Decoder + Conditional Logic.
--            Conditional Logic = Condition Check + Flags Register.
--            Cac tin hieu thay doi trang thai (PCSrc, RegWrite, MemWrite,
--            cap nhat co) bi ep ve 0 khi CondEx = 0 hoac en = 0.
--------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity arm_controller is
    Port (
        clk         : in  STD_LOGIC;
        reset       : in  STD_LOGIC;
        en          : in  STD_LOGIC;
        Op          : in  STD_LOGIC_VECTOR(1 downto 0);
        Funct       : in  STD_LOGIC_VECTOR(5 downto 0);
        Rd          : in  STD_LOGIC_VECTOR(3 downto 0);
        Cond        : in  STD_LOGIC_VECTOR(3 downto 0);
        ALUFlags    : in  STD_LOGIC_VECTOR(3 downto 0);
        RegWrite    : out STD_LOGIC;
        MemWrite    : out STD_LOGIC;
        MemtoReg    : out STD_LOGIC;
        ALUSrc      : out STD_LOGIC;
        ImmSrc      : out STD_LOGIC_VECTOR(1 downto 0);
        RegSrc      : out STD_LOGIC_VECTOR(1 downto 0);
        ALUControl  : out STD_LOGIC_VECTOR(1 downto 0);
        PCSrc       : out STD_LOGIC;
        Flags_out   : out STD_LOGIC_VECTOR(3 downto 0)
    );
end arm_controller;

architecture Structural of arm_controller is
    component arm_decoder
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
    end component;

    component arm_condition_check
        Port (
            Cond   : in  STD_LOGIC_VECTOR(3 downto 0);
            Flags  : in  STD_LOGIC_VECTOR(3 downto 0);
            CondEx : out STD_LOGIC
        );
    end component;

    component arm_flags_register
        Port (
            clk      : in  STD_LOGIC;
            reset    : in  STD_LOGIC;
            CondEx   : in  STD_LOGIC;
            FlagW    : in  STD_LOGIC_VECTOR(1 downto 0);
            ALUFlags : in  STD_LOGIC_VECTOR(3 downto 0);
            Flags    : out STD_LOGIC_VECTOR(3 downto 0)
        );
    end component;

    signal RegW_s, MemW_s, PCS_s : STD_LOGIC;
    signal FlagW_s               : STD_LOGIC_VECTOR(1 downto 0);
    signal CondEx_s, CondEn_s    : STD_LOGIC;
    signal Flags_s               : STD_LOGIC_VECTOR(3 downto 0);
begin
    U_DEC: arm_decoder
        port map (
            Op         => Op,
            Funct      => Funct,
            Rd         => Rd,
            RegW       => RegW_s,
            MemW       => MemW_s,
            MemtoReg   => MemtoReg,
            ALUSrc     => ALUSrc,
            ImmSrc     => ImmSrc,
            RegSrc     => RegSrc,
            ALUControl => ALUControl,
            FlagW      => FlagW_s,
            PCS        => PCS_s
        );

    U_COND: arm_condition_check
        port map (
            Cond   => Cond,
            Flags  => Flags_s,
            CondEx => CondEx_s
        );

    -- chi cho phep thay doi trang thai khi lenh thoa dieu kien VA en = 1
    CondEn_s <= CondEx_s and en;

    U_FLAGS: arm_flags_register
        port map (
            clk      => clk,
            reset    => reset,
            CondEx   => CondEn_s,
            FlagW    => FlagW_s,
            ALUFlags => ALUFlags,
            Flags    => Flags_s
        );

    RegWrite  <= RegW_s and CondEn_s;
    MemWrite  <= MemW_s and CondEn_s;
    PCSrc     <= PCS_s  and CondEx_s;   -- PC chi chot khi en = 1 (trong datapath)
    Flags_out <= Flags_s;
end Structural;