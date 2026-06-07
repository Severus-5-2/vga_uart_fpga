`timescale 1ns / 1ps
module top(
input           clk_50m,    //输出为25
input           rst_n,      //全局低复位
input           uart_rx,    //串口接收引脚
output          hsync,vsync,//VGA同步
output [15:0]   rgb_out     //RGB565 16bit输出
);

//内部连线
wire clk_25m;
wire [9:0] pix_x,pix_y;
wire data_en;
wire rx_done;
wire [7:0]rx_data;
wire [9:0]dx,dy;
wire [9:0]img_dx,img_dy;
wire [13:0]rom_addr;
wire pic_valid;
wire [15:0]rom_data; //ROM读出16bit图像

//例化PLL生成25M（Vivado IP PLL，clk_out1=25M）
clk_wiz_0 u_pll(
    .clk_in1(clk_50m),
    .clk_out1(clk_25m)
);

//1.VGA时序
vga_timing u_vga(
    .clk_25m(clk_25m),
    .rst_n(rst_n),
    .hsync(hsync),
    .vsync(vsync),
    .pixel_x(pix_x),
    .pixel_y(pix_y),
    .data_en(data_en)
);

//2.串口接收
uart_rx u_rx(
    .sys_clk(clk_50m),
    .rst_n(rst_n),
    .rx_pin(uart_rx),
    .rx_done(rx_done),
    .rx_data(rx_data)
);

//3.指令解析
command_decode u_cmd(
    .clk(clk_50m),
    .rst_n(rst_n),
    .rx_done(rx_done),
    .rx_data(rx_data),
    .dx(dx),.dy(dy)
);

//4.偏移寄存
control_regs u_reg(
    .clk(clk_25m),
    .rst_n(rst_n),
    .din_dx(dx),.din_dy(dy),
    .dout_dx(img_dx),.dout_dy(img_dy)
);

//5.像素地址生成
pixel_gen u_pix(
    .clk_25m(clk_25m),
    .rst_n(rst_n),
    .pix_x(pix_x),
    .pix_y(pix_y),
    .img_dx(img_dx),
    .img_dy(img_dy),
    .rom_addr(rom_addr),
    .pic_valid(pic_valid)
);

//6.ROM IP例化（blk_mem_gen_0，单口ROM 16bit位宽、16384深度）
blk_mem_gen_0 u_rom(
    .clka(clk_25m),
    .addra(rom_addr),
    .douta(rom_data)
);

//画面数据输出：有效区域出图片，其余黑屏
assign rgb_out = (data_en&&pic_valid) ? rom_data : 16'd0;

endmodule