library verilog;
use verilog.vl_types.all;
entity wb_interconnect is
    generic(
        NUM_DEVICES     : integer := 5
    );
    port(
        clk_i           : in     vl_logic;
        rst_i           : in     vl_logic;
        m_adr_i         : in     vl_logic_vector(31 downto 0);
        m_dat_i         : in     vl_logic_vector(31 downto 0);
        m_dat_o         : out    vl_logic_vector(31 downto 0);
        m_we_i          : in     vl_logic;
        m_sel_i         : in     vl_logic_vector(3 downto 0);
        m_stb_i         : in     vl_logic;
        m_cyc_i         : in     vl_logic;
        m_ack_o         : out    vl_logic;
        s_adr_o         : out    vl_logic_vector(31 downto 0);
        s_dat_o         : out    vl_logic_vector(31 downto 0);
        s_dat_i         : in     vl_logic_vector;
        s_we_o          : out    vl_logic;
        s_sel_o         : out    vl_logic_vector(3 downto 0);
        s_stb_o         : out    vl_logic_vector;
        s_cyc_o         : out    vl_logic_vector;
        s_ack_i         : in     vl_logic_vector;
        device_base_addr: in     vl_logic_vector;
        device_region_mask: in     vl_logic_vector
    );
    attribute mti_svvh_generic_type : integer;
    attribute mti_svvh_generic_type of NUM_DEVICES : constant is 1;
end wb_interconnect;
