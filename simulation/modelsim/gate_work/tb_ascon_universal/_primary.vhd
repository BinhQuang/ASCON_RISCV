library verilog;
use verilog.vl_types.all;
entity tb_ascon_universal is
    generic(
        CLOCK_FREQUENCY : integer := 50000000;
        CLOCK_PERIOD    : integer := 20;
        MEMORY_FILENAME : string  := "ascon_all_hash_debug.hex"
    );
    attribute mti_svvh_generic_type : integer;
    attribute mti_svvh_generic_type of CLOCK_FREQUENCY : constant is 1;
    attribute mti_svvh_generic_type of CLOCK_PERIOD : constant is 1;
    attribute mti_svvh_generic_type of MEMORY_FILENAME : constant is 1;
end tb_ascon_universal;
