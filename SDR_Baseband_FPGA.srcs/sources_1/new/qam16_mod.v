`timescale 1ns / 1ps

module qam16_modulator #(
    parameter DATA_WIDTH = 16
)(
    input wire clk,
    input wire rst,
    input wire [3:0] data_in,      // 4 bits input
    input wire data_valid,
    output reg signed [DATA_WIDTH-1:0] i_out,
    output reg signed [DATA_WIDTH-1:0] q_out,
    output reg data_out_valid
);

// 16-QAM constellation points (normalized)
// Levels: -3, -1, +1, +3 (scaled to fit in 16-bit)
localparam signed [DATA_WIDTH-1:0] LEVEL_3 = 16'sd29491;   // 0.9 * 32767
localparam signed [DATA_WIDTH-1:0] LEVEL_1 = 16'sd9830;    // 0.3 * 32767
localparam signed [DATA_WIDTH-1:0] LEVEL_NEG1 = -16'sd9830;
localparam signed [DATA_WIDTH-1:0] LEVEL_NEG3 = -16'sd29491;

always @(posedge clk) begin
    if (rst) begin
        i_out <= 0;
        q_out <= 0;
        data_out_valid <= 0;
    end else if (data_valid) begin
        // Map 4 bits to I and Q
        // First 2 bits control I, last 2 bits control Q
        case (data_in[3:2])  // I channel
            2'b00: i_out <= LEVEL_NEG3;
            2'b01: i_out <= LEVEL_NEG1;
            2'b11: i_out <= LEVEL_1;
            2'b10: i_out <= LEVEL_3;
        endcase
        
        case (data_in[1:0])  // Q channel
            2'b00: q_out <= LEVEL_NEG3;
            2'b01: q_out <= LEVEL_NEG1;
            2'b11: q_out <= LEVEL_1;
            2'b10: q_out <= LEVEL_3;
        endcase
        
        data_out_valid <= 1'b1;
    end else begin
        data_out_valid <= 1'b0;
    end
end

endmodule