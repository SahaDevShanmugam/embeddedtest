`timescale 1ns/1ps

module tb_window3x3_regs;
  localparam int IMG_W = 8;

  logic clk;
  logic rst_n;
  logic in_valid;
  logic [7:0] row_m2;
  logic [7:0] row_m1;
  logic [7:0] row_0;
  logic [$clog2(IMG_W)-1:0] in_col;
  logic win_valid;
  logic [7:0] w00, w01, w02, w10, w11, w12, w20, w21, w22;

  window3x3_regs #(
    .IMG_WIDTH(IMG_W),
    .PIXEL_W(8)
  ) dut (
    .clk(clk),
    .rst_n(rst_n),
    .in_valid(in_valid),
    .row_m2(row_m2),
    .row_m1(row_m1),
    .row_0(row_0),
    .in_col(in_col),
    .win_valid(win_valid),
    .w00(w00), .w01(w01), .w02(w02),
    .w10(w10), .w11(w11), .w12(w12),
    .w20(w20), .w21(w21), .w22(w22)
  );

  initial begin
    clk = 1'b0;
    forever #5 clk = ~clk;
  end

  initial begin
    int col;
    rst_n = 1'b0;
    in_valid = 1'b0;
    row_m2 = '0;
    row_m1 = '0;
    row_0  = '0;
    in_col = '0;
    repeat (4) @(posedge clk);
    rst_n = 1'b1;

    for (col = 0; col < IMG_W; col = col + 1) begin
      @(posedge clk);
      in_valid <= 1'b1;
      in_col   <= col[$clog2(IMG_W)-1:0];
      row_m2   <= col;
      row_m1   <= col + 8'd10;
      row_0    <= col + 8'd20;
    end
    @(posedge clk);
    in_valid <= 1'b0;

    if (!win_valid) begin
      $fatal(1, "window valid never asserted");
    end
    $display("tb_window3x3_regs completed.");
    $finish;
  end
endmodule
