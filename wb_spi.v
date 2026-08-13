module wb_spi #(
  parameter SPI_NUM_CHIP_SELECT = 1
)(
  // Wishbone interface
  input  wire        clk_i,        // clk_i input
  input  wire        rst_i,        // Reset input
  input  wire [4:0]  adr_i,        // Address input
  input  wire [7:0]  dat_i,        // Data input
  output reg  [31:0] dat_o,        // Data output
  input  wire        we_i,         // Write enable
  input  wire [3:0]  sel_i,        // Byte select
  input  wire        stb_i,        // Strobe input
  input  wire        cyc_i,        // Cycle input
  output wire        ack_o,        // Acknowledge output

  // SPI signals
  output reg                              sclk,            // SPI clk_i
  output reg                              pico,            // MOSI (Master Out Slave In)
  input  wire                             poci,            // MISO (Master In Slave Out)
  output reg    [SPI_NUM_CHIP_SELECT-1:0] cs              // Chip select
);

  reg tx_start = 1'b0;
  reg cpol = 1'b0;
  reg cpha = 1'b0;
  reg clk_edge = 1'b0;
  reg sclk_internal = 1'b0;
  reg pico_internal = 1'b0;
  reg [SPI_NUM_CHIP_SELECT-1:0] cs_internal = {SPI_NUM_CHIP_SELECT{1'b1}};
  reg [3:0] curr_state = 4'd0;
  reg [3:0] next_state = 4'd0;
  reg [3:0] bit_count = 4'd0;
  reg [7:0] tx_reg = 8'd0;
  reg [7:0] rx_reg = 8'd0;
  reg [7:0] chip_select = 8'd0;
  reg [7:0] cycle_counter = 8'd0;
  reg [7:0] clock_div = 8'd0;

  // SPI State Machine
  localparam SPI_READY        = 4'b0001;
  localparam SPI_IDLE         = 4'b0010;
  localparam SPI_CPOL         = 4'b0100;
  localparam SPI_CPOL_N       = 4'b1000;

  // Register addresses
  localparam REG_CPOL           = 5'h00;
  localparam REG_CPHA           = 5'h04;
  localparam REG_CHIP_SELECT    = 5'h08;
  localparam REG_CLOCK_CONF     = 5'h0c;
  localparam REG_WDATA          = 5'h10;
  localparam REG_RDATA          = 5'h14;
  localparam REG_BUSY           = 5'h18;



  integer i;

  //READ WRITE control
  wire   reg_read, reg_write;
  assign reg_read  = cyc_i && stb_i && !we_i ;
  assign reg_write  = cyc_i && stb_i && we_i ;

  //Valide Write
  wire busy_bit = (curr_state == SPI_CPOL || curr_state == SPI_CPOL_N);
  wire valid_write_request = reg_write && (&sel_i);

  // Wishbone ACK
  reg stb_prev;

  always @(posedge clk_i) begin
    if (rst_i)
      stb_prev <= 1'b0;
    else
      stb_prev <= stb_i & cyc_i;
  end

  wire new_transaction = (cyc_i & stb_i) & ~stb_prev;
  assign ack_o = (!rst_i && new_transaction) ? 1'b1 : 1'b0;

  // Read data handling
  always @(posedge clk_i) begin
    if (rst_i)
      dat_o <= 32'hdeadbeef;
    else if (reg_read) begin
      case (adr_i)
        REG_CPOL:         dat_o <= {31'b0, cpol};
        REG_CPHA:         dat_o <= {31'b0, cpha};
        REG_CHIP_SELECT:  dat_o <= {24'b0, chip_select};
        REG_CLOCK_CONF:   dat_o <= {24'b0, clock_div};
        REG_RDATA:        dat_o <= {24'b0, rx_reg};
        REG_BUSY:         dat_o <= {31'b0, busy_bit};
        default:          dat_o <= 32'hdeadbeef;
      endcase
    end else
      dat_o <= 32'hdeadbeef;
  end

  // CPOL configuration
  always @(posedge clk_i) begin
    if (rst_i)
      cpol <= 1'b0;
    else if (adr_i == REG_CPOL && valid_write_request)
      cpol <= dat_i[0];
  end

  // CPHA configuration
  always @(posedge clk_i) begin
    if (rst_i)
      cpha <= 1'b0;
    else if (adr_i == REG_CPHA && valid_write_request)
      cpha <= dat_i[0];
  end

  // Chip select configuration
  always @(posedge clk_i) begin
    if (rst_i)
      chip_select <= 8'hff;
    else if (adr_i == REG_CHIP_SELECT && valid_write_request)
      chip_select <= dat_i[7:0];
  end

  // clk_i divider configuration
  always @(posedge clk_i) begin
    if (rst_i)
      clock_div <= 8'h00;
    else if (adr_i == REG_CLOCK_CONF && valid_write_request)
      clock_div <= dat_i[7:0];
  end

  // Write data and start transmission
  always @(posedge clk_i) begin
    if (rst_i) begin
      tx_reg <= 8'h00;
      tx_start <= 1'b0;
    end else if (adr_i == REG_WDATA && valid_write_request) begin
      tx_reg <= (curr_state == SPI_READY || curr_state == SPI_IDLE) ? dat_i[7:0] : tx_reg;
      tx_start <= (curr_state == SPI_READY || curr_state == SPI_IDLE) ? 1'b1 : tx_start;
    end else begin
      tx_reg <= tx_reg;
      tx_start <= (curr_state == SPI_CPOL || curr_state == SPI_CPOL_N) ? 1'b0 : tx_start;
    end
  end

  // State machine
  always @(posedge clk_i) begin
    if (rst_i || chip_select == 8'hff)
      curr_state <= SPI_READY;
    else
      curr_state <= next_state;
  end

  // Cycle counter
  always @(posedge clk_i) begin
    if (rst_i || curr_state == SPI_READY || curr_state == SPI_IDLE)
      cycle_counter <= 8'h00;
    else if (curr_state == SPI_CPOL && next_state == SPI_CPOL_N)
      cycle_counter <= 8'h00;
    else if (curr_state == SPI_CPOL_N && next_state == SPI_CPOL)
      cycle_counter <= 8'h00;
    else
      cycle_counter <= cycle_counter + 1;
  end

  // Bit counter
  always @(posedge clk_i) begin
    if (rst_i || curr_state == SPI_READY || curr_state == SPI_IDLE)
      bit_count <= 4'd7;
    else if (cpha == 1'b0 && curr_state == SPI_CPOL_N && next_state == SPI_CPOL)
      bit_count <= bit_count - 1;
    else if (cpha == 1'b1 && curr_state == SPI_CPOL && next_state == SPI_CPOL_N)
      bit_count <= bit_count - 1;
  end

  // State machine and SPI signal generation
  always @* begin
    for (i = 0; i < SPI_NUM_CHIP_SELECT; i = i + 1) begin
      cs_internal[i] = ({24'd0, chip_select} == i) ? 1'b0 : 1'b1;
    end
    case (curr_state)
      SPI_READY: begin
        sclk_internal = cpol;
        pico_internal = tx_reg[7];
        next_state = tx_start ? (cpha ? SPI_CPOL_N : SPI_CPOL) : curr_state;
      end
      SPI_CPOL: begin
        sclk_internal = cpol;
        pico_internal = tx_reg[bit_count[2:0]];
        next_state = cycle_counter < clock_div ? curr_state : (bit_count == 0 && cpha ? SPI_IDLE : SPI_CPOL_N);
      end
      SPI_CPOL_N: begin
        sclk_internal = !cpol;
        pico_internal = tx_reg[bit_count[2:0]];
        next_state = cycle_counter < clock_div ? curr_state : (bit_count == 0 && !cpha ? SPI_IDLE : SPI_CPOL);
      end
      SPI_IDLE: begin
        sclk_internal = cpol;
        pico_internal = tx_reg[0];
        next_state = chip_select == 8'hff ? SPI_READY : (tx_start ? (cpha ? SPI_CPOL_N : SPI_CPOL) : curr_state);
      end
      default: begin
        sclk_internal = cpol;
        pico_internal = tx_reg[7];
        next_state = tx_start ? SPI_CPOL : curr_state;
      end
    endcase
  end

  // Output assignments
  always @(posedge clk_i) begin
    if (rst_i) begin
      sclk <= 1'b0;
      pico <= 1'b0;
      cs <= {SPI_NUM_CHIP_SELECT{1'b1}};
    end else begin
      sclk <= sclk_internal;
      pico <= pico_internal;
      cs <= cs_internal;
    end
  end

  // clk_i edge detection
  always @(posedge clk_i) begin
    clk_edge <= cpol ^ cpha ? !sclk_internal : sclk_internal;
  end

  // Receive data
  always @(posedge clk_edge) begin
    rx_reg <= {rx_reg[6:0], poci};
  end

endmodule