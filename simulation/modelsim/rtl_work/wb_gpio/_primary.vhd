library verilog;
use verilog.vl_types.all;
entity wb_gpio is
    generic(
        GPIO_WIDTH      : integer := 1
    );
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
        gpio_input      : in     vl_logic_vector;
        gpio_oe         : out    vl_logic_vector;
        gpio_output     : out    vl_logic_vector
    );
    attribute mti_svvh_generic_type : integer;
    attribute mti_svvh_generic_type of GPIO_WIDTH : constant is 1;
end wb_gpio;
