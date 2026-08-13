library verilog;
use verilog.vl_types.all;
entity mcu_top is
    port(
        clk_i           : in     vl_logic;
        rst_i           : in     vl_logic;
        halt            : in     vl_logic;
        uart_rx         : in     vl_logic;
        uart_tx         : out    vl_logic;
        sclk            : out    vl_logic;
        pico            : out    vl_logic;
        poci            : in     vl_logic;
        cs              : out    vl_logic_vector(0 downto 0);
        gpio            : inout  vl_logic_vector(31 downto 0)
    );
end mcu_top;
