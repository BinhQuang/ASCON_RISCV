library verilog;
use verilog.vl_types.all;
entity wb_ram is
    generic(
        MEMORY_SIZE     : integer := 8192;
        MEMORY_INIT_FILE: string  := "ascon_debug.hex"
    );
    port(
        clk_i           : in     vl_logic;
        rst_i           : in     vl_logic;
        adr_i           : in     vl_logic_vector(31 downto 0);
        dat_i           : in     vl_logic_vector(31 downto 0);
        dat_o           : out    vl_logic_vector(31 downto 0);
        we_i            : in     vl_logic;
        sel_i           : in     vl_logic_vector(3 downto 0);
        stb_i           : in     vl_logic;
        cyc_i           : in     vl_logic;
        ack_o           : out    vl_logic
    );
    attribute mti_svvh_generic_type : integer;
    attribute mti_svvh_generic_type of MEMORY_SIZE : constant is 1;
    attribute mti_svvh_generic_type of MEMORY_INIT_FILE : constant is 1;
end wb_ram;
