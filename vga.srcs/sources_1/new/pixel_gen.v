`timescale 1ns / 1ps
module pixel_gen(
input               clk_25m,rst_n,
input [9:0]         pix_x,pix_y,   //屏幕当前坐标
input [9:0]         img_dx,img_dy, //图片左上角偏移
output reg[13:0]    rom_addr,      //送往ROM读地址
output reg          pic_valid      //当前像素在图片内标志
);

localparam IMG_W = 10'd128;
localparam IMG_H = 10'd128;

//当前图片内相对坐标
wire [9:0] rel_x = pix_x - img_dx;
wire [9:0] rel_y = pix_y - img_dy;

always@(*)begin
    if((pix_x >= img_dx)&&(pix_x<img_dx+IMG_W)&&(pix_y>=img_dy)&&(pix_y<img_dy+IMG_H))
      begin
        pic_valid =1'b1;
        rom_addr = rel_y[6:0]*14'd128 + rel_x[6:0];
      end 
    else 
      begin
        pic_valid =1'b0;
        rom_addr  =14'd0; 
      end
end
endmodule