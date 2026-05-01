module algo_select_mux (
  input  logic clk,
  input  logic rst_n,
  input  img_pkg::algo_sel_t algo_select,
  input  logic sobel_valid,
  input  logic [7:0] sobel_pixel,
  input  logic lapl_valid,
  input  logic [7:0] lapl_pixel,
  input  logic gamma_valid,
  input  logic [7:0] gamma_pixel,
  output logic out_valid,
  output logic [7:0] out_pixel
);
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      out_valid <= 1'b0;
      out_pixel <= '0;
    end else begin
      unique case (algo_select)
        img_pkg::ALGO_SOBEL: begin
          out_valid <= sobel_valid;
          out_pixel <= sobel_pixel;
        end
        img_pkg::ALGO_LAPL: begin
          out_valid <= lapl_valid;
          out_pixel <= lapl_pixel;
        end
        default: begin
          out_valid <= gamma_valid;
          out_pixel <= gamma_pixel;
        end
      endcase
    end
  end
endmodule
