library verilog;
use verilog.vl_types.all;
entity wb_uart_bau is
    generic(
        CLOCK_FREQUENCY : integer := 50000000;
        UART_BAUD_RATE  : integer := 9600
    );
    port(
        uart_rx         : in     vl_logic;
        uart_tx         : out    vl_logic;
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
        uart_irq        : out    vl_logic;
        uart_irq_response: in     vl_logic
    );
    attribute mti_svvh_generic_type : integer;
    attribute mti_svvh_generic_type of CLOCK_FREQUENCY : constant is 1;
    attribute mti_svvh_generic_type of UART_BAUD_RATE : constant is 1;
end wb_uart_bau;
