module gamma_apply #(
  parameter string INIT_FILE = ""
) (
  input  logic clk,
  input  logic rst_n,
  input  logic in_valid,
  input  logic [7:0] in_pixel,
  output logic out_valid,
  output logic [7:0] out_pixel
);
  logic [7:0] lut_q;

  gamma_lut_rom #(
    .INIT_FILE(INIT_FILE),
    .PIXEL_W(8)
  ) u_gamma_lut_rom (
    .clk (clk),
    .addr(in_pixel),
    .q   (lut_q)
  );

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      out_valid <= 1'b0;
      out_pixel <= '0;
    end else begin
      out_valid <= in_valid;
      out_pixel <= lut_q;
    end
  end
endmodule
