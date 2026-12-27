--------------------------------------------------------------------------------
-- Module   : imem
-- Mo ta    : Bo nho lenh 64 x 32-bit (ROM, doc to hop). Dia chi theo word:
--            Addr(7:2). Noi dung = memfile.dat (chuong trinh test o Muc 5).
--------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity imem is
    Port (
        Addr  : in  STD_LOGIC_VECTOR(31 downto 0);
        Instr : out STD_LOGIC_VECTOR(31 downto 0)
    );
end imem;

architecture Behavioral of imem is
    type rom_array is array (0 to 63) of STD_LOGIC_VECTOR(31 downto 0);
    constant ROM : rom_array := (
        0  => x"E04F000F", -- 0x00        SUB    R0, R15, R15   ; R0 = 0 (doc R15 = PC+8)
        1  => x"E2801000", -- 0x04        ADD    R1, R0, #0     ; R1 = con tro mang A = 0x00
        2  => x"E2802008", -- 0x08        ADD    R2, R0, #8     ; R2 = n = 8 phan tu
        3  => x"E2803005", -- 0x0C        ADD    R3, R0, #5     ; R3 = gia tri dau = 5
        4  => x"E5813000", -- 0x10 INIT:  STR    R3, [R1, #0]   ; A[i] = R3
        5  => x"E2833003", -- 0x14        ADD    R3, R3, #3     ; R3 = R3 + 3
        6  => x"E2811004", -- 0x18        ADD    R1, R1, #4     ; con tro += 4
        7  => x"E2522001", -- 0x1C        SUBS   R2, R2, #1     ; n = n - 1, cap nhat co
        8  => x"1AFFFFFA", -- 0x20        BNE    INIT           ; lap khi n != 0
        9  => x"E2801000", -- 0x24        ADD    R1, R0, #0     ; con tro = 0
        10 => x"E2802008", -- 0x28        ADD    R2, R0, #8     ; n = 8
        11 => x"E2804000", -- 0x2C        ADD    R4, R0, #0     ; sum = 0
        12 => x"E2805000", -- 0x30        ADD    R5, R0, #0     ; odd = 0
        13 => x"E5916000", -- 0x34 LOOP:  LDR    R6, [R1, #0]   ; R6 = A[i]
        14 => x"E0844006", -- 0x38        ADD    R4, R4, R6     ; sum = sum + A[i]
        15 => x"E2167001", -- 0x3C        ANDS   R7, R6, #1     ; R7 = A[i] & 1, cap nhat Z
        16 => x"12855001", -- 0x40        ADDNE  R5, R5, #1     ; neu A[i] le: odd++
        17 => x"E2811004", -- 0x44        ADD    R1, R1, #4     ; con tro += 4
        18 => x"E2522001", -- 0x48        SUBS   R2, R2, #1     ; n = n - 1
        19 => x"1AFFFFF8", -- 0x4C        BNE    LOOP           ; lap khi n != 0
        20 => x"E5804020", -- 0x50        STR    R4, [R0, #32]  ; mem[0x20] = sum
        21 => x"E5805024", -- 0x54        STR    R5, [R0, #36]  ; mem[0x24] = odd
        22 => x"E204800F", -- 0x58        AND    R8, R4, #15    ; R8 = sum & 0x0F
        23 => x"E3889030", -- 0x5C        ORR    R9, R8, #48    ; R9 = R8 | 0x30
        24 => x"E044A008", -- 0x60        SUB    R10, R4, R8    ; R10 = sum - R8
        25 => x"E009B004", -- 0x64        AND    R11, R9, R4    ; R11 = R9 & sum
        26 => x"E18AC005", -- 0x68        ORR    R12, R10, R5   ; R12 = R10 | odd
        27 => x"EA000000", -- 0x6C        B      SKIP           ; nhay qua lenh bay
        28 => x"E280C0FF", -- 0x70        ADD    R12, R0, #255  ; TRAP: khong duoc thuc thi
        29 => x"E580C028", -- 0x74 SKIP:  STR    R12, [R0, #40] ; mem[0x28] = R12
        30 => x"E590D020", -- 0x78        LDR    R13, [R0, #32] ; R13 = mem[0x20] (doc lai sum)
        31 => x"E08DE00C", -- 0x7C        ADD    R14, R13, R12  ; R14 = R13 + R12
        32 => x"E580E02C", -- 0x80        STR    R14, [R0, #44] ; mem[0x2C] = R14 (chu ky ket thuc)
        33 => x"EAFFFFFE", -- 0x84 HALT:  B      HALT           ; lap tai cho: ket thuc
        others => x"00000000"
    );
begin
    Instr <= ROM(to_integer(unsigned(Addr(7 downto 2))));
end Behavioral;