--------------------------------------------------------------------------------
-- Testbench : top_tb
-- Mo ta     : Kiem chung tu dong he thong top (arm + imem + dmem).
--   1. Reset, cho CPU chay (en = 1), in trace PC/Instr/ALUResult moi chu ky.
--   2. Kiem tra THU TU va GIA TRI cac lan ghi DMEM (12 lan STR ky vong).
--   3. Khi gap lenh HALT (B .): kiem tra so chu ky, gia tri R0..R14
--      (qua cong DbgRA) va 16 word dau cua DMEM (qua cong DbgMA).
--   Gia tri ky vong sinh tu mo hinh tham chieu (ISS) doc lap.
--------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity top_tb is
end top_tb;

architecture sim of top_tb is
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

    constant T_CLK      : time := 40 ns;              -- 25 MHz nhu tren board
    constant HALT_INSTR : std_logic_vector(31 downto 0) := x"EAFFFFFE";
    constant HALT_CYCLE : integer := 116;    -- chu ky gap HALT (tinh tu 0)

    type reg_arr is array (0 to 14) of std_logic_vector(31 downto 0);
    constant EXP_REG : reg_arr := (
        0  => std_logic_vector(to_unsigned(0, 32)),
        1  => std_logic_vector(to_unsigned(32, 32)),
        2  => std_logic_vector(to_unsigned(0, 32)),
        3  => std_logic_vector(to_unsigned(29, 32)),
        4  => std_logic_vector(to_unsigned(124, 32)),
        5  => std_logic_vector(to_unsigned(4, 32)),
        6  => std_logic_vector(to_unsigned(26, 32)),
        7  => std_logic_vector(to_unsigned(0, 32)),
        8  => std_logic_vector(to_unsigned(12, 32)),
        9  => std_logic_vector(to_unsigned(60, 32)),
        10 => std_logic_vector(to_unsigned(112, 32)),
        11 => std_logic_vector(to_unsigned(60, 32)),
        12 => std_logic_vector(to_unsigned(116, 32)),
        13 => std_logic_vector(to_unsigned(124, 32)),
        14 => std_logic_vector(to_unsigned(240, 32))
    );
    type int_arr is array (natural range <>) of integer;
    constant EXP_MW_ADDR : int_arr := (0, 4, 8, 12, 16, 20, 24, 28, 32, 36, 40, 44);
    constant EXP_MW_DATA : int_arr := (5, 8, 11, 14, 17, 20, 23, 26, 124, 4, 116, 240);
    constant EXP_MEM     : int_arr(0 to 15) := (5, 8, 11, 14, 17, 20, 23, 26, 124, 4, 116, 240, 0, 0, 0, 0);

    signal clk       : STD_LOGIC := '0';
    signal reset     : STD_LOGIC := '1';
    signal en        : STD_LOGIC := '1';
    signal PC, Instr, DataAdr, WriteData : STD_LOGIC_VECTOR(31 downto 0);
    signal MemWrite  : STD_LOGIC;
    signal Flags     : STD_LOGIC_VECTOR(3 downto 0);
    signal DbgRA     : STD_LOGIC_VECTOR(3 downto 0) := (others => '0');
    signal DbgRD     : STD_LOGIC_VECTOR(31 downto 0);
    signal DbgMA     : STD_LOGIC_VECTOR(5 downto 0) := (others => '0');
    signal DbgMD     : STD_LOGIC_VECTOR(31 downto 0);
    signal done      : boolean := false;
    signal cycle     : integer := 0;
    signal errors    : integer := 0;
    signal mw_idx    : integer := 0;
    signal halt_seen : boolean := false;

    function hex(v : std_logic_vector) return string is
        constant H : string(1 to 16) := "0123456789ABCDEF";
        variable s : string(1 to v'length/4);
        variable n : integer;
    begin
        for i in 0 to v'length/4 - 1 loop
            n := to_integer(unsigned(v(v'high - 4*i downto v'high - 4*i - 3)));
            s(i+1) := H(n+1);
        end loop;
        return s;
    end function;
begin
    DUT: top
        port map (clk => clk, reset => reset, en => en, PC => PC, Instr => Instr,
                  DataAdr => DataAdr, WriteData => WriteData, MemWrite => MemWrite,
                  Flags => Flags, DbgRA => DbgRA, DbgRD => DbgRD,
                  DbgMA => DbgMA, DbgMD => DbgMD);

    clk <= not clk after T_CLK/2 when not done;

    -- Theo doi tung chu ky (canh xuong: tin hieu to hop da on dinh)
    monitor: process(clk)
        variable e : integer;
    begin
        if falling_edge(clk) and reset = '0' and not halt_seen then
            e := 0;
            report "cyc " & integer'image(cycle) & "  PC=" & hex(PC) &
                   "  Instr=" & hex(Instr) & "  ALUResult=" & hex(DataAdr) &
                   "  NZCV=" & hex(Flags);
            if MemWrite = '1' then
                report "      STR mem[0x" & hex(DataAdr(7 downto 0)) & "] <= " &
                       integer'image(to_integer(unsigned(WriteData)));
                if mw_idx > EXP_MW_ADDR'high then
                    report "LOI: ghi bo nho thua" severity error; e := e + 1;
                elsif to_integer(unsigned(DataAdr)) /= EXP_MW_ADDR(mw_idx) or
                      to_integer(unsigned(WriteData)) /= EXP_MW_DATA(mw_idx) then
                    report "LOI: lan ghi thu " & integer'image(mw_idx) & " ky vong mem[" &
                           integer'image(EXP_MW_ADDR(mw_idx)) & "] <= " &
                           integer'image(EXP_MW_DATA(mw_idx)) severity error;
                    e := e + 1;
                end if;
                mw_idx <= mw_idx + 1;
            end if;
            if Instr = HALT_INSTR then
                halt_seen <= true;
                if cycle /= HALT_CYCLE then
                    report "LOI: HALT o chu ky " & integer'image(cycle) &
                           ", ky vong " & integer'image(HALT_CYCLE) severity error;
                    e := e + 1;
                end if;
            end if;
            errors <= errors + e;
            cycle  <= cycle + 1;
        end if;
    end process;

    stim: process
        variable e : integer := 0;
    begin
        reset <= '1';
        wait until rising_edge(clk);
        wait until rising_edge(clk);
        wait for 2 ns;
        reset <= '0';                      -- nha reset ngay sau canh len

        wait until halt_seen or cycle > 1000;
        assert halt_seen report "LOI: TIMEOUT, khong gap HALT" severity error;
        en <= '0';                         -- dung CPU de doc trang thai
        wait for T_CLK;

        if mw_idx /= EXP_MW_ADDR'length then
            report "LOI: so lan ghi DMEM = " & integer'image(mw_idx) severity error;
            e := e + 1;
        end if;

        for r in 0 to 14 loop
            DbgRA <= std_logic_vector(to_unsigned(r, 4));
            wait for 1 ns;
            report "R" & integer'image(r) & " = " & integer'image(to_integer(unsigned(DbgRD)));
            if DbgRD /= EXP_REG(r) then
                report "LOI: R" & integer'image(r) & " ky vong " &
                       integer'image(to_integer(unsigned(EXP_REG(r)))) severity error;
                e := e + 1;
            end if;
        end loop;

        for w in 0 to 15 loop
            DbgMA <= std_logic_vector(to_unsigned(w, 6));
            wait for 1 ns;
            report "mem[0x" & hex(std_logic_vector(to_unsigned(4*w, 8))) & "] = " &
                   integer'image(to_integer(unsigned(DbgMD)));
            if to_integer(unsigned(DbgMD)) /= EXP_MEM(w) then
                report "LOI: mem word " & integer'image(w) & " ky vong " &
                       integer'image(EXP_MEM(w)) severity error;
                e := e + 1;
            end if;
        end loop;

        if errors + e = 0 then
            report "===== TEST PASSED: " & integer'image(cycle) &
                   " chu ky, 12 lan ghi DMEM, 15 thanh ghi, 16 word deu dung =====";
        else
            report "===== TEST FAILED: " & integer'image(errors + e) & " loi =====" severity error;
        end if;
        done <= true;
        wait;
    end process;
end sim;