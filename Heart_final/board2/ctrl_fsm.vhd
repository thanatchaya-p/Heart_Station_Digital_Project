library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_locker.all;

entity ctrl_fsm is
    generic (
        CLK_HZ  : integer := 50_000_000;
        IDLE_S  : integer := 30;
        DONE_MS : integer := 3_000
    );
    port (
        clk       : in  std_logic;
        rst       : in  std_logic;
        c_next    : in  std_logic;
        c_prev    : in  std_logic;
        c_confirm : in  std_logic;
        c_cancel  : in  std_logic;

        state     : out unsigned(2 downto 0);
        role      : out std_logic;
        slot      : out unsigned(1 downto 0);
        unlock    : out std_logic_vector(2 downto 0);
        occ       : out std_logic_vector(2 downto 0);
        done_ok   : out std_logic
    );
end entity;

architecture rtl of ctrl_fsm is

    constant T_IDLE : integer := IDLE_S * CLK_HZ;
    constant T_DONE : integer := DONE_MS * (CLK_HZ / 1000);

    function max(a, b : integer) return integer is
    begin
        if a > b then return a; else return b; end if;
    end function;

    signal st       : unsigned(2 downto 0) := ST_IDLE;
    signal role_r   : std_logic := ROLE_GIVER;
    signal slot_r   : unsigned(1 downto 0) := "00";
    signal unlock_r : std_logic_vector(2 downto 0) := "000";
    signal occ_r    : std_logic_vector(2 downto 0) := "000";
    signal ok_r     : std_logic := '0';
    signal tmr      : integer range 0 to max(T_IDLE, T_DONE) := 0;

    signal any_cmd  : std_logic;
    signal usable   : std_logic_vector(2 downto 0);
    signal any_use  : std_logic;

    function onehot(s : unsigned(1 downto 0)) return std_logic_vector is
    begin
        case s is
            when "00"   => return "001";
            when "01"   => return "010";
            when others => return "100";
        end case;
    end function;

    function first_slot(u : std_logic_vector(2 downto 0)) return unsigned is
    begin
        if    u(0) = '1' then return "00";
        elsif u(1) = '1' then return "01";
        elsif u(2) = '1' then return "10";
        else                  return "00";
        end if;
    end function;

    function step_slot(s : unsigned(1 downto 0); u : std_logic_vector(2 downto 0);
                       up : boolean) return unsigned is
        variable c : integer;
    begin
        for k in 1 to 3 loop
            if up then c := (to_integer(s) + k) mod 3;
            else       c := (to_integer(s) + 3 - k) mod 3;
            end if;
            if u(c) = '1' then
                return to_unsigned(c, 2);
            end if;
        end loop;
        return s;
    end function;

