library verilog;
use verilog.vl_types.all;
entity ascon_all is
    port(
        clk             : in     vl_logic;
        rst_n           : in     vl_logic;
        start           : in     vl_logic;
        mode_sel        : in     vl_logic_vector(1 downto 0);
        key             : in     vl_logic_vector(127 downto 0);
        nonce           : in     vl_logic_vector(127 downto 0);
        t_length        : in     vl_logic_vector(31 downto 0);
        data_in_0       : in     vl_logic_vector(63 downto 0);
        data_in_1       : in     vl_logic_vector(63 downto 0);
        data_in_2       : in     vl_logic_vector(63 downto 0);
        data_in_3       : in     vl_logic_vector(63 downto 0);
        data_valid      : in     vl_logic;
        last_block      : in     vl_logic;
        decrypt_mode    : in     vl_logic;
        is_ad_phase     : in     vl_logic;
        ad_empty        : in     vl_logic;
        data_out_0      : out    vl_logic_vector(63 downto 0);
        data_out_1      : out    vl_logic_vector(63 downto 0);
        tag             : out    vl_logic_vector(127 downto 0);
        valid_out       : out    vl_logic;
        ready           : out    vl_logic
    );
end ascon_all;
