module gamma_lut_rom #(
  parameter string INIT_FILE = "",
  parameter int PIXEL_W = img_pkg::PIXEL_W
) (
  input  logic clk,
  input  logic [PIXEL_W-1:0] addr,
  output logic [PIXEL_W-1:0] q
);
  (* ramstyle = "M10K" *) logic [PIXEL_W-1:0] lut [0:255];
  integer i;

  initial begin
    if (INIT_FILE != "") begin
      $readmemh(INIT_FILE, lut);
    end else begin
      for (i = 0; i < 256; i = i + 1) begin
        lut[i] = logic'(i[7:0]);
      end
    end
  end

  always_ff @(posedge clk) begin
    q <= lut[addr];
  end
endmodule
