`timescale 1ns / 1ps

module system_tb;

reg clk;
reg rst;
reg [3:0] tx_data;
reg tx_valid;
reg modulation_sel;
wire signed [15:0] dac_i, dac_q;
wire dac_valid;

// Loopback: DAC → ADC
reg signed [15:0] adc_i, adc_q;
reg adc_valid;

wire signed [15:0] fft_mag;
wire fft_valid;
wire tx_active, rx_active;

// Instantiate top module
sdr_baseband_top #(
    .DATA_WIDTH(16),
    .CLK_FREQ(100_000_000)
) dut (
    .clk(clk),
    .rst(rst),
    .tx_data(tx_data),
    .tx_valid(tx_valid),
    .modulation_sel(modulation_sel),
    .dac_i(dac_i),
    .dac_q(dac_q),
    .dac_valid(dac_valid),
    .adc_i(adc_i),
    .adc_q(adc_q),
    .adc_valid(adc_valid),
    .fft_mag(fft_mag),
    .fft_valid(fft_valid),
    .tx_active(tx_active),
    .rx_active(rx_active)
);

// Clock generation
initial clk = 0;
always #5 clk = ~clk;

// Loopback with delay
always @(posedge clk) begin
    adc_i <= dac_i;
    adc_q <= dac_q;
    adc_valid <= dac_valid;
end

// Test stimulus
integer i;
initial begin
    $display("=== SDR Baseband System Test ===");
    
    rst = 1;
    tx_data = 0;
    tx_valid = 0;
    modulation_sel = 0;  // QPSK
    #50;
    rst = 0;
    #20;
    
    // Send test pattern
    $display("Testing QPSK modulation...");
    modulation_sel = 0;
    tx_valid = 1;
    
    for (i = 0; i < 16; i = i + 1) begin
        tx_data = i[1:0];
        #10;
    end
    
    tx_valid = 0;
    #100;
    
    $display("Testing 16-QAM modulation...");
    modulation_sel = 1;
    tx_valid = 1;
    
    for (i = 0; i < 16; i = i + 1) begin
        tx_data = i[3:0];
        #10;
    end
    
    tx_valid = 0;
    #500;
    
    $display("=== Test Complete ===");
    $finish;
end

// Waveform dump
initial begin
    $dumpfile("system_tb.vcd");
    $dumpvars(0, system_tb);
end

endmodule