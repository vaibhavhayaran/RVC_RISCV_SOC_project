// SPDX-License-Identifier: MIT

module rvx_vga (

    input  wire        clock,      // 100 MHz
    input  wire        reset,

    output wire        vga_hsync,
    output wire        vga_vsync,
    output wire [3:0]  vga_r,
    output wire [3:0]  vga_g,
    output wire [3:0]  vga_b
);

    // ============================================
    // Pixel Clock Divider (100MHz -> 25MHz)
    // ============================================

    reg [1:0] clk_div;
    always @(posedge clock)
        clk_div <= clk_div + 1;

    wire pixel_tick = (clk_div == 2'b00);

    // ============================================
    // Horizontal + Vertical Counters
    // ============================================

    reg [9:0] h_count = 0;
    reg [9:0] v_count = 0;

    always @(posedge clock) begin
        if (reset) begin
            h_count <= 0;
            v_count <= 0;
        end
        else if (pixel_tick) begin
            if (h_count == 799) begin
                h_count <= 0;
                if (v_count == 524)
                    v_count <= 0;
                else
                    v_count <= v_count + 1;
            end
            else begin
                h_count <= h_count + 1;
            end
        end
    end

    // ============================================
    // Sync Signals (Active Low)
    // ============================================

    assign vga_hsync = ~((h_count >= 656) && (h_count < 752));
    assign vga_vsync = ~((v_count >= 490) && (v_count < 492));

    // ============================================
    // Visible Area
    // ============================================

    wire visible_area;
    assign visible_area = (h_count < 640) && (v_count < 480);

    // ============================================
    // Test Pattern: Color Bars
    // ============================================

    wire [3:0] red, green, blue;

    assign red   = (visible_area && h_count < 213) ? 4'hF : 4'h0;
    assign green = (visible_area && h_count >= 213 && h_count < 426) ? 4'hF : 4'h0;
    assign blue  = (visible_area && h_count >= 426) ? 4'hF : 4'h0;

    assign vga_r = red;
    assign vga_g = green;
    assign vga_b = blue;

endmodule
