`timescale 1ns/1ps

module tb_pipeline_top;
  import img_pkg::*;
  import synth_profile_pkg::*;
  import pixel_dump_pkg::*;

  localparam int IMG_W = IMG_WIDTH;
  localparam int IMG_H = IMG_HEIGHT;
  localparam int FRAME_PIXELS = IMG_W * IMG_H;
  localparam int REG_CTRL        = 'h00;
  localparam int REG_STATUS      = 'h01;
  localparam int REG_ALGO_SELECT = 'h02;
  localparam int REG_THRESHOLD   = 'h03;
  localparam int REG_GAMMA_Q8    = 'h04;
  localparam int REG_PIXEL_DATA  = 'h05;

  logic clk;
  logic rst_n;
  logic [5:0] avs_address;
  logic avs_write;
  logic avs_read;
  logic [31:0] avs_writedata;
  logic [31:0] avs_readdata;
  logic avs_waitrequest;
  logic out_valid;
  logic [7:0] out_pixel;

  logic [7:0] synth_frame [0:FRAME_PIXELS-1];
  synth_profile_t active_profile;

  integer in_fd_csv;
  integer out_fd_csv;
  integer out_fd_pgm;
  integer out_count;
  integer expected_count;
  integer capture_width;
  integer capture_height;
  logic   capture_enable;

  integer i;
  integer x;
  integer y;
  integer idx;

  synth_ct_frame_gen u_synth_ct_frame_gen();

  image_pipeline_top #(
    .IMG_WIDTH(IMG_W),
    .IMG_HEIGHT(IMG_H),
    .GAMMA_INIT_FILE("")
  ) dut (
    .clk(clk),
    .rst_n(rst_n),
    .avs_address(avs_address),
    .avs_write(avs_write),
    .avs_read(avs_read),
    .avs_writedata(avs_writedata),
    .avs_readdata(avs_readdata),
    .avs_waitrequest(avs_waitrequest),
    .out_valid(out_valid),
    .out_pixel(out_pixel)
  );

  initial begin
    clk = 1'b0;
    forever #5 clk = ~clk;
  end

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      out_count <= 0;
    end else if (capture_enable && out_valid) begin
      dump_pixel_triplet(
        out_fd_csv,
        out_count,
        out_count / capture_width,
        out_count % capture_width,
        out_pixel
      );
      dump_pgm_pixel(out_fd_pgm, out_pixel);
      out_count <= out_count + 1;
    end
  end

  task automatic avalon_write32(input logic [5:0] addr, input logic [31:0] data);
    @(posedge clk);
    avs_address   <= addr;
    avs_writedata <= data;
    avs_write     <= 1'b1;
    avs_read      <= 1'b0;
    @(posedge clk);
    avs_write     <= 1'b0;
    avs_address   <= '0;
    avs_writedata <= '0;
  endtask

  task automatic build_synthetic_frame(input synth_profile_t profile);
    for (y = 0; y < IMG_H; y = y + 1) begin
      for (x = 0; x < IMG_W; x = x + 1) begin
        idx = y * IMG_W + x;
        synth_frame[idx] = u_synth_ct_frame_gen.pixel_at(x, y, profile);
      end
    end
  endtask

  task automatic dump_input_synth_frame(input string path_csv, input string path_pgm);
    open_dump_file(path_csv, in_fd_csv);
    open_dump_file(path_pgm, out_fd_pgm);
    $fwrite(in_fd_csv, "idx,row,col,pixel\n");
    write_pgm_header(out_fd_pgm, IMG_W, IMG_H);
    for (i = 0; i < FRAME_PIXELS; i = i + 1) begin
      dump_pixel_triplet(in_fd_csv, i, i / IMG_W, i % IMG_W, synth_frame[i]);
      dump_pgm_pixel(out_fd_pgm, synth_frame[i]);
    end
    $fclose(in_fd_csv);
    $fclose(out_fd_pgm);
  endtask

  task automatic load_frame_to_dut();
    avalon_write32(REG_CTRL[5:0], 32'h00000003); // start + load enable
    for (i = 0; i < FRAME_PIXELS; i = i + 1) begin
      avalon_write32(REG_PIXEL_DATA[5:0], {24'h0, synth_frame[i]});
    end
    avalon_write32(REG_CTRL[5:0], 32'h00000000);
  endtask

  task automatic run_mode(
    input img_pkg::algo_sel_t mode,
    input logic [7:0] threshold,
    input logic [15:0] gamma_q8_cfg,
    input string out_csv,
    input string out_pgm
  );
    integer timeout;
    begin
      if (mode == img_pkg::ALGO_GAMMA) begin
        expected_count = FRAME_PIXELS;
        capture_width  = IMG_W;
        capture_height = IMG_H;
      end else begin
        expected_count = (IMG_W - 2) * (IMG_H - 2);
        capture_width  = IMG_W - 2;
        capture_height = IMG_H - 2;
      end

      avalon_write32(REG_ALGO_SELECT[5:0], {30'h0, mode});
      avalon_write32(REG_THRESHOLD[5:0], {24'h0, threshold});
      avalon_write32(REG_GAMMA_Q8[5:0], {16'h0, gamma_q8_cfg});

      open_dump_file(out_csv, out_fd_csv);
      open_dump_file(out_pgm, out_fd_pgm);
      $fwrite(out_fd_csv, "idx,row,col,pixel\n");
      write_pgm_header(out_fd_pgm, capture_width, capture_height);
      out_count = 0;
      capture_enable = 1'b1;

      load_frame_to_dut();

      timeout = 0;
      while (out_count < expected_count && timeout < 3000000) begin
        @(posedge clk);
        timeout = timeout + 1;
      end

      capture_enable = 1'b0;
      $fclose(out_fd_csv);
      $fclose(out_fd_pgm);

      if (out_count != expected_count) begin
        $fatal(1, "Mode %0d output count mismatch: got=%0d expected=%0d", mode, out_count, expected_count);
      end
    end
  endtask

  initial begin
    rst_n = 1'b0;
    avs_address = '0;
    avs_write = 1'b0;
    avs_read = 1'b0;
    avs_writedata = '0;
    capture_enable = 1'b0;
    out_count = 0;

    active_profile = PROFILE_CLOSE_TO_SAMPLE;
    build_synthetic_frame(active_profile);
    dump_input_synth_frame("sim_out/input_synth_pixels.csv", "sim_out/input_synth.pgm");

    repeat (8) @(posedge clk);
    rst_n = 1'b1;

    run_mode(img_pkg::ALGO_SOBEL, 8'd100, 16'h0080,
             "sim_out/sobel_out_pixels.csv", "sim_out/sobel_out.pgm");
    run_mode(img_pkg::ALGO_LAPL, 8'd100, 16'h0080,
             "sim_out/laplacian_out_pixels.csv", "sim_out/laplacian_out.pgm");
    run_mode(img_pkg::ALGO_GAMMA, 8'd100, 16'h0080,
             "sim_out/gamma_out_pixels.csv", "sim_out/gamma_out.pgm");

    $display("Simulation complete. Pixel dumps generated in sim_out/.");
    $finish;
  end
endmodule
