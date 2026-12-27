--------------------------------------------------------------------------------
-- Module   : fpga_top
-- Mo ta    : Top-level nap len ZedBoard (XC7Z020-CLG484-1), theo so do:
--              CPU_CLK = sys AND BTNL   (hien thuc bang clock enable)
--              LED     = MUX(SW6: 0 = RF, 1 = DMEM) tai dia chi SW5..SW0
--   clk  (Y9)   : GCLK 100 MHz -> MMCM -> clock CPU 25 MHz
--   btnc (P16)  : Reset
--   btnl (N15)  : Giu nut = CPU chay; nha nut = CPU dung, giu nguyen trang thai
--   sw(6)       : 0 = xem tap thanh ghi RF ; 1 = xem bo nho du lieu DMEM
--   sw(5:0)     : dia chi can xem. RF dung sw(3:0) = R0..R15 ;
--                 DMEM dung sw(5:0) = word 0..63 (dia chi byte = 4 x sw)
--   sw(7)       : 1 = xem PC(7:0) (bo sung, de kiem tra CPU da toi HALT)
--   led(7:0)    : 8 bit thap cua gia tri duoc chon
--------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity fpga_top is
    Port (
        clk  : in  STD_LOGIC;
        btnc : in  STD_LOGIC;
        btnl : in  STD_LOGIC;
        sw   : in  STD_LOGIC_VECTOR(7 downto 0);
        led  : out STD_LOGIC_VECTOR(7 downto 0)
    );
end fpga_top;

architecture Structural of fpga_top is
    component clk_gen
        Port (
            clk_in  : in  STD_LOGIC;
            clk_out : out STD_LOGIC;
            locked  : out STD_LOGIC
        );
    end component;

    component top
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
    end component;

    signal cpu_clk, locked     : STD_LOGIC;
    signal rst_sync            : STD_LOGIC_VECTOR(1 downto 0) := "11";
    signal reset               : STD_LOGIC;
    signal btnl_s              : STD_LOGIC_VECTOR(1 downto 0) := "00";
    signal en                  : STD_LOGIC;
    signal sw_s0, sw_s         : STD_LOGIC_VECTOR(7 downto 0) := (others => '0');
    signal PC, Instr, DataAdr  : STD_LOGIC_VECTOR(31 downto 0);
    signal WriteData           : STD_LOGIC_VECTOR(31 downto 0);
    signal DbgRD, DbgMD        : STD_LOGIC_VECTOR(31 downto 0);
    signal MemWrite            : STD_LOGIC;
    signal Flags               : STD_LOGIC_VECTOR(3 downto 0);
    signal led_r               : STD_LOGIC_VECTOR(7 downto 0) := (others => '0');
begin
    ---------------- Clock CPU 25 MHz ----------------
    U_CLK: clk_gen
        port map (clk_in => clk, clk_out => cpu_clk, locked => locked);

    ---------------- Reset: gan bat dong bo, nha dong bo ----------------
    process(cpu_clk, btnc, locked)
    begin
        if btnc = '1' or locked = '0' then
            rst_sync <= "11";
        elsif rising_edge(cpu_clk) then
            rst_sync <= rst_sync(0) & '0';
        end if;
    end process;
    reset <= rst_sync(1);

    ---------------- Dong bo nut BTNL va cong tac ----------------
    process(cpu_clk)
    begin
        if rising_edge(cpu_clk) then
            btnl_s <= btnl_s(0) & btnl;
            sw_s0  <= sw;
            sw_s   <= sw_s0;
        end if;
    end process;

    -- "CPU_CLK = sys AND BTNL": clock khong bi chan, BTNL dieu khien en.
    -- en = 1: PC, RF, Flags, DMEM cap nhat moi canh len (CPU chay)
    -- en = 0: tat ca giu nguyen (CPU dung)
    en <= btnl_s(1);

    ---------------- He thong CPU + bo nho ----------------
    U_SYS: top
        port map (clk => cpu_clk, reset => reset, en => en,
                  PC => PC, Instr => Instr, DataAdr => DataAdr,
                  WriteData => WriteData, MemWrite => MemWrite, Flags => Flags,
                  DbgRA => sw_s(3 downto 0), DbgRD => DbgRD,
                  DbgMA => sw_s(5 downto 0), DbgMD => DbgMD);

    ---------------- MUX hien thi (co thanh ghi dau ra) ----------------
    process(cpu_clk)
    begin
        if rising_edge(cpu_clk) then
            if sw_s(7) = '1' then
                led_r <= PC(7 downto 0);          -- xem PC
            elsif sw_s(6) = '0' then
                led_r <= DbgRD(7 downto 0);       -- RF[sw3..0]
            else
                led_r <= DbgMD(7 downto 0);       -- DMEM[sw5..0]
            end if;
        end if;
    end process;
    led <= led_r;
end Structural;