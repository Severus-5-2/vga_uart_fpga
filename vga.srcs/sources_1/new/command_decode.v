`timescale 1ns / 1ps
module command_decode(
input           clk,rst_n,
input           rx_done,    //单字节接收完毕
input [7:0]     rx_data,    //收到的指令字符
output reg [9:0]dx,dy       //X/Y偏移坐标
);
//W=向上 dy-1；S=向下dy+1；A=向左dx-1；D=向右dx+1
parameter UP    = 8'h57; //W
parameter DOWN  = 8'h53; //S
parameter LEFT  = 8'h41; //A
parameter RIGHT = 8'h44; //D

//边界限制：防止图片移出屏幕
localparam MIN_POS = 10'd0;
localparam MAX_X = 10'd640 - 10'd128;
localparam MAX_Y = 10'd480 - 10'd128;

always@(posedge clk or negedge rst_n)
  begin
    if(!rst_n)begin
        dx <= 10'd100; //图片初始X起点
        dy <= 10'd100; //图片初始Y起点
    end else if(rx_done)begin //收到有效指令
        case(rx_data)
            LEFT:begin if(dx>MIN_POS) dx <= dx -1'b1; end
            RIGHT:begin if(dx<MAX_X) dx <= dx +1'b1; end
            UP:begin   if(dy>MIN_POS) dy <= dy -1'b1; end
            DOWN:begin if(dy<MAX_Y) dy <= dy +1'b1; end
            default:;
        endcase
    end
end
endmodule