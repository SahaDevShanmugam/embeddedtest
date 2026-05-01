`timescale 1ns/1ps

module run_pipeline_sim;
  tb_pipeline_top u_tb_pipeline_top();

  initial begin
    void'($system("mkdir -p sim_out"));
  end
endmodule