begin
    state   <= st;
    role    <= role_r;
    slot    <= slot_r;
    unlock  <= unlock_r;
    occ     <= occ_r;
    done_ok <= ok_r;

    any_cmd <= c_next or c_prev or c_confirm or c_cancel;

    usable  <= not occ_r when role_r = ROLE_GIVER else occ_r;
    any_use <= usable(0) or usable(1) or usable(2);

    process (clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                st       <= ST_IDLE;
                role_r   <= ROLE_GIVER;
                slot_r   <= "00";
                unlock_r <= "000";
                occ_r    <= "000";
                ok_r     <= '0';
                tmr      <= 0;
            else
                case st is

                when ST_IDLE =>
                    unlock_r <= "000";
                    tmr      <= 0;
                    if (c_next or c_prev or c_confirm) = '1' then
                        role_r <= ROLE_GIVER;
                        slot_r <= "00";
                        st     <= ST_ROLE;
                    end if;

                when ST_ROLE =>
                    unlock_r <= "000";
                    if any_cmd = '1' then tmr <= 0;
                    elsif tmr < T_IDLE then tmr <= tmr + 1; end if;

                    if (c_next or c_prev) = '1' then
                        role_r <= not role_r;
                    elsif c_confirm = '1' then
                        if any_use = '1' then
                            slot_r <= first_slot(usable);
                            st     <= ST_ITEM;
                        end if;
                    elsif c_cancel = '1' or tmr >= T_IDLE then
                        st <= ST_IDLE;
                    end if;

                when ST_ITEM =>
                    unlock_r <= "000";
                    if any_cmd = '1' then tmr <= 0;
                    elsif tmr < T_IDLE then tmr <= tmr + 1; end if;

                    if c_next = '1' then
                        slot_r <= step_slot(slot_r, usable, true);
                    elsif c_prev = '1' then
                        slot_r <= step_slot(slot_r, usable, false);
                    elsif c_confirm = '1' then
                        unlock_r <= onehot(slot_r);
                        st       <= ST_PROCESS;
                    elsif c_cancel = '1' then
                        st <= ST_ROLE;
                    elsif tmr >= T_IDLE then
                        st <= ST_IDLE;
                    end if;

                when ST_PROCESS =>
                    tmr <= 0;
                    if c_confirm = '1' then
                        unlock_r <= "000";
                        ok_r     <= '1';
                        if role_r = ROLE_GIVER then
                            occ_r(to_integer(slot_r)) <= '1';
                        else
                            occ_r(to_integer(slot_r)) <= '0';
                        end if;
                        st <= ST_DONE;
                    elsif c_cancel = '1' then
                        unlock_r <= "000";
                        ok_r     <= '0';
                        st       <= ST_DONE;
                    end if;

                when others =>
                    unlock_r <= "000";
                    if tmr >= T_DONE then
                        tmr <= 0;
                        st  <= ST_IDLE;
                    else
                        tmr <= tmr + 1;
                    end if;
                end case;
            end if;
        end if;
    end process;

end architecture;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_locker.all;

entity ctrl_text is
    port (
        state   : in  unsigned(2 downto 0);
        role    : in  std_logic;
        slot    : in  unsigned(1 downto 0);
        occ     : in  std_logic_vector(2 downto 0);
        done_ok : in  std_logic;
        line1   : out lcd_line_t;
        line2   : out lcd_line_t;
        sym3    : out unsigned(3 downto 0);
        sym2    : out unsigned(3 downto 0);
        sym1    : out unsigned(3 downto 0);
        sym0    : out unsigned(3 downto 0)
    );
end entity;

architecture rtl of ctrl_text is
    signal slot_num : unsigned(3 downto 0);
    signal n_full   : unsigned(3 downto 0);
    signal is_giver : boolean;
    signal any_use  : boolean;
begin
    slot_num <= resize(slot, 4) + 1;
    is_giver <= role = ROLE_GIVER;

    n_full <= ("000" & occ(0)) + ("000" & occ(1)) + ("000" & occ(2));
    any_use <= (occ /= "111") when is_giver else (occ /= "000");

    process (state, slot_num, is_giver, n_full, any_use, done_ok)
    begin
        case state is
            when ST_IDLE =>
                line1 <= str2slv(" Drop and Pick !");
                line2 <= str2slv("SWIPE  ITEMS:") & asc(n_full) & str2slv("/3");
            when ST_ROLE =>
                if is_giver then line1 <= str2slv("ROLE: GIVER     ");
                else             line1 <= str2slv("ROLE: RECEIVER  "); end if;
                if any_use then
                    line2 <= str2slv("<SWIPE> CW=OK   ");
                elsif is_giver then
                    line2 <= str2slv("ALL SLOTS FULL  ");
                else
                    line2 <= str2slv("NO ITEMS YET    ");
                end if;
            when ST_ITEM =>
                line1 <= str2slv("SELECT SLOT: ") & asc(slot_num) & str2slv("  ");
                line2 <= str2slv("<SWIPE> CW=OPEN ");
            when ST_PROCESS =>
                line1 <= str2slv("SLOT ") & asc(slot_num) & str2slv(" UNLOCKED ");
                if is_giver then line2 <= str2slv("PUT ITEM, CW=OK ");
                else             line2 <= str2slv("TAKE ITEM,CW=OK "); end if;
            when others =>
                line1 <= str2slv("SLOT ") & asc(slot_num) & str2slv(" LOCKED   ");
                if done_ok = '0' then line2 <= str2slv("CANCELLED       ");
                elsif is_giver   then line2 <= str2slv("THANK YOU GIVER!");
                else                  line2 <= str2slv("HAVE A NICE DAY "); end if;
        end case;
    end process;

    sym3 <= resize(state, 4);
    sym2 <= SYM_DASH when state = ST_IDLE else
            SYM_G    when is_giver        else
            SYM_R;
    sym1 <= SYM_DASH;
    sym0 <= SYM_DASH when state = ST_IDLE or state = ST_ROLE else slot_num;
end architecture;
