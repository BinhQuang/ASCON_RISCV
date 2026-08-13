library verilog;
use verilog.vl_types.all;
entity wb_timer is
    port(
        clk_i           : in     vl_logic;
        rst_i           : in     vl_logic;
        adr_i           : in     vl_logic_vector(4 downto 0);
        dat_i           : in     vl_logic_vector(31 downto 0);
        dat_o           : out    vl_logic_vector(31 downto 0);
        we_i            : in     vl_logic;
        sel_i           : in     vl_logic_vector(3 downto 0);
        stb_i           : in     vl_logic;
        cyc_i           : in     vl_logic;
        ack_o           : out    vl_logic;
        irq             : out    vl_logic
    );
end wb_timer;
