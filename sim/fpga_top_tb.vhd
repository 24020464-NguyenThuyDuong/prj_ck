--------------------------------------------------------------------------------
-- Testbench : fpga_top_tb
-- Mo ta     : Kiem chung muc board (fpga_top). Dung cho ca Behavioral va
--             Post-Implementation Timing Simulation.
--   1. Giu BTNC (reset) 1 us roi nha; khi chua giu BTNL CPU phai dung yen.
--   2. Giu BTNL 10 us: CPU (25 MHz) chay het chuong trinh toi HALT.
--   3. Nha BTNL, gat SW de doc PC, RF, DMEM tren LED va so voi ky vong.
--------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity fpga_top_tb is
end fpga_top_tb;

architecture sim of fpga_top_tb is
    component fpga_top
        Port (
            clk  : in  STD_LOGIC;
            btnc : in  STD_LOGIC;
            btnl : in  STD_LOGIC;
            sw   : in  STD_LOGIC_VECTOR(7 downto 0);
            led  : out STD_LOGIC_VECTOR(7 downto 0)
        );
    end component;

    signal clk    : STD_LOGIC := '0';
    signal btnc   : STD_LOGIC := '1';
    signal btnl   : STD_LOGIC := '0';
    signal sw     : STD_LOGIC_VECTOR(7 downto 0) := (others => '0');
    signal led    : STD_LOGIC_VECTOR(7 downto 0);
    signal done   : boolean := false;
    signal errors : integer := 0;
begin
    DUT: fpga_top port map (clk => clk, btnc => btnc, btnl => btnl, sw => sw, led => led);

    clk <= not clk after 5 ns when not done;     -- 100 MHz

    process
        -- sw7 = xem PC ; sw6 = 0 RF / 1 DMEM ; idx = sw5..0
        procedure check(s7, s6 : std_logic; idx : integer; exp : integer; name : string) is
        begin
            sw(7) <= s7;
            sw(6) <= s6;
            sw(5 downto 0) <= std_logic_vector(to_unsigned(idx, 6));
            wait for 1 us;                       -- qua dong bo + thanh ghi LED
            if to_integer(unsigned(led)) = exp then
                report name & " : LED = " & integer'image(to_integer(unsigned(led))) & "  OK";
            else
                report name & " : LED = " & integer'image(to_integer(unsigned(led))) &
                       ", ky vong " & integer'image(exp) severity error;
                errors <= errors + 1;
            end if;
        end procedure;
    begin
        btnc <= '1';
        wait for 1 us;
        btnc <= '0';
        wait for 30 us;                          -- cho MMCM khoa, BTNL chua nhan

        check('1', '0', 0,  0,       "PC truoc khi giu BTNL     ");
        check('0', '1', 8,  0,       "DMEM[0x20] truoc BTNL     ");

        btnl <= '1';                             -- giu BTNL: CPU chay
        wait for 10 us;                          -- 117 chu ky x 40 ns = 4,68 us
        btnl <= '0';                             -- nha BTNL: CPU dung

        check('1', '0', 0,  16#84#,  "PC (HALT)                 ");
        check('0', '1', 0,  5,       "DMEM[0x00] A[0]           ");
        check('0', '1', 7,  26,      "DMEM[0x1C] A[7]           ");
        check('0', '1', 8,  124,     "DMEM[0x20] sum            ");
        check('0', '1', 9,  4,       "DMEM[0x24] odd            ");
        check('0', '1', 10, 116,     "DMEM[0x28] R12            ");
        check('0', '1', 11, 240,     "DMEM[0x2C] R14            ");
        check('0', '0', 4,  124,     "R4                        ");
        check('0', '0', 9,  60,      "R9                        ");
        check('0', '0', 14, 240,     "R14                       ");
        check('0', '0', 15, 16#8C#,  "R15 = PC + 8              ");

        wait for 100 ns;
        if errors = 0 then
            report "===== BOARD TEST PASSED =====";
        else
            report "===== BOARD TEST FAILED: " & integer'image(errors) & " loi =====" severity error;
        end if;
        done <= true;
        wait;
    end process;
end sim;