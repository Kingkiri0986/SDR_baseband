`timescale 1ns / 1ps

module qpsk_modulator #(
    parameter DATA_WIDTH = 16
)(
    input wire clk,
    input wire rst,
    input wire [1:0] data_in,      // 2 bits input
    input wire data_valid,
    output reg signed [DATA_WIDTH-1:0] i_out,  // In-phase
    output reg signed [DATA_WIDTH-1:0] q_out,  // Quadrature
    output reg data_out_valid
);

// QPSK constellation mapping (Gray coded)
// 00 -> (-1, -1)
// 01 -> (-1, +1)
// 11 -> (+1, +1)
// 10 -> (+1, -1)

localparam signed [DATA_WIDTH-1:0] POS = 16'sd23170;  // 0.707 * 32767
localparam signed [DATA_WIDTH-1:0] NEG = -16'sd23170; // -0.707 * 32767

always @(posedge clk) begin
    if (rst) begin
        i_out <= 0;
        q_out <= 0;
        data_out_valid <= 0;
    end else if (data_valid) begin
        case (data_in)
            2'b00: begin  // -1, -1
                i_out <= NEG;
                q_out <= NEG;
            end
            2'b01: begin  // -1, +1
                i_out <= NEG;
                q_out <= POS;
            end
            2'b11: begin  // +1, +1
                i_out <= POS;
                q_out <= POS;
            end
            2'b10: begin  // +1, -1
                i_out <= POS;
                q_out <= NEG;
            end
        endcase
        data_out_valid <= 1'b1;
    end else begin
        data_out_valid <= 1'b0;
    end
end

endmodule