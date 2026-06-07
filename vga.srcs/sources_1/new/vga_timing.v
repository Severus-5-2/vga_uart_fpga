`timescale 1ns / 1ps
module vga_timing(
input           clk_25m,    //VGA像素时钟25MHz
input           rst_n,      //低电平复位
output reg      hsync,      //行同步信号，低有效
output reg      vsync,      //场同步信号，低有效
output [9:0]    pixel_x,    //当前屏幕X坐标0~639有效
output [9:0]    pixel_y,    //当前屏幕Y坐标0~479有效
output          data_en     //画面有效显示使能，1=输出RGB
);
//640*480@60Hz标准时序参数
parameter H_SYNC  = 10'd96;   //行同步脉冲宽度
parameter H_BACK  = 10'd48;   //行后沿
parameter H_DISP  = 10'd640;  //行有效显示
parameter H_FRONT = 10'd8;    //行前沿
parameter H_TOTAL = H_SYNC+H_BACK+H_DISP+H_FRONT; //单总行数800

parameter V_SYNC  = 10'd2;    //场同步脉冲
parameter V_BACK  = 10'd25;   //场后沿
parameter V_DISP  = 10'd480;  //场有效显示
parameter V_FRONT = 10'd2;    //场前沿
parameter V_TOTAL = V_SYNC+V_BACK+V_DISP+V_FRONT; //单帧总行525

reg [9:0] h_cnt; //行像素计数器
reg [9:0] v_cnt; //场行计数器


always@(posedge clk_25m or negedge rst_n)
  begin
    if(!rst_n)
        h_cnt <= 10'd0;
    else 
    if(h_cnt == H_TOTAL - 1'b1)
        h_cnt <= 10'd0;
    else
        h_cnt <= h_cnt + 1'b1;
  end

always@(posedge clk_25m or negedge rst_n)
  begin
    if(!rst_n)
        v_cnt <= 10'd0;
    else 
    if(h_cnt == H_TOTAL - 1'b1)
      begin
        if(v_cnt == V_TOTAL - 1'b1)
            v_cnt <= 10'd0;
        else
            v_cnt <= v_cnt + 1'b1;
      end
  end

//生成行同步：同步区间拉低
always@(*)
begin
    hsync = (h_cnt < H_SYNC) ? 1'b0 : 1'b1;
end
//生成场同步
always@(*)
begin
    vsync = (v_cnt < V_SYNC) ? 1'b0 : 1'b1;
end

//有效画面坐标
assign pixel_x = h_cnt - H_SYNC - H_BACK;
assign pixel_y = v_cnt - V_SYNC - V_BACK;
//画面使能：坐标落在有效区域
assign data_en = ((pixel_x < H_DISP) && (pixel_y < V_DISP)) ? 1'b1 :1'b0;

endmodule