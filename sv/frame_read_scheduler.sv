module frame_read_scheduler #(
  parameter int IMG_WIDTH  = img_pkg::IMG_WIDTH,
  parameter int IMG_HEIGHT = img_pkg::IMG_HEIGHT,
  parameter int PIXEL_W    = img_pkg::PIXEL_W
) (
  input  logic clk,
  input  logic rst_n,
  input  logic start,
  output logic running,
  output logic done,
  output logic rd_en,
  output logic [$clog2(IMG_WIDTH*IMG_HEIGHT)-1:0] rd_addr,
  input  logic [PIXEL_W-1:0] rd_data,
  output logic pix_valid,
  output logic [PIXEL_W-1:0] pix_data,
  output logic [$clog2(IMG_WIDTH)-1:0] pix_col,
  output logic [$clog2(IMG_HEIGHT)-1:0] pix_row
);
  localparam int FRAME_PIXELS = IMG_WIDTH * IMG_HEIGHT;
  localparam int ADDR_W = $clog2(FRAME_PIXELS);

  logic [ADDR_W-1:0] addr_ctr;
  logic              rd_en_q;
  logic [$clog2(IMG_WIDTH)-1:0] col_q;
  logic [$clog2(IMG_HEIGHT)-1:0] row_q;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      running  <= 1'b0;
      done     <= 1'b0;
      rd_en    <= 1'b0;
      rd_en_q  <= 1'b0;
      rd_addr  <= '0;
      addr_ctr <= '0;
      pix_valid <= 1'b0;
      pix_data  <= '0;
      pix_col   <= '0;
      pix_row   <= '0;
      col_q     <= '0;
      row_q     <= '0;
    end else begin
      done      <= 1'b0;
      pix_valid <= rd_en_q;
      pix_data  <= rd_data;
      pix_col   <= col_q;
      pix_row   <= row_q;
      rd_en_q   <= rd_en;

      if (start && !running) begin
        running  <= 1'b1;
        rd_en    <= 1'b1;
        rd_addr  <= '0;
        addr_ctr <= '0;
        col_q    <= '0;
        row_q    <= '0;
      end else if (running) begin
        rd_addr <= addr_ctr;

        if (addr_ctr == FRAME_PIXELS-1) begin
          running <= 1'b0;
          rd_en   <= 1'b0;
          done    <= 1'b1;
        end else begin
          addr_ctr <= addr_ctr + 1'b1;
          rd_en    <= 1'b1;

          if (col_q == IMG_WIDTH-1) begin
            col_q <= '0;
            row_q <= row_q + 1'b1;
          end else begin
            col_q <= col_q + 1'b1;
          end
        end
      end else begin
        rd_en <= 1'b0;
      end
    end
  end
endmodule
