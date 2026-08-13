library verilog;
use verilog.vl_types.all;
entity cpu2wb is
    generic(
        STATE_IDLE      : vl_logic_vector(0 to 1) := (Hi0, Hi0);
        STATE_REQ_SENT  : vl_logic_vector(0 to 1) := (Hi0, Hi1);
        STATE_WAIT_ACK  : vl_logic_vector(0 to 1) := (Hi1, Hi0)
    );
    port(
        clk_i           : in     vl_logic;
        rst_i           : in     vl_logic;
        rw_address      : in     vl_logic_vector(31 downto 0);
        read_request    : in     vl_logic;
        read_data       : out    vl_logic_vector(31 downto 0);
        read_response   : out    vl_logic;
        write_data      : in     vl_logic_vector(31 downto 0);
        write_strobe    : in     vl_logic_vector(3 downto 0);
        write_request   : in     vl_logic;
        write_response  : out    vl_logic;
        wb_adr_o        : out    vl_logic_vector(31 downto 0);
        wb_dat_o        : out    vl_logic_vector(31 downto 0);
        wb_dat_i        : in     vl_logic_vector(31 downto 0);
        wb_we_o         : out    vl_logic;
        wb_sel_o        : out    vl_logic_vector(3 downto 0);
        wb_stb_o        : out    vl_logic;
        wb_cyc_o        : out    vl_logic;
        wb_ack_i        : in     vl_logic
    );
    attribute mti_svvh_generic_type : integer;
    attribute mti_svvh_generic_type of STATE_IDLE : constant is 1;
    attribute mti_svvh_generic_type of STATE_REQ_SENT : constant is 1;
    attribute mti_svvh_generic_type of STATE_WAIT_ACK : constant is 1;
end cpu2wb;
