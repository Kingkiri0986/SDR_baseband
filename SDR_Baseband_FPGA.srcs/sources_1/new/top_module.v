`timescale 1ns / 1ps

module sdr_baseband_top #(
    parameter DATA_WIDTH = 16,
    parameter CLK_FREQ = 100_000_000  // 100 MHz
)(
    input wire clk,
    input wire rst,
    
    // Input data interface
    input wire [3:0] tx_data,
    input wire tx_valid,
    input wire modulation_sel,  // 0=QPSK, 1=16QAM
    
    // Output DAC interface (to RF frontend)
    output wire signed [DATA_WIDTH-1:0] dac_i,
    output wire signed [DATA_WIDTH-1:0] dac_q,
    output wire dac_valid,
    
    // Input ADC interface (from RF frontend)
    input wire signed [DATA_WIDTH-1:0] adc_i,
    input wire signed [DATA_WIDTH-1:0] adc_q,
    input wire adc_valid,
    
    // FFT output for spectrum analysis
    output wire signed [DATA_WIDTH-1:0] fft_mag,
    output wire fft_valid,
    
    // Status LEDs
    output wire tx_active,
    output wire rx_active
);

// Internal signals
wire signed [DATA_WIDTH-1:0] mod_i, mod_q;
wire mod_valid;

wire signed [DATA_WIDTH-1:0] tx_filt_i, tx_filt_q;
wire tx_filt_valid;

wire signed [DATA_WIDTH-1:0] rx_filt_i, rx_filt_q;
wire rx_filt_valid;

// ========== TRANSMIT PATH ==========

// Modulator (QPSK or 16-QAM)
generate
    if (1) begin  // Dynamic switching can be added
        qpsk_modulator #(
            .DATA_WIDTH(DATA_WIDTH)
        ) qpsk_mod_inst (
            .clk(clk),
            .rst(rst),
            .data_in(tx_data[1:0]),
            .data_valid(tx_valid & ~modulation_sel),
            .i_out(mod_i),
            .q_out(mod_q),
            .data_out_valid(mod_valid)
        );
        
        qam16_modulator #(
            .DATA_WIDTH(DATA_WIDTH)
        ) qam16_mod_inst (
            .clk(clk),
            .rst(rst),
            .data_in(tx_data),
            .data_valid(tx_valid & modulation_sel),
            .i_out(mod_i),
            .q_out(mod_q),
            .data_out_valid(mod_valid)
        );
    end
endgenerate

// TX Pulse Shaping Filter (RRC)
fir_filter #(
    .DATA_WIDTH(DATA_WIDTH),
    .NUM_TAPS(51)
) tx_filter_i (
    .clk(clk),
    .rst(rst),
    .data_in(mod_i),
    .data_valid(mod_valid),
    .data_out(tx_filt_i),
    .data_out_valid(tx_filt_valid)
);

fir_filter #(
    .DATA_WIDTH(DATA_WIDTH),
    .NUM_TAPS(51)
) tx_filter_q (
    .clk(clk),
    .rst(rst),
    .data_in(mod_q),
    .data_valid(mod_valid),
    .data_out(tx_filt_q),
    .data_out_valid()
);

// Connect to DAC
assign dac_i = tx_filt_i;
assign dac_q = tx_filt_q;
assign dac_valid = tx_filt_valid;

// ========== RECEIVE PATH ==========

// RX Matched Filter (RRC)
fir_filter #(
    .DATA_WIDTH(DATA_WIDTH),
    .NUM_TAPS(51)
) rx_filter_i (
    .clk(clk),
    .rst(rst),
    .data_in(adc_i),
    .data_valid(adc_valid),
    .data_out(rx_filt_i),
    .data_out_valid(rx_filt_valid)
);

fir_filter #(
    .DATA_WIDTH(DATA_WIDTH),
    .NUM_TAPS(51)
) rx_filter_q (
    .clk(clk),
    .rst(rst),
    .data_in(adc_q),
    .data_valid(adc_valid),
    .data_out(rx_filt_q),
    .data_out_valid()
);

// FFT for spectrum analysis
wire signed [DATA_WIDTH-1:0] fft_re, fft_im;
wire fft_out_valid;

fft_wrapper #(
    .DATA_WIDTH(DATA_WIDTH),
    .FFT_SIZE(1024)
) fft_inst (
    .clk(clk),
    .rst(rst),
    .data_re(rx_filt_i),
    .data_im(rx_filt_q),
    .data_valid(rx_filt_valid),
    .last(1'b0),  // Add frame control logic
    .fft_re(fft_re),
    .fft_im(fft_im),
    .fft_valid(fft_out_valid),
    .fft_last()
);

// Compute magnitude for display
wire signed [31:0] mag_sq;
assign mag_sq = (fft_re * fft_re) + (fft_im * fft_im);
// Simplified magnitude (take upper bits)
assign fft_mag = mag_sq[31:16];
assign fft_valid = fft_out_valid;

// Status indicators
assign tx_active = tx_valid;
assign rx_active = adc_valid;

endmodule