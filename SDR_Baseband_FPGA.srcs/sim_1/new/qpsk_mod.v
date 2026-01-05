`timescale 1ns / 1ps

module qpsk_mod_tb;

reg clk;
reg rst;
reg [1:0] data_in;
reg data_valid;
wire signed [15:0] i_out, q_out;
wire data_out_valid;

// Instantiate DUT
qpsk_modulator #(
    .DATA_WIDTH(16)
) dut (
    .clk(clk),
    .rst(rst),
    .data_in(data_in),
    .data_valid(data_valid),
    .i_out(i_out),
    .q_out(q_out),
    .data_out_valid(data_out_valid)
);

// Clock generation
initial clk = 0;
always #5 clk = ~clk;  // 100 MHz clock

// Test stimulus
initial begin
    $display("Starting QPSK Modulator Test");
    
    // Initialize
    rst = 1;
    data_in = 0;
    data_valid = 0;
    #20;
    rst = 0;
    #10;
    
    // Test all 4 symbols
    data_valid = 1;
    
    data_in = 2'b00;
    #10;
    $display("Input: 00, I: %d, Q: %d", i_out, q_out);
    
    data_in = 2'b01;
    #10;
    $display("Input: 01, I: %d, Q: %d", i_out, q_out);
    
    data_in = 2'b11;
    #10;
    $display("Input: 11, I: %d, Q: %d", i_out, q_out);
    
    data_in = 2'b10;
    #10;
    $display("Input: 10, I: %d, Q: %d", i_out, q_out);
    
    data_valid = 0;
    #50;
    
    $display("Test Complete");
    $finish;
end

// Optional: Save waveforms
initial begin
    $dumpfile("qpsk_mod_tb.vcd");
    $dumpvars(0, qpsk_mod_tb);
end

endmodule