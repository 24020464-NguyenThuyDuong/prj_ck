--------------------------------------------------------------------------------
-- Module   : top
-- Mo ta    : He thong vi xu ly = arm + imem + dmem (kien truc Harvard).
--            imem doc tai dia chi PC; dmem doc/ghi tai dia chi ALUResult.
--------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity top is
    Port (
        clk       : in  STD_LOGIC;
        reset     : in  STD_LOGIC;
        en        : in  STD_LOGIC;
        PC        : out STD_LOGIC_VECTOR(31 downto 0);
        Instr     : out STD_LOGIC_VECTOR(31 downto 0);
        DataAdr   : out STD_LOGIC_VECTOR(31 downto 0);
        WriteData : out STD_LOGIC_VECTOR(31 downto 0);
        MemWrite  : out STD_LOGIC;
        Flags     : out STD_LOGIC_VECTOR(3 downto 0);
        DbgRA     : in  STD_LOGIC_VECTOR(3 downto 0);
        DbgRD     : out STD_LOGIC_VECTOR(31 downto 0);
        DbgMA     : in  STD_LOGIC_VECTOR(5 downto 0);
        DbgMD     : out STD_LOGIC_VECTOR(31 downto 0)
    );
end top;

architecture Structural of top is
    component arm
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
    end component;

    component imem
        Port (
            Addr  : in  STD_LOGIC_VECTOR(31 downto 0);
            Instr : out STD_LOGIC_VECTOR(31 downto 0)
        );
    end component;

    component dmem
        Port (
            clk       : in  STD_LOGIC;
            Addr      : in  STD_LOGIC_VECTOR(31 downto 0);
            WriteData : in  STD_LOGIC_VECTOR(31 downto 0);
            MemWrite  : in  STD_LOGIC;
            ReadData  : out STD_LOGIC_VECTOR(31 downto 0);
            DbgAddr   : in  STD_LOGIC_VECTOR(5 downto 0);
            DbgData   : out STD_LOGIC_VECTOR(31 downto 0)
        );
    end component;

    signal PC_s, Instr_s, ReadData, ALUResult, WD : STD_LOGIC_VECTOR(31 downto 0);
    signal MemWrite_s : STD_LOGIC;
begin
    U_ARM: arm
        port map (clk => clk, reset => reset, en => en,
                  PC => PC_s, Instr => Instr_s,
                  MemWrite => MemWrite_s, ALUResult => ALUResult,
                  WriteData => WD, ReadData => ReadData, Flags => Flags,
                  DbgRA => DbgRA, DbgRD => DbgRD);

    U_IMEM: imem
        port map (Addr => PC_s, Instr => Instr_s);

    U_DMEM: dmem
        port map (clk => clk, Addr => ALUResult, WriteData => WD,
                  MemWrite => MemWrite_s, ReadData => ReadData,
                  DbgAddr => DbgMA, DbgData => DbgMD);

    PC        <= PC_s;
    Instr     <= Instr_s;
    DataAdr   <= ALUResult;
    WriteData <= WD;
    MemWrite  <= MemWrite_s;
end Structural;