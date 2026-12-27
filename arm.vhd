--------------------------------------------------------------------------------
-- Module   : arm
-- Mo ta    : Loi CPU ARM don chu ky = Control Unit + Datapath.
--            Control nhan Cond/Op/Funct/Rd tu Instr va ALUFlags tu Datapath,
--            tra ve RegSrc, RegWrite, ImmSrc, ALUSrc, ALUControl, MemtoReg,
--            PCSrc cho Datapath va MemWrite cho bo nho du lieu.
--------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity arm is
    Port (
        clk       : in  STD_LOGIC;
        reset     : in  STD_LOGIC;
        en        : in  STD_LOGIC;
        PC        : out STD_LOGIC_VECTOR(31 downto 0);
        Instr     : in  STD_LOGIC_VECTOR(31 downto 0);
        MemWrite  : out STD_LOGIC;
        ALUResult : out STD_LOGIC_VECTOR(31 downto 0);
        WriteData : out STD_LOGIC_VECTOR(31 downto 0);
        ReadData  : in  STD_LOGIC_VECTOR(31 downto 0);
        Flags     : out STD_LOGIC_VECTOR(3 downto 0);
        DbgRA     : in  STD_LOGIC_VECTOR(3 downto 0);
        DbgRD     : out STD_LOGIC_VECTOR(31 downto 0)
    );
end arm;

architecture Structural of arm is
    component arm_controller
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
    end component;

    component datapath
        Port (
            clk        : in  STD_LOGIC;
            reset      : in  STD_LOGIC;
            en         : in  STD_LOGIC;
            RegSrc     : in  STD_LOGIC_VECTOR(1 downto 0);
            RegWrite   : in  STD_LOGIC;
            ImmSrc     : in  STD_LOGIC_VECTOR(1 downto 0);
            ALUSrc     : in  STD_LOGIC;
            ALUControl : in  STD_LOGIC_VECTOR(1 downto 0);
            MemtoReg   : in  STD_LOGIC;
            PCSrc      : in  STD_LOGIC;
            ALUFlags   : out STD_LOGIC_VECTOR(3 downto 0);
            PC         : out STD_LOGIC_VECTOR(31 downto 0);
            Instr      : in  STD_LOGIC_VECTOR(31 downto 0);
            ALUResult  : out STD_LOGIC_VECTOR(31 downto 0);
            WriteData  : out STD_LOGIC_VECTOR(31 downto 0);
            ReadData   : in  STD_LOGIC_VECTOR(31 downto 0);
            DbgRA      : in  STD_LOGIC_VECTOR(3 downto 0);
            DbgRD      : out STD_LOGIC_VECTOR(31 downto 0)
        );
    end component;

    signal RegWrite, ALUSrc, MemtoReg, PCSrc : STD_LOGIC;
    signal RegSrc, ImmSrc, ALUControl        : STD_LOGIC_VECTOR(1 downto 0);
    signal ALUFlags                          : STD_LOGIC_VECTOR(3 downto 0);
begin
    U_CTRL: arm_controller
        port map (
            clk        => clk,
            reset      => reset,
            en         => en,
            Op         => Instr(27 downto 26),
            Funct      => Instr(25 downto 20),
            Rd         => Instr(15 downto 12),
            Cond       => Instr(31 downto 28),
            ALUFlags   => ALUFlags,
            RegWrite   => RegWrite,
            MemWrite   => MemWrite,
            MemtoReg   => MemtoReg,
            ALUSrc     => ALUSrc,
            ImmSrc     => ImmSrc,
            RegSrc     => RegSrc,
            ALUControl => ALUControl,
            PCSrc      => PCSrc,
            Flags_out  => Flags
        );

    U_DP: datapath
        port map (
            clk        => clk,
            reset      => reset,
            en         => en,
            RegSrc     => RegSrc,
            RegWrite   => RegWrite,
            ImmSrc     => ImmSrc,
            ALUSrc     => ALUSrc,
            ALUControl => ALUControl,
            MemtoReg   => MemtoReg,
            PCSrc      => PCSrc,
            ALUFlags   => ALUFlags,
            PC         => PC,
            Instr      => Instr,
            ALUResult  => ALUResult,
            WriteData  => WriteData,
            ReadData   => ReadData,
            DbgRA      => DbgRA,
            DbgRD      => DbgRD
        );
end Structural;