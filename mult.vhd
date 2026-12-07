-- FULL_ADDER COMPONENT
library ieee;
use ieee.std_logic_1164.all;

entity full_adder is
    port(
        a, b, cin : in  std_logic;
        sum, cout : out std_logic
    );
end full_adder;

architecture dataflow of full_adder is
    signal x : std_logic;
begin
    x    <= a xor b;                      -- top XOR
    sum  <= x xor cin;                    -- bottom XOR
    cout <= cin when x = '1' else b;      -- mux: select = x, 0 -> b, 1 -> cin
end dataflow;




-- CARRY_SAVE_MULT COMPONENT
library ieee;
use ieee.std_logic_1164.all;

entity carry_save_mult is
    generic ( n : integer := 8 );
    port(
        a, b : in  std_logic_vector(n-1 downto 0);
        p    : out std_logic_vector(2*n-1 downto 0)
    );
end carry_save_mult;

architecture structural of carry_save_mult is
    component full_adder is
        port(
            a, b, cin : in  std_logic;
            sum, cout : out std_logic
        );
    end component full_adder;

    -- variable array of n-bit std_logic_vector
    type arr2d is array (integer range <>) of std_logic_vector(n-1 downto 0);
    -- signal ab has dimensions (n x n)
    signal ab : arr2d(0 to n-1);

    -- full_adder signals, all have dimension ((n-1) x n)
    signal FA_a    : arr2d(0 to n-2);
    signal FA_b    : arr2d(0 to n-2);
    signal FA_cin  : arr2d(0 to n-2);
    signal FA_sum  : arr2d(0 to n-2);
    signal FA_cout : arr2d(0 to n-2);

begin
    -- ab(i)(j) = a_i AND b_j
    gen_ab_rows: for i in 0 to n-1 generate
        gen_ab_cols: for j in 0 to n-1 generate
            ab(i)(j) <= a(i) and b(j);
        end generate;
    end generate;

    -- instantiate the (n-1) x n full adders
    gen_fa_rows: for i in 0 to n-2 generate
        gen_fa_cols: for j in 0 to n-1 generate
            fa_inst: full_adder
                port map(
                    a    => FA_a(i)(j),
                    b    => FA_b(i)(j),
                    cin  => FA_cin(i)(j),
                    sum  => FA_sum(i)(j),
                    cout => FA_cout(i)(j)
                );
        end generate;
    end generate;

    -- First row:
    FA_a(0)   <= '0' & ab(0)(n-1 downto 1);
    FA_b(0)   <= ab(1)(n-1 downto 0);
    FA_cin(0) <= ab(2)(n-2 downto 0) & '0';

    -- Intermediate rows (1 to n-3):
    gen_mid_rows: for i in 1 to n-3 generate
        FA_a(i)   <= ab(i+1)(n-1) & FA_sum(i-1)(n-1 downto 1);
        FA_b(i)   <= FA_cout(i-1)(n-1 downto 0);
        FA_cin(i) <= ab(i+2)(n-2 downto 0) & '0';
    end generate;

    -- Last row (n-2):
    FA_a(n-2)   <= ab(n-1)(n-1) & FA_sum(n-3)(n-1 downto 1);
    FA_b(n-2)   <= FA_cout(n-3)(n-1 downto 0);
    FA_cin(n-2) <= FA_cout(n-2)(n-2 downto 0) & '0';

    -- Product:
    p(0) <= ab(0)(0);

    -- bits 1 to n-2: sum of the first FA in each row except the last
    gen_p_low: for i in 0 to n-3 generate
        p(i+1) <= FA_sum(i)(0);
    end generate;

    -- bits n-1 to 2n-2: sums of the last row
    gen_p_high: for j in 0 to n-1 generate
        p(n-1+j) <= FA_sum(n-2)(j);
    end generate;

    -- bit 2n-1: cout of the last FA in the last row
    p(2*n-1) <= FA_cout(n-2)(n-1);

end structural;




-- MULT WRAPPER
library ieee;
use ieee.std_logic_1164.all;

entity mult is
    -- generic n (default 8) is here only so the TA testbench's "generic map(n => 8)" compiles
    generic ( n : integer := 8 );
    port(
        clk : in  std_logic;
        a, b : in  std_logic_vector(n-1 downto 0);
        p    : out std_logic_vector(2*n-1 downto 0)
    );
end mult;

architecture structural of mult is

    component carry_save_mult is
        generic ( n : integer := 8 );
        port(
            a, b : in  std_logic_vector(n-1 downto 0);
            p    : out std_logic_vector(2*n-1 downto 0)
        );
    end component carry_save_mult;

    -- signals
    signal a_reg  : std_logic_vector(n-1 downto 0);
    signal b_reg  : std_logic_vector(n-1 downto 0);
    signal p_s    : std_logic_vector(2*n-1 downto 0);

begin

    -- instantiate carry_save_mult
    csm: carry_save_mult
        generic map(n => n)
        port map(a => a_reg, b => b_reg, p => p_s);

    reg_mult : process(clk)
    begin
        if rising_edge(clk) then
            a_reg <= a;
            b_reg <= b;
            p     <= p_s;
        end if;
    end process;

end structural;
