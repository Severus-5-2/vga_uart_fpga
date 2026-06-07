`timescale 1ns / 1ps
module uart_tx(
input           sys_clk,rst_n,
input           tx_en,      //发送使能
input [7:0]     tx_data,    //待发数据
output reg      tx_done,    //发送完成标志
output reg      tx_pin      //串口输出引脚
);
parameter CLK_FREQ=50000000;
parameter BAUD=19200;
parameter BAUD_CNT=CLK_FREQ/BAUD;

reg [12:0]baud_cnt;
reg [3:0] bit_cnt;
reg [7:0]tx_buf;

always@(posedge sys_clk or negedge rst_n)
  begin
    if(!rst_n)
      begin
        baud_cnt<=0;bit_cnt<=0;tx_done<=0;tx_pin<=1'b1;tx_buf<=0;
      end 
    else 
      begin
        tx_done <=1'b0;
        if(tx_en&&bit_cnt==0)
          begin 
            tx_buf<=tx_data;
            bit_cnt<=1;
            baud_cnt<=0;
            tx_pin<=1'b0; //起始位
          end 
        else 
        if(bit_cnt!=0)
          begin
            if(baud_cnt==BAUD_CNT-1)
              begin
                baud_cnt<=0;
                case(bit_cnt)
                    1:tx_pin<=tx_buf[0];
                    2:tx_pin<=tx_buf[1];
                    3:tx_pin<=tx_buf[2];
                    4:tx_pin<=tx_buf[3];
                    5:tx_pin<=tx_buf[4];
                    6:tx_pin<=tx_buf[5];
                    7:tx_pin<=tx_buf[6];
                    8:tx_pin<=tx_buf[7];
                    9:begin tx_pin<=1'b1;tx_done<=1'b1;bit_cnt<=0;end
                endcase
                if(bit_cnt!=9) bit_cnt<=bit_cnt+1;
              end 
                else baud_cnt<=baud_cnt+1;
        end else tx_pin<=1'b1;
    end
end
endmodule