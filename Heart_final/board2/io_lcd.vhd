library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_locker.all;

entity io_lcd is
    generic (
        CLK_HZ : integer := 50_000_000
    );
    port (
        clk      : in  std_logic;
        rst      : in  std_logic;
        line1    : in  lcd_line_t;
        line2    : in  lcd_line_t;
        lcd_data : out std_logic_vector(7 downto 0);
        lcd_rs   : out std_logic;
        lcd_e    : out std_logic
    );
end entity;

architecture rtl of io_lcd is
    constant US      : integer := CLK_HZ / 1_000_000;
    constant T_PWR   : integer := 50_000 * US;
    constant T_SU    : integer := 1 * US;
    constant T_EN    : integer := 2 * US;
    constant T_SHORT : integer := 50 * US;

    type state_t is (S_PWR, S_LOAD, S_SU, S_EN, S_WAIT);
    signal st    : state_t := S_PWR;
    signal tmr   : integer range 0 to T_PWR := 0;
    signal seq   : integer range 0 to 40 := 0;

    signal j_rs   : std_logic;
    signal j_val  : std_logic_vector(7 downto 0);
    signal j_wait : integer range 0 to T_PWR;

    signal data_r : std_logic_vector(7 downto 0) := (others => '0');
    signal rs_r   : std_logic := '0';
    signal e_r    : std_logic := '0';
    signal wait_r : integer range 0 to T_PWR := 0;
begin
    lcd_data <= data_r;
    lcd_rs   <= rs_r;
    lcd_e    <= e_r;

    process (seq, line1, line2)
        variable ci : integer range 0 to 15;
    begin
        j_rs   <= '0';
        j_val  <= x"00";
        j_wait <= T_SHORT;
        case seq is
            when 0  => j_val <= x"38"; j_wait <= 5_000 * US;
            when 1  => j_val <= x"38"; j_wait <= 1_000 * US;
            when 2  => j_val <= x"38"; j_wait <= 1_000 * US;
            when 3  => j_val <= x"38";
            when 4  => j_val <= x"0C";
            when 5  => j_val <= x"06";
            when 6  => j_val <= x"01"; j_wait <= 2_000 * US;
            when 7  => j_val <= x"80";
            when 24 => j_val <= x"C0";
            when 8 to 23 =>
                j_rs  <= '1';
                ci    := seq - 8;
                j_val <= line1(8 * (15 - ci) + 7 downto 8 * (15 - ci));
            when others =>
                j_rs  <= '1';
                ci    := seq - 25;
                j_val <= line2(8 * (15 - ci) + 7 downto 8 * (15 - ci));
        end case;
    end process;

    process (clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                st <= S_PWR; tmr <= 0; seq <= 0;
                data_r <= (others => '0'); rs_r <= '0'; e_r <= '0'; wait_r <= 0;
            else
                case st is
                    when S_PWR =>
                        if tmr >= T_PWR - 1 then tmr <= 0; st <= S_LOAD;
                        else tmr <= tmr + 1; end if;

                    when S_LOAD =>
                        rs_r   <= j_rs;
                        data_r <= j_val;
                        wait_r <= j_wait;
                        e_r    <= '0';
                        tmr    <= 0;
                        st     <= S_SU;

                    when S_SU =>
                        if tmr >= T_SU - 1 then tmr <= 0; e_r <= '1'; st <= S_EN;
                        else tmr <= tmr + 1; end if;

                    when S_EN =>
                        if tmr >= T_EN - 1 then tmr <= 0; e_r <= '0'; st <= S_WAIT;
                        else tmr <= tmr + 1; end if;

                    when S_WAIT =>
                        if tmr >= wait_r - 1 then
                            tmr <= 0;
                            if seq = 40 then seq <= 7; else seq <= seq + 1; end if;
                            st <= S_LOAD;
                        else
                            tmr <= tmr + 1;
                        end if;
                end case;
            end if;
        end if;
    end process;
end architecture;
