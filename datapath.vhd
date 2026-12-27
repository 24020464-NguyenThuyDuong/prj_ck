--------------------------------------------------------------------------------
-- Module   : datapath
-- Mo ta    : Duong du lieu ARM don chu ky (Hinh 7.13 / Lecture 9).
--            PC, bo cong PCPlus4/PCPlus8, Register File, Extend, ALU,
--            cac MUX 2:1 (PCSrc, RegSrc, ALUSrc, MemtoReg).
--------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity datapath is
    Port (
        clk        : in  STD_LOGIC;
        reset      : in  STD_LOGIC;
        en         : in  STD_LOGIC;
        -- tin hieu dieu khien tu Control Unit
        RegSrc     : in  STD_LOGIC_VECTOR(1 downto 0);
        RegWrite   : in  STD_LOGIC;
        ImmSrc     : in  STD_LOGIC_VECTOR(1 downto 0);
        ALUSrc     : in  STD_LOGIC;
        ALUControl : in  STD_LOGIC_VECTOR(1 downto 0);
        MemtoReg   : in  STD_LOGIC;
        PCSrc      : in  STD_LOGIC;
        ALUFlags   : out STD_LOGIC_VECTOR(3 downto 0);
        -- giao tiep bo nho
        PC         : out STD_LOGIC_VECTOR(31 downto 0);
        Instr      : in  STD_LOGIC_VECTOR(31 downto 0);
        ALUResult  : out STD_LOGIC_VECTOR(31 downto 0);
        WriteData  : out STD_LOGIC_VECTOR(31 downto 0);
        ReadData   : in  STD_LOGIC_VECTOR(31 downto 0);
        -- cong quan sat
        DbgRA      : in  STD_LOGIC_VECTOR(3 downto 0);
        DbgRD      : out STD_LOGIC_VECTOR(31 downto 0)
    );
end datapath;

architecture Structural of datapath is
    component pc_register
        Port (
            clk    : in  STD_LOGIC;
            reset  : in  STD_LOGIC;
            en     : in  STD_LOGIC;
            PCNext : in  STD_LOGIC_VECTOR(31 downto 0);
            PC     : out STD_LOGIC_VECTOR(31 downto 0)
        );
    end component;

    component regfile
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
    end component;

    component extend
        Port (
            Instr  : in  STD_LOGIC_VECTOR(23 downto 0);
            ImmSrc : in  STD_LOGIC_VECTOR(1 downto 0);
            ExtImm : out STD_LOGIC_VECTOR(31 downto 0)
        );
    end component;

    component alu
        Port (
            SrcA       : in  STD_LOGIC_VECTOR(31 downto 0);
            SrcB       : in  STD_LOGIC_VECTOR(31 downto 0);
            ALUControl : in  STD_LOGIC_VECTOR(1 downto 0);
            ALUResult  : out STD_LOGIC_VECTOR(31 downto 0);
            ALUFlags   : out STD_LOGIC_VECTOR(3 downto 0)
        );
    end component;

    signal PC_s, PCNext, PCPlus4, PCPlus8 : STD_LOGIC_VECTOR(31 downto 0);
    signal RA1, RA2                       : STD_LOGIC_VECTOR(3 downto 0);
    signal SrcA, SrcB, RD2_s, ExtImm      : STD_LOGIC_VECTOR(31 downto 0);
    signal ALUResult_s, Result            : STD_LOGIC_VECTOR(31 downto 0);
begin
    ---------------- Next-PC logic ----------------
    PCPlus4 <= std_logic_vector(unsigned(PC_s) + 4);
    PCPlus8 <= std_logic_vector(unsigned(PCPlus4) + 4);
    PCNext  <= Result when PCSrc = '1' else PCPlus4;          -- MUX PCSrc

    U_PC: pc_register
        port map (clk => clk, reset => reset, en => en,
                  PCNext => PCNext, PC => PC_s);

    ---------------- Register file ----------------
    RA1 <= "1111"              when RegSrc(0) = '1' else Instr(19 downto 16); -- Rn / R15
    RA2 <= Instr(15 downto 12) when RegSrc(1) = '1' else Instr(3 downto 0);   -- Rm / Rd

    U_RF: regfile
        port map (clk => clk, RA1 => RA1, RA2 => RA2, A3 => Instr(15 downto 12),
                  WD3 => Result, WE3 => RegWrite, PCPlus8 => PCPlus8,
                  RD1 => SrcA, RD2 => RD2_s, DbgRA => DbgRA, DbgRD => DbgRD);

    U_EXT: extend
        port map (Instr => Instr(23 downto 0), ImmSrc => ImmSrc, ExtImm => ExtImm);

    ---------------- ALU ----------------
    SrcB <= ExtImm when ALUSrc = '1' else RD2_s;               -- MUX ALUSrc

    U_ALU: alu
        port map (SrcA => SrcA, SrcB => SrcB, ALUControl => ALUControl,
                  ALUResult => ALUResult_s, ALUFlags => ALUFlags);

    ---------------- Write-back ----------------
    Result <= ReadData when MemtoReg = '1' else ALUResult_s;   -- MUX MemtoReg

    PC        <= PC_s;
    ALUResult <= ALUResult_s;
    WriteData <= RD2_s;
end Structural;