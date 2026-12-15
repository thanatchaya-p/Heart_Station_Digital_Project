library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_locker.all;

entity board2 is
    generic (
        CLK_HZ          : integer := 50_000_000;
        IDLE_S          : integer := 30;
        DONE_MS         : integer := 3_000;

        SERVO_LOCK_DEG   : integer := 135;
        SERVO_UNLOCK_DEG : integer := 45;
        SERVO_SPEED_DPS  : integer := 180;

        SERVO_0DEG_US    : integer := 500;
        SERVO_180DEG_US  : integer := 2400;
        LEFT_IS_DIGIT0  : boolean := true;

        BAUD            : integer := 115_200;
        HEART_MS        : integer := 1_000
    );
    port (
        clk           : in    std_logic;
        pb            : in    std_logic_vector(4 downto 0);
        uart_rx       : in    std_logic;
        uart_tx       : out   std_logic;
        servo         : out   std_logic_vector(2 downto 0);
        slot_led      : out   std_logic_vector(2 downto 0);
        lcd_data      : out   std_logic_vector(7 downto 0);
        lcd_rs        : out   std_logic;
        lcd_e         : out   std_logic;
        digit         : out   std_logic_vector(3 downto 0);
        Seven_Segment : out   std_logic_vector(7 downto 0)
    );
end entity;

architecture rtl of board2 is
    signal rst, por : std_logic;
    signal btn_rise : std_logic_vector(3 downto 0);
    signal c_next, c_prev, c_confirm, c_cancel : std_logic;
    signal state    : unsigned(2 downto 0);
    signal role     : std_logic;
    signal slot     : unsigned(1 downto 0);
    signal unlock   : std_logic_vector(2 downto 0);
    signal occ      : std_logic_vector(2 downto 0);
    signal done_ok  : std_logic;
begin
    u_rst : entity work.sys_reset
        generic map (CLK_HZ => CLK_HZ, WDT_S => 0)
        port map (clk => clk, btn => pb(4), kick => '0', rst => rst, por => por);

    u_btn : entity work.io_buttons
        generic map (CLK_HZ => CLK_HZ)
        port map (clk => clk, rst => rst, pb => pb(3 downto 0), rise => btn_rise);

    u_link : entity work.bus_link_b2
        generic map (CLK_HZ => CLK_HZ, BAUD => BAUD, HEART_MS => HEART_MS)
        port map (clk => clk, rst => rst, uart_rx => uart_rx, uart_tx => uart_tx,
                  btn_rise => btn_rise, state => state, role => role, slot => slot,
                  c_next => c_next, c_prev => c_prev, c_confirm => c_confirm, c_cancel => c_cancel);

    u_fsm : entity work.ctrl_fsm
        generic map (CLK_HZ => CLK_HZ, IDLE_S => IDLE_S, DONE_MS => DONE_MS)
        port map (clk => clk, rst => rst,
                  c_next => c_next, c_prev => c_prev, c_confirm => c_confirm, c_cancel => c_cancel,
                  state => state, role => role, slot => slot, unlock => unlock,
                  occ => occ, done_ok => done_ok);

    u_disp : entity work.io_display
        generic map (CLK_HZ => CLK_HZ, LEFT_IS_DIGIT0 => LEFT_IS_DIGIT0)
        port map (clk => clk, rst => rst,
                  state => state, role => role, slot => slot, occ => occ, done_ok => done_ok,
                  lcd_data => lcd_data, lcd_rs => lcd_rs, lcd_e => lcd_e,
                  digit => digit, Seven_Segment => Seven_Segment);

    u_slots : entity work.io_slots
        generic map (CLK_HZ => CLK_HZ,
                     SERVO_LOCK_DEG => SERVO_LOCK_DEG, SERVO_UNLOCK_DEG => SERVO_UNLOCK_DEG,
                     SERVO_SPEED_DPS => SERVO_SPEED_DPS,
                     SERVO_0DEG_US => SERVO_0DEG_US, SERVO_180DEG_US => SERVO_180DEG_US)
        port map (clk => clk, rst => rst, unlock => unlock, occ => occ,
                  state => state, slot => slot, servo => servo, slot_led => slot_led);
end architecture;
