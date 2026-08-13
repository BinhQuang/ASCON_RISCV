library verilog;
use verilog.vl_types.all;
entity ascon_permutation is
    port(
        x0_in           : in     vl_logic_vector(63 downto 0);
        x1_in           : in     vl_logic_vector(63 downto 0);
        x2_in           : in     vl_logic_vector(63 downto 0);
        x3_in           : in     vl_logic_vector(63 downto 0);
        x4_in           : in     vl_logic_vector(63 downto 0);
        round_idx       : in     vl_logic_vector(3 downto 0);
        x0_out          : out    vl_logic_vector(63 downto 0);
        x1_out          : out    vl_logic_vector(63 downto 0);
        x2_out          : out    vl_logic_vector(63 downto 0);
        x3_out          : out    vl_logic_vector(63 downto 0);
        x4_out          : out    vl_logic_vector(63 downto 0)
    );
end ascon_permutation;
