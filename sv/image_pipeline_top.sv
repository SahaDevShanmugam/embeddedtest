module image_pipeline_top #(
  parameter int IMG_WIDTH  = img_pkg::IMG_WIDTH,
  parameter int IMG_HEIGHT = img_pkg::IMG_HEIGHT,
  parameter string GAMMA_INIT_FILE = ""
) (
  input  logic        clk,
  input  logic        rst_n,
  input  logic [5:0]  avs_address,
  input  logic        avs_write,
  input  logic        avs_read,
  input  logic [31:0] avs_writedata,
  output logic [31:0] avs_readdata,
  output logic        avs_waitrequest,
  output logic        out_valid,
  output logic [7:0]  out_pixel
);
  logic frame_wr_en;
  logic [$clog2(IMG_WIDTH*IMG_HEIGHT)-1:0] frame_wr_addr;
  logic [7:0] frame_wr_data;
  img_pkg::algo_sel_t algo_select;
  logic [7:0] threshold;
  logic [15:0] gamma_q8;
  logic load_done;

  logic rd_en;
  logic [$clog2(IMG_WIDTH*IMG_HEIGHT)-1:0] rd_addr;
  logic [7:0] rd_data;

  logic sched_running;
  logic sched_done;
  logic sched_pix_valid;
  logic [7:0] sched_pix_data;
  logic [$clog2(IMG_WIDTH)-1:0] sched_col;
  logic [$clog2(IMG_HEIGHT)-1:0] sched_row;

  logic line_taps_valid;
  logic [7:0] row_m2;
  logic [7:0] row_m1;
  logic [7:0] row_0;
  logic [7:0] row_p1_preload;

  logic win_valid;
  logic [7:0] w00, w01, w02, w10, w11, w12, w20, w21, w22;

  logic sobel_valid;
  logic [7:0] sobel_pixel;
  logic lapl_valid;
  logic [7:0] lapl_pixel;
  logic gamma_valid;
  logic [7:0] gamma_pixel;

  logic process_start;
  logic load_done_d;

  avalon_img_loader #(
    .IMG_WIDTH(IMG_WIDTH),
    .IMG_HEIGHT(IMG_HEIGHT)
  ) u_avalon_img_loader (
    .clk(clk),
    .rst_n(rst_n),
    .avs_address(avs_address),
    .avs_write(avs_write),
    .avs_read(avs_read),
    .avs_writedata(avs_writedata),
    .avs_readdata(avs_readdata),
    .avs_waitrequest(avs_waitrequest),
    .frame_wr_en(frame_wr_en),
    .frame_wr_addr(frame_wr_addr),
    .frame_wr_data(frame_wr_data),
    .algo_select(algo_select),
    .threshold(threshold),
    .gamma_q8(gamma_q8),
    .load_done(load_done)
  );

  frame_m10k_store #(
    .IMG_WIDTH(IMG_WIDTH),
    .IMG_HEIGHT(IMG_HEIGHT),
    .PIXEL_W(8)
  ) u_frame_m10k_store (
    .clk(clk),
    .rst_n(rst_n),
    .wr_en(frame_wr_en),
    .wr_addr(frame_wr_addr),
    .wr_data(frame_wr_data),
    .rd_en(rd_en),
    .rd_addr(rd_addr),
    .rd_data(rd_data)
  );

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      load_done_d  <= 1'b0;
      process_start <= 1'b0;
    end else begin
      load_done_d <= load_done;
      process_start <= load_done & ~load_done_d;
    end
  end

  frame_read_scheduler #(
    .IMG_WIDTH(IMG_WIDTH),
    .IMG_HEIGHT(IMG_HEIGHT),
    .PIXEL_W(8)
  ) u_frame_read_scheduler (
    .clk(clk),
    .rst_n(rst_n),
    .start(process_start),
    .running(sched_running),
    .done(sched_done),
    .rd_en(rd_en),
    .rd_addr(rd_addr),
    .rd_data(rd_data),
    .pix_valid(sched_pix_valid),
    .pix_data(sched_pix_data),
    .pix_col(sched_col),
    .pix_row(sched_row)
  );

  line4_m10k_buffer #(
    .IMG_WIDTH(IMG_WIDTH),
    .IMG_HEIGHT(IMG_HEIGHT),
    .PIXEL_W(8)
  ) u_line4_m10k_buffer (
    .clk(clk),
    .rst_n(rst_n),
    .in_valid(sched_pix_valid),
    .in_pixel(sched_pix_data),
    .in_col(sched_col),
    .in_row(sched_row),
    .taps_valid(line_taps_valid),
    .row_m2(row_m2),
    .row_m1(row_m1),
    .row_0(row_0),
    .row_p1_preload(row_p1_preload)
  );

  window3x3_regs #(
    .IMG_WIDTH(IMG_WIDTH),
    .PIXEL_W(8)
  ) u_window3x3_regs (
    .clk(clk),
    .rst_n(rst_n),
    .in_valid(line_taps_valid),
    .row_m2(row_m2),
    .row_m1(row_m1),
    .row_0(row_0),
    .in_col(sched_col),
    .win_valid(win_valid),
    .w00(w00), .w01(w01), .w02(w02),
    .w10(w10), .w11(w11), .w12(w12),
    .w20(w20), .w21(w21), .w22(w22)
  );

  sobel3x3_threshold u_sobel3x3_threshold (
    .clk(clk),
    .rst_n(rst_n),
    .in_valid(win_valid),
    .w00(w00), .w01(w01), .w02(w02),
    .w10(w10), .w11(w11), .w12(w12),
    .w20(w20), .w21(w21), .w22(w22),
    .threshold(threshold),
    .out_valid(sobel_valid),
    .out_pixel(sobel_pixel)
  );

  laplacian3x3_sharpen u_laplacian3x3_sharpen (
    .clk(clk),
    .rst_n(rst_n),
    .in_valid(win_valid),
    .w01(w01),
    .w10(w10),
    .w11(w11),
    .w12(w12),
    .w21(w21),
    .out_valid(lapl_valid),
    .out_pixel(lapl_pixel)
  );

  gamma_apply #(
    .INIT_FILE(GAMMA_INIT_FILE)
  ) u_gamma_apply (
    .clk(clk),
    .rst_n(rst_n),
    .in_valid(sched_pix_valid),
    .in_pixel(sched_pix_data),
    .out_valid(gamma_valid),
    .out_pixel(gamma_pixel)
  );

  algo_select_mux u_algo_select_mux (
    .clk(clk),
    .rst_n(rst_n),
    .algo_select(algo_select),
    .sobel_valid(sobel_valid),
    .sobel_pixel(sobel_pixel),
    .lapl_valid(lapl_valid),
    .lapl_pixel(lapl_pixel),
    .gamma_valid(gamma_valid),
    .gamma_pixel(gamma_pixel),
    .out_valid(out_valid),
    .out_pixel(out_pixel)
  );

endmodule
