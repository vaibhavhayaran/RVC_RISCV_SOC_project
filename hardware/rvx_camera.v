// SPDX-License-Identifier: MIT

module rvx_camera (

  input  wire         clock,
  input  wire         reset,

  // Bus interface
  input  wire  [4:0]  rw_address,
  output reg   [31:0] read_data,
  input  wire         read_request,
  output reg          read_response,
  input  wire  [31:0] write_data,
  input  wire  [3:0]  write_strobe,
  input  wire         write_request,
  output reg          write_response

);

  // ==========================================================
  // Camera Control Registers
  // ==========================================================

  reg        reg_enable;       // 0x00
  reg        reg_capture;      // 0x04
  reg [15:0] reg_width;        // 0x08
  reg [15:0] reg_height;       // 0x0C
  reg        reg_done;         // 0x10 (status)

  // ==========================================================
  // Write Logic
  // ==========================================================

  always @(posedge clock) begin
    if (reset) begin
      reg_enable  <= 1'b0;
      reg_capture <= 1'b0;
      reg_width   <= 16'd320;
      reg_height  <= 16'd240;
      reg_done    <= 1'b0;
    end
    else if (write_request) begin
      case (rw_address[4:2])   // word aligned
        3'b000: reg_enable  <= write_data[0];
        3'b001: reg_capture <= write_data[0];
        3'b010: reg_width   <= write_data[15:0];
        3'b011: reg_height  <= write_data[15:0];
        default: ;
      endcase
    end
  end

  // ==========================================================
  // Fake capture done logic (temporary)
  // ==========================================================

  always @(posedge clock) begin
    if (reset)
      reg_done <= 1'b0;
    else if (reg_capture)
      reg_done <= 1'b1;  // immediately done (stub)
    else
      reg_done <= 1'b0;
  end

  // ==========================================================
  // Read Logic
  // ==========================================================

  always @(*) begin
    read_data = 32'b0;

    case (rw_address[4:2])
      3'b000: read_data = {31'b0, reg_enable};
      3'b001: read_data = {31'b0, reg_capture};
      3'b010: read_data = {16'b0, reg_width};
      3'b011: read_data = {16'b0, reg_height};
      3'b100: read_data = {31'b0, reg_done};
      default: read_data = 32'b0;
    endcase
  end

  // ==========================================================
  // Bus handshake responses (single-cycle compliant)
  // ==========================================================

  always @(posedge clock) begin
    if (reset) begin
      read_response  <= 1'b0;
      write_response <= 1'b0;
    end
    else begin
      read_response  <= read_request;
      write_response <= write_request;
    end
  end

endmodule
