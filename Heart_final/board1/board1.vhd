library ieee;
use ieee.std_logic_1164.all;
use work.pkg_locker.all;

entity board1 is
    generic (
        CLK_HZ         : integer := 50_000_000;
        LEFT_IS_DIGIT0 : boolean := true;

        NEXT_BIT       : integer := 3;
        PREV_BIT       : integer := 2;
        CONFIRM_BIT    : integer := 6;
        CANCEL_BIT     : integer := 7;

        POLL_MS        : integer := 20;
        HOLD_MS        : integer := 300;
        REJECT_MULTI   : boolean := true;

        WDT_S          : integer := 120;

        BAUD           : integer := 115_200;
        REPLY_MS       : integer := 100;
        LINK_S         : integer := 3
    );
    port (
        clk           : in    std_logic;
        pb            : in    std_logic_vector(4 downto 0);
        led           : out   std_logic_vector(7 downto 0);
        digit         : out   std_logic_vector(3 downto 0);
        Seven_Segment : out   std_logic_vector(7 downto 0);
        Buzzer        : out   std_logic;
        paj_scl       : inout std_logic;
        paj_sda       : inout std_logic;
        uart_tx       : out   std_logic;
        uart_rx       : in    std_logic
    );
end entity;

architecture rtl of board1 is
    signal rst, por    : std_logic;
    signal btn_rise    : std_logic_vector(3 downto 0);

    signal gest_valid, raw_valid, init_done, sensor_err : std_logic;
    signal gest_cmd    : std_logic_vector(2 downto 0);
    signal gest_raw    : std_logic_vector(7 downto 0);
    signal scl_o, sda_o : std_logic;

    signal sent, got_ack, got_rej, no_reply, link_ok : std_logic;
    signal sent_cmd    : std_logic_vector(2 downto 0);
begin
    u_rst : entity work.sys_reset
        generic map (CLK_HZ => CLK_HZ, WDT_S => WDT_S)
        port map (clk => clk, btn => pb(4), kick => sent, rst => rst, por => por);

    u_btn : entity work.io_buttons
        generic map (CLK_HZ => CLK_HZ)
        port map (clk => clk, rst => rst, pb => pb(3 downto 0), rise => btn_rise);

    u_paj : entity work.sensor_paj7620
        generic map (CLK_HZ => CLK_HZ, POLL_MS => POLL_MS, HOLD_MS => HOLD_MS,
                     REJECT_MULTI => REJECT_MULTI,
                     NEXT_BIT => NEXT_BIT, PREV_BIT => PREV_BIT,
                     CONFIRM_BIT => CONFIRM_BIT, CANCEL_BIT => CANCEL_BIT)
        port map (clk => clk, rst => rst,
                  gest_valid => gest_valid, gest_cmd => gest_cmd, gest_raw => gest_raw,
                  raw_valid => raw_valid, init_done => init_done, sensor_err => sensor_err,
                  scl_o => scl_o, sda_o => sda_o, sda_i => paj_sda);

    paj_scl <= 'Z' when scl_o = '1' else '0';
    paj_sda <= 'Z' when sda_o = '1' else '0';

    u_link : entity work.bus_link_b1
        generic map (CLK_HZ => CLK_HZ, BAUD => BAUD, REPLY_MS => REPLY_MS, LINK_S => LINK_S)
        port map (clk => clk, rst => rst,
                  gest_valid => gest_valid, gest_cmd => gest_cmd, btn_rise => btn_rise,
                  uart_tx => uart_tx, uart_rx => uart_rx,
                  sent => sent, sent_cmd => sent_cmd, got_ack => got_ack, got_rej => got_rej,
                  no_reply => no_reply, link_ok => link_ok);

    u_stat : entity work.io_status
        generic map (CLK_HZ => CLK_HZ, LEFT_IS_DIGIT0 => LEFT_IS_DIGIT0)
        port map (clk => clk, rst => rst,
                  sent => sent, sent_cmd => sent_cmd, got_ack => got_ack, got_rej => got_rej,
                  no_reply => no_reply, link_ok => link_ok,
                  init_done => init_done, sensor_err => sensor_err,
                  led => led, digit => digit, Seven_Segment => Seven_Segment, Buzzer => Buzzer);
end architecture;
