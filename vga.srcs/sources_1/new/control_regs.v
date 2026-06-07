`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/06/06 15:52:20
// Design Name: 
// Module Name: control_regs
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


module control_regs(
input           clk,rst_n,
input [9:0]     din_dx,din_dy,
output reg[9:0]dout_dx,dout_dy
);
//同步寄存偏移量，跨模块时序对齐
always@(posedge clk or negedge rst_n)
  begin
    if(!rst_n)
      begin
        dout_dx <=10'd100;
        dout_dy <=10'd100;
      end 
    else 
      begin
        dout_dx <= din_dx;
        dout_dy <= din_dy;
      end
  end
endmodule
