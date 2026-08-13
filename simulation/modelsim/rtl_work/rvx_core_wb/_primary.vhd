library verilog;
use verilog.vl_types.all;
entity rvx_core_wb is
    generic(
        BOOT_ADDRESS    : vl_logic_vector(31 downto 0) := (Hi0, Hi0, Hi0, Hi0, Hi0, Hi0, Hi0, Hi0, Hi0, Hi0, Hi0, Hi0, Hi0, Hi0, Hi0, Hi0, Hi0, Hi0, Hi0, Hi0, Hi0, Hi0, Hi0, Hi0, Hi0, Hi0, Hi0, Hi0, Hi0, Hi0, Hi0, Hi0)
    );
    port(
        clk_i           : in     vl_logic;
        rst_i           : in     vl_logic;
        halt            : in     vl_logic;
        rw_address      : out    vl_logic_vector(31 downto 0);
        read_data       : in     vl_logic_vector(31 downto 0);
        read_request    : out    vl_logic;
        read_response   : in     vl_logic;
        write_data      : out    vl_logic_vector(31 downto 0);
        write_strobe    : out    vl_logic_vector(3 downto 0);
        write_request   : out    vl_logic;
        write_response  : in     vl_logic;
        irq_external    : in     vl_logic;
        irq_external_response: out    vl_logic;
        irq_timer       : in     vl_logic;
        irq_timer_response: out    vl_logic;
        irq_software    : in     vl_logic;
        irq_software_response: out    vl_logic;
        irq_fast        : in     vl_logic_vector(15 downto 0);
        irq_fast_response: out    vl_logic_vector(15 downto 0);
        real_time_clock : in     vl_logic_vector(63 downto 0)
    );
    attribute mti_svvh_generic_type : integer;
    attribute mti_svvh_generic_type of BOOT_ADDRESS : constant is 2;
end rvx_core_wb;
