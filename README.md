# SDR Baseband FPGA

A high-performance Software Defined Radio (SDR) baseband processing implementation for FPGA platforms, providing flexible digital signal processing capabilities for wireless communication systems.

## Overview

This project implements digital baseband processing functions commonly required in SDR systems, including modulation/demodulation, filtering, decimation/interpolation, and signal conditioning. The design is optimized for FPGA deployment with parameterizable architectures to support various communication standards.

## Features

- **Multiple Modulation Schemes**: BPSK, QPSK, 8PSK, 16QAM, 64QAM
- **Digital Filtering**: Configurable FIR/IIR filters with programmable coefficients
- **Sample Rate Conversion**: Multi-stage decimation and interpolation filters
- **AGC (Automatic Gain Control)**: Digital AGC with adjustable attack/decay times
- **Carrier Recovery**: Costas loop for carrier frequency and phase synchronization
- **Timing Recovery**: Gardner or early-late gate timing recovery
- **Channel Equalization**: Adaptive equalizer for multipath compensation
- **Interface Options**: AXI-Stream, Avalon-ST, or custom parallel interfaces

## Architecture

```
ADC → DDC → Channel Filter → AGC → Demodulator → Decoder → Output
                                      ↑
                                  Carrier/Timing
                                    Recovery
```

The architecture follows a standard SDR receiver chain with modular components that can be enabled or bypassed based on application requirements.

## Hardware Requirements

- **FPGA Platform**: Xilinx 7-Series, UltraScale/+, or Intel Cyclone V/10 and above
- **Minimum Resources**: 
  - Logic Cells: ~50K
  - Block RAM: 2-4 Mb
  - DSP Slices: 20-50 (depending on configuration)
- **Clock Frequency**: Up to 250 MHz for baseband processing
- **ADC/DAC Interface**: Compatible with common high-speed converters

## Getting Started

### Prerequisites

- Xilinx Vivado 2020.2 or later (for Xilinx FPGAs)
- Intel Quartus Prime 20.1 or later (for Intel FPGAs)
- ModelSim/QuestaSim for simulation (optional)
- Python 3.8+ with NumPy/SciPy for coefficient generation

### Installation

1. Clone the repository:
```bash
git clone https://github.com/yourusername/sdr_baseband.git
cd sdr_baseband
```

2. Generate filter coefficients (optional):
```bash
cd scripts
python generate_filters.py --config ../config/filter_config.yaml
```

3. Open the project in your preferred FPGA toolchain:
   - For Vivado: Open `vivado/sdr_baseband.xpr`
   - For Quartus: Open `quartus/sdr_baseband.qpf`

### Simulation

Run testbenches to verify functionality:

```bash
cd sim
./run_testbench.sh modulator_tb
./run_testbench.sh demodulator_tb
./run_testbench.sh full_chain_tb
```

### Synthesis and Implementation

1. Configure parameters in `rtl/sdr_baseband_pkg.vhd` or `config.vh`
2. Run synthesis and implementation through your toolchain
3. Generate bitstream
4. Program the FPGA

## Configuration

Key parameters can be adjusted in the configuration file:

- `SAMPLE_RATE`: Input sample rate (Hz)
- `BANDWIDTH`: Channel bandwidth (Hz)
- `MODULATION`: Modulation scheme
- `FILTER_TAPS`: Number of filter taps
- `DATA_WIDTH`: Bit width for signal path (typically 12-16 bits)
- `AGC_ENABLE`: Enable/disable AGC
- `EQUALIZER_TAPS`: Number of equalizer taps

## Directory Structure

```
sdr_baseband/
├── rtl/                    # RTL source files
│   ├── modulator/         # Modulation modules
│   ├── demodulator/       # Demodulation modules
│   ├── filters/           # Digital filter implementations
│   ├── sync/              # Synchronization blocks
│   └── top/               # Top-level designs
├── sim/                    # Testbenches and simulation files
├── constraints/            # Timing and pin constraints
├── scripts/                # Build and utility scripts
├── docs/                   # Documentation
└── config/                 # Configuration files
```

## Performance

Typical resource utilization on Xilinx Zynq-7000 (XC7Z020):

| Module | LUTs | FFs | BRAM | DSPs |
|--------|------|-----|------|------|
| RX Chain | 12,450 | 8,230 | 18 | 32 |
| TX Chain | 8,120 | 5,890 | 12 | 24 |
| Full Duplex | 22,340 | 15,680 | 32 | 58 |

Maximum clock frequency: 200-250 MHz (speed grade -2)

## Testing

The project includes comprehensive testbenches covering:

- Individual module functionality
- End-to-end signal chain verification
- Bit error rate (BER) testing
- AWGN channel simulation
- Multipath fading scenarios

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/new-feature`)
3. Commit your changes (`git commit -am 'Add new feature'`)
4. Push to the branch (`git push origin feature/new-feature`)
5. Create a Pull Request

Please ensure all code follows the project coding standards and includes appropriate testbenches.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- Based on standard SDR architectures from GNU Radio and USRP
- Filter design tools adapted from SciPy signal processing library
- Synchronization algorithms from academic literature (see docs/references.md)

## Contact

- **Author**: Kingkiri0986
- **Email**: paramtap0809@gmail.com
- **Project Link**: https://github.com/Kingkiri0986/sdr_baseband

## References

1. Rice, M. "Digital Communications: A Discrete-Time Approach"
2. Lyons, R. "Understanding Digital Signal Processing"
3. GNU Radio project documentation
4. Ettus Research USRP documentation