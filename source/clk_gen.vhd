--------------------------------------------------------------------------------
-- Module   : clk_gen
-- Mo ta    : Tao clock CPU tu GCLK 100 MHz bang MMCME2_BASE (Xilinx 7-series).
--            VCO = 100 MHz x 10 = 1000 MHz ; clk_out = 1000 / 40 = 25 MHz.
--            Doi CLKOUT0_DIVIDE_F de doi tan so (vd 20.0 -> 50 MHz).
--------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
library UNISIM;
use UNISIM.VComponents.all;

entity clk_gen is
    Port (
        clk_in  : in  STD_LOGIC;     -- 100 MHz
        clk_out : out STD_LOGIC;     -- 25 MHz
        locked  : out STD_LOGIC
    );
end clk_gen;

architecture Structural of clk_gen is
    signal clkfb, clkfb_buf, clk0 : STD_LOGIC;
begin
    U_MMCM: MMCME2_BASE
        generic map (
            BANDWIDTH        => "OPTIMIZED",
            CLKIN1_PERIOD    => 10.0,      -- 100 MHz
            DIVCLK_DIVIDE    => 1,
            CLKFBOUT_MULT_F  => 10.0,      -- VCO 1000 MHz
            CLKFBOUT_PHASE   => 0.0,
            CLKOUT0_DIVIDE_F => 40.0,      -- 25 MHz
            CLKOUT0_PHASE    => 0.0,
            CLKOUT0_DUTY_CYCLE => 0.5,
            STARTUP_WAIT     => FALSE
        )
        port map (
            CLKIN1   => clk_in,
            CLKFBIN  => clkfb_buf,
            CLKFBOUT => clkfb,
            CLKOUT0  => clk0,
            LOCKED   => locked,
            PWRDWN   => '0',
            RST      => '0'
        );

    U_BUFG_FB:  BUFG port map (I => clkfb, O => clkfb_buf);
    U_BUFG_OUT: BUFG port map (I => clk0,  O => clk_out);
end Structural;