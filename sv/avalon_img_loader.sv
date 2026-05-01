module avalon_img_loader #(
  parameter int IMG_WIDTH  = img_pkg::IMG_WIDTH,
  parameter int IMG_HEIGHT = img_pkg::IMG_HEIGHT
) (
  input  logic         clk,
  input  logic         rst_n,
  input  logic [5:0]   avs_address,
  input  logic         avs_write,
  input  logic         avs_read,
  input  logic [31:0]  avs_writedata,
  output logic [31:0]  avs_readdata,
  output logic         avs_waitrequest,
  output logic         frame_wr_en,
  output logic [$clog2(IMG_WIDTH*IMG_HEIGHT)-1:0] frame_wr_addr,
  output logic [7:0]   frame_wr_data,
  output img_pkg::algo_sel_t algo_select,
  output logic [7:0]   threshold,
  output logic [15:0]  gamma_q8,
  output logic         load_done
);
  localparam int FRAME_PIXELS = IMG_WIDTH * IMG_HEIGHT;
  localparam int ADDR_W = $clog2(FRAME_PIXELS);

  localparam logic [5:0] REG_CTRL        = 6'h00;
  localparam logic [5:0] REG_STATUS      = 6'h01;
  localparam logic [5:0] REG_ALGO_SELECT = 6'h02;
  localparam logic [5:0] REG_THRESHOLD   = 6'h03;
  localparam logic [5:0] REG_GAMMA_Q8    = 6'h04;
  localparam logic [5:0] REG_PIXEL_DATA  = 6'h05;
  localparam logic [5:0] REG_WR_ADDR     = 6'h06;

  logic        load_enable;
  logic [ADDR_W-1:0] wr_ptr;
  logic [ADDR_W-1:0] wr_addr_reg;
  logic        busy;

  assign avs_waitrequest = 1'b0;
  assign frame_wr_addr   = wr_ptr;
  assign frame_wr_data   = avs_writedata[7:0];

  always_comb begin
    avs_readdata = 32'h0;
    unique case (avs_address)
      REG_STATUS:      avs_readdata = {30'h0, load_done, busy};
      REG_ALGO_SELECT: avs_readdata = {30'h0, algo_select};
      REG_THRESHOLD:   avs_readdata = {24'h0, threshold};
      REG_GAMMA_Q8:    avs_readdata = {16'h0, gamma_q8};
      REG_WR_ADDR:     avs_readdata = {{(32-ADDR_W){1'b0}}, wr_addr_reg};
      default:         avs_readdata = 32'h0;
    endcase
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      algo_select <= img_pkg::ALGO_SOBEL;
      threshold   <= 8'd100;
      gamma_q8    <= 16'h0080;
      load_enable <= 1'b0;
      frame_wr_en <= 1'b0;
      wr_ptr      <= '0;
      wr_addr_reg <= '0;
      load_done   <= 1'b0;
      busy        <= 1'b0;
    end else begin
      frame_wr_en <= 1'b0;

      if (avs_write) begin
        unique case (avs_address)
          REG_CTRL: begin
            // bit0=start/reset write pointer, bit1=load enable
            if (avs_writedata[0]) begin
              wr_ptr      <= '0;
              wr_addr_reg <= '0;
              load_done   <= 1'b0;
            end
            load_enable <= avs_writedata[1];
            busy        <= avs_writedata[1];
          end
          REG_ALGO_SELECT: algo_select <= img_pkg::algo_sel_t'(avs_writedata[1:0]);
          REG_THRESHOLD:   threshold   <= avs_writedata[7:0];
          REG_GAMMA_Q8:    gamma_q8    <= avs_writedata[15:0];
          REG_WR_ADDR: begin
            wr_ptr      <= avs_writedata[ADDR_W-1:0];
            wr_addr_reg <= avs_writedata[ADDR_W-1:0];
          end
          REG_PIXEL_DATA: begin
            if (load_enable && !load_done) begin
              frame_wr_en <= 1'b1;
              if (wr_ptr == FRAME_PIXELS-1) begin
                load_done <= 1'b1;
                busy      <= 1'b0;
                wr_addr_reg <= wr_ptr;
              end else begin
                wr_ptr      <= wr_ptr + 1'b1;
                wr_addr_reg <= wr_ptr + 1'b1;
              end
            end
          end
          default: begin
          end
        endcase
      end

      if (avs_read && avs_address == REG_STATUS && load_done) begin
        // sticky done flag cleared when status is read after completion
        load_done <= 1'b0;
      end
    end
  end
endmodule
