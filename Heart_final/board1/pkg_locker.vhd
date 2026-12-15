library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

package pkg_locker is

    constant CMD_NONE    : std_logic_vector(2 downto 0) := "000";
    constant CMD_NEXT    : std_logic_vector(2 downto 0) := "001";
    constant CMD_PREV    : std_logic_vector(2 downto 0) := "010";
    constant CMD_CONFIRM : std_logic_vector(2 downto 0) := "011";
    constant CMD_CANCEL  : std_logic_vector(2 downto 0) := "100";

    constant U_NEXT    : std_logic_vector(7 downto 0) := x"4E";
    constant U_PREV    : std_logic_vector(7 downto 0) := x"50";
    constant U_CONFIRM : std_logic_vector(7 downto 0) := x"43";
    constant U_CANCEL  : std_logic_vector(7 downto 0) := x"58";

    constant U_ACK     : std_logic_vector(7 downto 0) := x"41";
    constant U_REJECT  : std_logic_vector(7 downto 0) := x"52";
    constant U_HEART   : std_logic_vector(7 downto 0) := x"48";

    constant ST_IDLE    : unsigned(2 downto 0) := "000";
    constant ST_ROLE    : unsigned(2 downto 0) := "001";
    constant ST_ITEM    : unsigned(2 downto 0) := "010";
    constant ST_PROCESS : unsigned(2 downto 0) := "011";
    constant ST_DONE    : unsigned(2 downto 0) := "100";

    constant ROLE_GIVER    : std_logic := '0';
    constant ROLE_RECEIVER : std_logic := '1';

    constant SYM_DASH  : unsigned(3 downto 0) := x"A";
    constant SYM_G     : unsigned(3 downto 0) := x"B";
    constant SYM_R     : unsigned(3 downto 0) := x"C";
    constant SYM_E     : unsigned(3 downto 0) := x"D";
    constant SYM_BLANK : unsigned(3 downto 0) := x"F";

    subtype lcd_line_t is std_logic_vector(127 downto 0);

    function str2slv(s : string) return std_logic_vector;

    function asc(d : unsigned(3 downto 0)) return std_logic_vector;

    function cmd2byte(c : std_logic_vector(2 downto 0)) return std_logic_vector;
    function byte2cmd(b : std_logic_vector(7 downto 0)) return std_logic_vector;

end package pkg_locker;

package body pkg_locker is

    function str2slv(s : string) return std_logic_vector is
        variable r : std_logic_vector(8 * s'length - 1 downto 0);
        variable k : integer := s'length - 1;
    begin
        for i in s'range loop
            r(8 * k + 7 downto 8 * k) :=
                std_logic_vector(to_unsigned(character'pos(s(i)), 8));
            k := k - 1;
        end loop;
        return r;
    end function;

    function asc(d : unsigned(3 downto 0)) return std_logic_vector is
    begin
        return std_logic_vector(to_unsigned(16#30#, 8) + resize(d, 8));
    end function;

    function cmd2byte(c : std_logic_vector(2 downto 0)) return std_logic_vector is
    begin
        case c is
            when CMD_NEXT    => return U_NEXT;
            when CMD_PREV    => return U_PREV;
            when CMD_CONFIRM => return U_CONFIRM;
            when CMD_CANCEL  => return U_CANCEL;
            when others      => return x"00";
        end case;
    end function;

    function byte2cmd(b : std_logic_vector(7 downto 0)) return std_logic_vector is
    begin
        case b is
            when U_NEXT    => return CMD_NEXT;
            when U_PREV    => return CMD_PREV;
            when U_CONFIRM => return CMD_CONFIRM;
            when U_CANCEL  => return CMD_CANCEL;
            when others    => return CMD_NONE;
        end case;
    end function;

end package body pkg_locker;
