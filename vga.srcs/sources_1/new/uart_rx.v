`timescale 1ns / 1ps
module uart_rx(
input           sys_clk,    //50M系统时钟
input           rst_n,      //低电平复位
input           rx_pin,     //串口输入引脚
output reg      rx_done,    //单字节接收完成标志
output reg [7:0]rx_data     //接收完成的8bit数据
);
parameter CLK_FREQ = 50000000;
parameter BAUD     = 19200;
parameter BAUD_CNT = CLK_FREQ / BAUD; //单比特计数2602

reg [12:0] baud_cnt; //波特率分频计数器
reg [3:0]  bit_cnt;  //接收bit位计数0~9
reg        rx_sync1,rx_sync2; //两级同步消除亚稳态
reg        rx_reg;   //寄存串口电平

//输入同步打两拍
always@(posedge sys_clk or negedge rst_n)
  begin
    if(!rst_n)
      begin
        rx_sync1 <=1'b1;rx_sync2<=1'b1;
      end 
    else 
      begin
        rx_sync1 <= rx_pin;
        rx_sync2 <= rx_sync1;
      end
end
always@(*) rx_reg = rx_sync2;

//分频计数、串口状态机
always@(posedge sys_clk or negedge rst_n)begin
    if(!rst_n)begin
        baud_cnt <= 13'd0;
        bit_cnt  <= 4'd0;
        rx_done  <= 1'b0;
        rx_data  <= 8'd0;
    end else begin
        rx_done <= 1'b0; //脉冲标志只维持1周期
        if(bit_cnt == 4'd0)begin //空闲态，等待起始位下降沿
            if(rx_reg == 1'b0)begin
                baud_cnt <= BAUD_CNT/2; //起始位中点采样
                bit_cnt <= bit_cnt +1'b1;
            end
        end else begin
            if(baud_cnt == BAUD_CNT -1'b1)begin //到比特中点
                baud_cnt <= 13'd0;
                case(bit_cnt)
                    4'd1:rx_data[0] <= rx_reg;
                    4'd2:rx_data[1] <= rx_reg;
                    4'd3:rx_data[2] <= rx_reg;
                    4'd4:rx_data[3] <= rx_reg;
                    4'd5:rx_data[4] <= rx_reg;
                    4'd6:rx_data[5] <= rx_reg;
                    4'd7:rx_data[6] <= rx_reg;
                    4'd8:rx_data[7] <= rx_reg;
                    4'd9:begin //停止位
                        rx_done <= 1'b1;
                        bit_cnt <= 4'd0;
                    end
                endcase
                if(bit_cnt != 4'd9) bit_cnt <= bit_cnt+1'b1;
            end else begin
                baud_cnt <= baud_cnt+1'b1;
            end
        end
    end
end
endmodule