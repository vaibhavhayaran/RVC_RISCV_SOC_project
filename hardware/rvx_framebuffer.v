module rvx_framebuffer (

    input  wire        clock,

    input  wire [9:0]  x,
    input  wire [9:0]  y,
    output reg  [11:0] pixel_out,

    input  wire        we,
    input  wire [16:0] wr_addr,
    input  wire [11:0] wr_data
);

localparam WIDTH  = 320;
localparam HEIGHT = 240;

reg [11:0] framebuffer [0:WIDTH*HEIGHT-1];

reg [16:0] rd_addr;

integer i;

initial begin
    for (i = 0; i < WIDTH*HEIGHT; i = i + 1) begin
        if ((i % WIDTH) < (WIDTH/3))
            framebuffer[i] = 12'hF00; // RED
        else if ((i % WIDTH) < (2*WIDTH/3))
            framebuffer[i] = 12'h0F0; // GREEN
        else
            framebuffer[i] = 12'h00F; // BLUE
    end
end

always @(posedge clock) begin
    // REGISTERED address calculation
    rd_addr <= (x >> 1) + ((y >> 1) * WIDTH);

    pixel_out <= framebuffer[rd_addr];

    if (we)
        framebuffer[wr_addr] <= wr_data;
end

endmodule
