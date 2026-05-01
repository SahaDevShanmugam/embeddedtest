module line4_m10k_buffer #(
  parameter int IMG_WIDTH  = img_pkg::IMG_WIDTH,
  parameter int IMG_HEIGHT = img_pkg::IMG_HEIGHT,
  parameter int PIXEL_W    = img_pkg::PIXEL_W
) (
  input  logic clk,
  input  logic rst_n,
  input  logic in_valid,
  input  logic [PIXEL_W-1:0] in_pixel,
  input  logic [$clog2(IMG_WIDTH)-1:0] in_col,
  input  logic [$clog2(IMG_HEIGHT)-1:0] in_row,
  output logic taps_valid,
  output logic [PIXEL_W-1:0] row_m2,
  output logic [PIXEL_W-1:0] row_m1,
  output logic [PIXEL_W-1:0] row_0,
  output logic [PIXEL_W-1:0] row_p1_preload
);
  (* ramstyle = "M10K" *) logic [PIXEL_W-1:0] line0 [0:IMG_WIDTH-1];
  (* ramstyle = "M10K" *) logic [PIXEL_W-1:0] line1 [0:IMG_WIDTH-1];
  (* ramstyle = "M10K" *) logic [PIXEL_W-1:0] line2 [0:IMG_WIDTH-1];
  (* ramstyle = "M10K" *) logic [PIXEL_W-1:0] line3 [0:IMG_WIDTH-1];

  logic [1:0] bank_cur;
  logic [1:0] bank_m1;
  logic [1:0] bank_m2;
  logic [1:0] bank_p1;

  always_comb begin
    bank_cur = in_row[1:0];
    bank_m1  = bank_cur - 2'd1;
    bank_m2  = bank_cur - 2'd2;
    bank_p1  = bank_cur + 2'd1;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      taps_valid      <= 1'b0;
      row_m2          <= '0;
      row_m1          <= '0;
      row_0           <= '0;
      row_p1_preload  <= '0;
    end else begin
      taps_valid <= 1'b0;
      if (in_valid) begin
        case (bank_cur)
          2'd0: line0[in_col] <= in_pixel;
          2'd1: line1[in_col] <= in_pixel;
          2'd2: line2[in_col] <= in_pixel;
          default: line3[in_col] <= in_pixel;
        endcase

        if (in_row >= 2) begin
          taps_valid <= 1'b1;
          case (bank_m2)
            2'd0: row_m2 <= line0[in_col];
            2'd1: row_m2 <= line1[in_col];
            2'd2: row_m2 <= line2[in_col];
            default: row_m2 <= line3[in_col];
          endcase
          case (bank_m1)
            2'd0: row_m1 <= line0[in_col];
            2'd1: row_m1 <= line1[in_col];
            2'd2: row_m1 <= line2[in_col];
            default: row_m1 <= line3[in_col];
          endcase
          row_0 <= in_pixel;
          case (bank_p1)
            2'd0: row_p1_preload <= line0[in_col];
            2'd1: row_p1_preload <= line1[in_col];
            2'd2: row_p1_preload <= line2[in_col];
            default: row_p1_preload <= line3[in_col];
          endcase
        end
      end
    end
  end
endmodule
