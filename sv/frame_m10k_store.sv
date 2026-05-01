module frame_m10k_store #(
  parameter int IMG_WIDTH  = img_pkg::IMG_WIDTH,
  parameter int IMG_HEIGHT = img_pkg::IMG_HEIGHT,
  parameter int PIXEL_W    = img_pkg::PIXEL_W
) (
  input  logic                           clk,
  input  logic                           rst_n,
  input  logic                           wr_en,
  input  logic [$clog2(IMG_WIDTH*IMG_HEIGHT)-1:0] wr_addr,
  input  logic [PIXEL_W-1:0]             wr_data,
  input  logic                           rd_en,
  input  logic [$clog2(IMG_WIDTH*IMG_HEIGHT)-1:0] rd_addr,
  output logic [PIXEL_W-1:0]             rd_data
);
  localparam int FRAME_PIXELS = IMG_WIDTH * IMG_HEIGHT;
  localparam int ADDR_W = $clog2(FRAME_PIXELS);

  (* ramstyle = "M10K" *) logic [PIXEL_W-1:0] frame_mem [0:FRAME_PIXELS-1];

  logic [ADDR_W-1:0] rd_addr_q;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      rd_addr_q <= '0;
      rd_data   <= '0;
    end else begin
      if (wr_en) begin
        frame_mem[wr_addr] <= wr_data;
      end

      if (rd_en) begin
        rd_addr_q <= rd_addr;
      end
      rd_data <= frame_mem[rd_addr_q];
    end
  end
endmodule
