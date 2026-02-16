module rvx_vga (

    input  wire clock,   // 100 MHz
    input  wire reset,

    output reg  vga_hsync,
    output reg  vga_vsync,
    output wire [3:0] vga_r,
    output wire [3:0] vga_g,
    output wire [3:0] vga_b,
    output wire [9:0] pixel_x,
output wire [9:0] pixel_y,
input  wire [11:0] pixel_in

);

// 100 MHz -> 25 MHz
reg [1:0] clk_div = 0;
always @(posedge clock)
    clk_div <= clk_div + 1;

wire pixel_clk = clk_div[1];

// 640x480 timing
localparam H_VISIBLE = 640;
localparam H_FRONT   = 16;
localparam H_SYNC    = 96;
localparam H_BACK    = 48;
localparam H_TOTAL   = 800;

localparam V_VISIBLE = 480;
localparam V_FRONT   = 10;
localparam V_SYNC    = 2;
localparam V_BACK    = 33;
localparam V_TOTAL   = 525;

reg [9:0] h_count = 0;
reg [9:0] v_count = 0;

always @(posedge pixel_clk) begin
    if (reset) begin
        h_count <= 0;
        v_count <= 0;
    end else begin
        if (h_count == H_TOTAL - 1) begin
            h_count <= 0;
            if (v_count == V_TOTAL - 1)
                v_count <= 0;
            else
                v_count <= v_count + 1;
        end else
            h_count <= h_count + 1;
    end
end

// Sync signals (active LOW)
always @(posedge pixel_clk) begin
    vga_hsync <= ~(
        h_count >= H_VISIBLE + H_FRONT &&
        h_count <  H_VISIBLE + H_FRONT + H_SYNC
    );

    vga_vsync <= ~(
        v_count >= V_VISIBLE + V_FRONT &&
        v_count <  V_VISIBLE + V_FRONT + V_SYNC
    );
end

wire active_video =
    (h_count < H_VISIBLE) &&
    (v_count < V_VISIBLE);

// 3 vertical color bars
assign vga_r = active_video ? pixel_in[11:8] : 4'b0;
assign vga_g = active_video ? pixel_in[7:4]  : 4'b0;
assign vga_b = active_video ? pixel_in[3:0]  : 4'b0;


endmodule
