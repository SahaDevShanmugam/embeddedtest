module laplacian3x3_sharpen #(
  parameter int PIXEL_W = img_pkg::PIXEL_W,
  parameter int ACC_W   = img_pkg::ACC_W
) (
  input  logic clk,
  input  logic rst_n,
  input  logic in_valid,
  input  logic [PIXEL_W-1:0] w01,
  input  logic [PIXEL_W-1:0] w10,
  input  logic [PIXEL_W-1:0] w11,
  input  logic [PIXEL_W-1:0] w12,
  input  logic [PIXEL_W-1:0] w21,
  output logic out_valid,
  output logic [7:0] out_pixel
);
  logic signed [ACC_W-1:0] lap_c;
  logic signed [ACC_W-1:0] sharp_c;

  always_comb begin
    lap_c =  $signed({1'b0, w01})
           + $signed({1'b0, w10})
           + $signed({1'b0, w12})
           + $signed({1'b0, w21})
           - ($signed({1'b0, w11}) <<< 2);
    sharp_c = $signed({1'b0, w11}) - lap_c;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      out_valid <= 1'b0;
      out_pixel <= '0;
    end else begin
      out_valid <= in_valid;
      out_pixel <= img_pkg::sat_u8(sharp_c);
    end
  end
endmodule
