`timescale 1ns / 1ps

module fir_filter #(
    parameter DATA_WIDTH = 16,
    parameter COEF_WIDTH = 16,
    parameter NUM_TAPS = 51,
    parameter ACC_WIDTH = 36  // Accumulator width
)(
    input wire clk,
    input wire rst,
    input wire signed [DATA_WIDTH-1:0] data_in,
    input wire data_valid,
    output reg signed [DATA_WIDTH-1:0] data_out,
    output reg data_out_valid
);

// Coefficient memory (load your RRC coefficients here)
reg signed [COEF_WIDTH-1:0] coeffs [0:NUM_TAPS-1];

// Delay line (shift register)
reg signed [DATA_WIDTH-1:0] delay_line [0:NUM_TAPS-1];

// Accumulator
reg signed [ACC_WIDTH-1:0] acc;

integer i;

// Initialize coefficients (example - replace with actual RRC values)
initial begin
    // Load from file or hardcode
    $readmemh("rrc_coeffs.hex", coeffs);
end

always @(posedge clk) begin
    if (rst) begin
        for (i = 0; i < NUM_TAPS; i = i + 1) begin
            delay_line[i] <= 0;
        end
        acc <= 0;
        data_out <= 0;
        data_out_valid <= 0;
    end else if (data_valid) begin
        // Shift delay line
        for (i = NUM_TAPS-1; i > 0; i = i - 1) begin
            delay_line[i] <= delay_line[i-1];
        end
        delay_line[0] <= data_in;
        
        // Compute MAC (Multiply-Accumulate)
        acc = 0;
        for (i = 0; i < NUM_TAPS; i = i + 1) begin
            acc = acc + (delay_line[i] * coeffs[i]);
        end
        
        // Scale and output (shift right to remove fractional bits)
        data_out <= acc[ACC_WIDTH-2:ACC_WIDTH-DATA_WIDTH-1];
        data_out_valid <= 1'b1;
    end else begin
        data_out_valid <= 1'b0;
    end
end

endmodule