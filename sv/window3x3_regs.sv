module window3x3_regs #(
  parameter int IMG_WIDTH = img_pkg::IMG_WIDTH,
  parameter int PIXEL_W   = img_pkg::PIXEL_W
) (
  input  logic clk,
  input  logic rst_n,
  input  logic in_valid,
  input  logic [PIXEL_W-1:0] row_m2,
  input  logic [PIXEL_W-1:0] row_m1,
  input  logic [PIXEL_W-1:0] row_0,
  input  logic [$clog2(IMG_WIDTH)-1:0] in_col,
  output logic win_valid,
  output logic [PIXEL_W-1:0] w00,
  output logic [PIXEL_W-1:0] w01,
  output logic [PIXEL_W-1:0] w02,
  output logic [PIXEL_W-1:0] w10,
  output logic [PIXEL_W-1:0] w11,
  output logic [PIXEL_W-1:0] w12,
  output logic [PIXEL_W-1:0] w20,
  output logic [PIXEL_W-1:0] w21,
  output logic [PIXEL_W-1:0] w22
);
  logic [PIXEL_W-1:0] r0_s0, r0_s1, r0_s2;
  logic [PIXEL_W-1:0] r1_s0, r1_s1, r1_s2;
  logic [PIXEL_W-1:0] r2_s0, r2_s1, r2_s2;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      r0_s0 <= '0; r0_s1 <= '0; r0_s2 <= '0;
      r1_s0 <= '0; r1_s1 <= '0; r1_s2 <= '0;
      r2_s0 <= '0; r2_s1 <= '0; r2_s2 <= '0;
      win_valid <= 1'b0;
    end else begin
      win_valid <= 1'b0;
      if (in_valid) begin
        r0_s0 <= r0_s1;
        r0_s1 <= r0_s2;
        r0_s2 <= row_m2;

        r1_s0 <= r1_s1;
        r1_s1 <= r1_s2;
        r1_s2 <= row_m1;

        r2_s0 <= r2_s1;
        r2_s1 <= r2_s2;
        r2_s2 <= row_0;

        if (in_col >= 2) begin
          win_valid <= 1'b1;
        end
      end
    end
  end

  assign w00 = r0_s0;
  assign w01 = r0_s1;
  assign w02 = r0_s2;
  assign w10 = r1_s0;
  assign w11 = r1_s1;
  assign w12 = r1_s2;
  assign w20 = r2_s0;
  assign w21 = r2_s1;
  assign w22 = r2_s2;
endmodule
