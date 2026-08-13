library verilog;
use verilog.vl_types.all;
entity mcu is
    generic(
        CLOCK_FREQUENCY : integer := 50000000;
        UART_BAUD_RATE  : integer := 9600;
        MEMORY_SIZE     : integer := 8192;
        MEMORY_INIT_FILE: string  := "ascon_debug.hex";
        BOOT_ADDRESS    : integer := 0;
        GPIO_WIDTH      : integer := 32;
        SPI_NUM_CHIP_SELECT: integer := 1
    );
    port(
        clk_i           : in     vl_logic;
        rst_i           : in     vl_logic;
        halt            : in     vl_logic;
        uart_rx         : in     vl_logic;
        uart_tx         : out    vl_logic;
        sclk            : out    vl_logic;
        pico            : out    vl_logic;
        poci            : in     vl_logic;
        cs              : out    vl_logic_vector;
        gpio_input      : in     vl_logic_vector;
        gpio_oe         : out    vl_logic_vector;
        gpio_output     : out    vl_logic_vector
    );
    attribute mti_svvh_generic_type : integer;
    attribute mti_svvh_generic_type of CLOCK_FREQUENCY : constant is 1;
    attribute mti_svvh_generic_type of UART_BAUD_RATE : constant is 1;
    attribute mti_svvh_generic_type of MEMORY_SIZE : constant is 1;
    attribute mti_svvh_generic_type of MEMORY_INIT_FILE : constant is 1;
    attribute mti_svvh_generic_type of BOOT_ADDRESS : constant is 1;
    attribute mti_svvh_generic_type of GPIO_WIDTH : constant is 1;
    attribute mti_svvh_generic_type of SPI_NUM_CHIP_SELECT : constant is 1;
end mcu;
