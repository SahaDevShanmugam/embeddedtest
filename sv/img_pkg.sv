package img_pkg;
  parameter int IMG_WIDTH  = 512;
  parameter int IMG_HEIGHT = 512;
  parameter int PIXEL_W    = 8;
  parameter int FRAME_PIXELS = IMG_WIDTH * IMG_HEIGHT;
  parameter int FRAME_ADDR_W = $clog2(FRAME_PIXELS);

  parameter int ACC_W = 16;

  typedef enum logic [1:0] {
    ALGO_SOBEL = 2'd0,
    ALGO_LAPL  = 2'd1,
    ALGO_GAMMA = 2'd2
  } algo_sel_t;

  function automatic logic [PIXEL_W-1:0] sat_u8(input logic signed [ACC_W-1:0] value);
    if (value < 0) begin
      sat_u8 = '0;
    end else if (value > 16'sd255) begin
      sat_u8 = 8'hFF;
    end else begin
      sat_u8 = logic'(value[7:0]);
    end
  endfunction

  function automatic logic [ACC_W-1:0] abs_s(input logic signed [ACC_W-1:0] value);
    if (value < 0) begin
      abs_s = logic'(-value);
    end else begin
      abs_s = logic'(value);
    end
  endfunction
endpackage
