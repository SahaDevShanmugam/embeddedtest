`timescale 1ns/1ps

module tb_frame_m10k_store;
  localparam int IMG_W = 16;
  localparam int IMG_H = 16;
  localparam int DEPTH = IMG_W * IMG_H;
  localparam int AW = $clog2(DEPTH);

  logic clk;
  logic rst_n;
  logic wr_en;
  logic [AW-1:0] wr_addr;
  logic [7:0] wr_data;
  logic rd_en;
  logic [AW-1:0] rd_addr;
  logic [7:0] rd_data;

  frame_m10k_store #(
    .IMG_WIDTH(IMG_W),
    .IMG_HEIGHT(IMG_H),
    .PIXEL_W(8)
  ) dut (
    .clk(clk),
    .rst_n(rst_n),
    .wr_en(wr_en),
    .wr_addr(wr_addr),
    .wr_data(wr_data),
    .rd_en(rd_en),
    .rd_addr(rd_addr),
    .rd_data(rd_data)
  );

  initial begin
    clk = 1'b0;
    forever #5 clk = ~clk;
  end

  initial begin
    int idx;
    rst_n = 1'b0;
    wr_en = 1'b0;
    rd_en = 1'b0;
    wr_addr = '0;
    rd_addr = '0;
    wr_data = '0;
    repeat (4) @(posedge clk);
    rst_n = 1'b1;

    // Write a small test pattern.
    for (idx = 0; idx < 32; idx = idx + 1) begin
      @(posedge clk);
      wr_en   <= 1'b1;
      wr_addr <= idx[AW-1:0];
      wr_data <= (idx * 3) & 8'hFF;
    end
    @(posedge clk);
    wr_en <= 1'b0;

    // Read back and compare.
    for (idx = 0; idx < 32; idx = idx + 1) begin
      @(posedge clk);
      rd_en   <= 1'b1;
      rd_addr <= idx[AW-1:0];
      @(posedge clk);
      if (rd_data !== ((idx * 3) & 8'hFF)) begin
        $fatal(1, "frame_m10k_store mismatch at %0d: got=%0d", idx, rd_data);
      end
    end
    $display("tb_frame_m10k_store passed.");
    $finish;
  end
endmodule
