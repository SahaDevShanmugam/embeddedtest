module sobel3x3_threshold #(
  parameter int PIXEL_W = img_pkg::PIXEL_W,
  parameter int ACC_W   = img_pkg::ACC_W
) (
  input  logic clk,
  input  logic rst_n,
  input  logic in_valid,
  input  logic [PIXEL_W-1:0] w00,
  input  logic [PIXEL_W-1:0] w01,
  input  logic [PIXEL_W-1:0] w02,
  input  logic [PIXEL_W-1:0] w10,
  input  logic [PIXEL_W-1:0] w11,
  input  logic [PIXEL_W-1:0] w12,
  input  logic [PIXEL_W-1:0] w20,
  input  logic [PIXEL_W-1:0] w21,
  input  logic [PIXEL_W-1:0] w22,
  input  logic [7:0] threshold,
  output logic out_valid,
  output logic [7:0] out_pixel
);
  logic signed [ACC_W-1:0] gx_c;
  logic signed [ACC_W-1:0] gy_c;
  logic [ACC_W-1:0] mag_c;

  always_comb begin
    gx_c = '0;
    gy_c = '0;

    gx_c += -$signed({1'b0, w00});
    gx_c +=  $signed({1'b0, w02});
    gx_c += -($signed({1'b0, w10}) <<< 1);
    gx_c +=  ($signed({1'b0, w12}) <<< 1);
    gx_c += -$signed({1'b0, w20});
    gx_c +=  $signed({1'b0, w22});

    gy_c += -$signed({1'b0, w00});
    gy_c += -($signed({1'b0, w01}) <<< 1);
    gy_c += -$signed({1'b0, w02});
    gy_c +=  $signed({1'b0, w20});
    gy_c +=  ($signed({1'b0, w21}) <<< 1);
    gy_c +=  $signed({1'b0, w22});

    mag_c = img_pkg::abs_s(gx_c) + img_pkg::abs_s(gy_c);
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      out_valid <= 1'b0;
      out_pixel <= '0;
    end else begin
      out_valid <= in_valid;
      out_pixel <= (mag_c > threshold) ? 8'hFF : 8'h00;
    end
  end
endmodule
