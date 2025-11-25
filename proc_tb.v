`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/25/2025 03:21:59 PM
// Design Name: 
// Module Name: proc_tb
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module proc_tb;
  reg  clock_proc;
  reg  clock_mem;
  reg  rst;
  wire halt;
  parameter CLK_PERIOD = 20;          // Chu kỳ 10ns (100 MHz)
  parameter HALF_PERIOD = CLK_PERIOD / 2; // 5ns
  parameter PHASE_SHIFT = CLK_PERIOD / 4; // 2.5ns (Lệch pha 90 độ);

  Processor uut (
      .clock_proc(clock_proc),
      .clock_mem(clock_mem), 
      .rst(rst),
      .halt(halt)
  );
  
  initial begin
      clock_proc = 1; 
      forever #HALF_PERIOD clock_proc = ~clock_proc;
  end

  initial begin
      clock_mem = 0;
      #PHASE_SHIFT; // Chờ 2.5ns (1/4 chu kỳ)
      forever #HALF_PERIOD clock_mem = ~clock_mem;
  end

  initial begin
    rst = 1;
    // Giữ reset trong 2 chu kỳ
    repeat (2) @(negedge clock_mem);
    rst = 0;
    
    $display("TB: Reset = 0. Run program");
    wait (halt == 1);
    
    // Đã halt
    $display("TB: HALT = 1. Finished");
    $finish;
  end

endmodule
