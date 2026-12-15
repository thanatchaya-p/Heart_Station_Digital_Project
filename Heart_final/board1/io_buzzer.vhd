library ieee;
use ieee.std_logic_1164.all;

entity io_buzzer is
    generic (
        CLK_HZ : integer := 50_000_000
    );
    port (
        clk        : in  std_logic;
        rst        : in  std_logic;
        beep_short : in  std_logic;
        beep_long  : in  std_logic;
        beep_err   : in  std_logic;
        buzz       : out std_logic
    );
end entity;

architecture rtl of io_buzzer is
    constant SHORT : integer := CLK_HZ / 5;
    constant LONG  : integer := CLK_HZ / 2;
    constant PART  : integer := CLK_HZ / 10;
    constant ERR   : integer := 3 * PART;

    signal dur    : integer range 0 to LONG := 0;
    signal is_err : std_logic := '0';
    signal buzz_r : std_logic := '0';
begin
    buzz <= buzz_r;

    process (clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                dur <= 0; is_err <= '0'; buzz_r <= '0';
            else
                if beep_err = '1' then
                    dur <= ERR;  is_err <= '1';
                elsif beep_long = '1' then
                    dur <= LONG; is_err <= '0';
                elsif beep_short = '1' then
                    dur <= SHORT; is_err <= '0';
                elsif dur /= 0 then
                    dur <= dur - 1;
                end if;

                if dur = 0 then
                    buzz_r <= '0';
                elsif is_err = '1' and dur <= 2 * PART and dur > PART then
                    buzz_r <= '0';
                else
                    buzz_r <= '1';
                end if;
            end if;
        end if;
    end process;
end architecture;
