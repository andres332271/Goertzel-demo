# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a demonstration of the Goertzel algorithm implemented in GNU Octave. The Goertzel algorithm is an efficient method for detecting the amplitude and phase of a specific frequency component in a discrete signal, using a second-order IIR filter.

## Running the Demo

```bash
octave goertzel_demo.m
```

## Required Octave Packages

The project requires the following Octave packages:
- `signal` - Signal processing functions
- `control` - Control system analysis (for pole-zero diagrams)

Install them with:
```bash
octave --eval "pkg install -forge control signal"
```

Load them in scripts with:
```octave
pkg load signal;
pkg load control;
```

## Architecture

### Main Script: goertzel_demo.m

The script is organized into the following sections:

1. **Configurable Parameters** (lines 13-22)
   - Signal parameters:
     - `target_freq`: Frequency to detect with Goertzel algorithm (Hz)
     - `signal_amplitude`: Amplitude of the generated sinusoidal signal
     - `signal_phase`: Phase of the signal in radians
     - `noise_std`: Standard deviation of Gaussian noise added to signal
   - Sampling control parameters:
     - `num_periods`: Number of complete periods of the target frequency to sample
     - `samples_per_period`: Number of samples per period (determines resolution)

2. **Derived Parameters** (lines 24-27)
   - `N = num_periods × samples_per_period`: Total number of samples
   - `fs = samples_per_period × target_freq`: Sampling frequency (Hz)
   - `duration = num_periods / target_freq`: Signal duration (seconds)

3. **Signal Generation** (lines 29-38)
   - Generates clean sinusoidal signal with specified amplitude, phase, and frequency
   - Adds Gaussian noise with configurable standard deviation

4. **Goertzel Algorithm Implementation** (lines 52-71)
   - Implements the IIR filter: `s[n] = x[n] + 2*cos(ω)*s[n-1] - s[n-2]`
   - Computes DFT bin at target frequency using final filter states
   - Calculates amplitude and phase from real and imaginary components
   - Filter coefficients: `b = [1]`, `a = [1, -coeff, 1]` where `coeff = 2*cos(2πk/N)`

5. **Frequency Response Analysis** (lines 86-88)
   - Computes frequency response of the IIR filter using `freqz()`
   - Used for visualization of filter characteristics

6. **Visualization** (3 separate figures)
   - **Figure 1**: Time domain signals (2 subplots)
     - Input signal (clean vs noisy)
     - Intermediate filter states s[n]
   - **Figure 2**: Frequency analysis (3 subplots with logarithmic frequency scale)
     - Frequency spectrum (FFT) with Goertzel detection point
     - Magnitude response of IIR filter (Bode plot)
     - Phase response of IIR filter (Bode plot)
   - **Figure 3**: Pole-zero diagram (standalone)

## Key Algorithm Details

### Goertzel Filter Equation

The Goertzel algorithm implements a resonator tuned to a specific frequency:

```
s[n] = x[n] + 2*cos(ω)*s[n-1] - s[n-2]
```

Where:
- `ω = 2πk/N` (normalized angular frequency)
- `k = round(f_target * N / f_s)` (DFT bin index)
- `N` = number of samples

### Final Computation

After processing all N samples:
```
real = s[N-1] - s[N-2] * cos(ω)
imag = s[N-2] * sin(ω)
amplitude = (2/N) * sqrt(real² + imag²)
phase = atan2(imag, real)
```

## Modifying Parameters

To change signal characteristics and sampling, edit the parameters section in `goertzel_demo.m`:

```octave
% Signal parameters
target_freq = 100;          % Detection frequency (Hz)
signal_amplitude = 2.5;     % Signal amplitude
signal_phase = pi/4;        % Signal phase (radians)
noise_std = 0.3;            % Noise level (std deviation)

% Sampling control parameters
num_periods = 100;          % Number of periods to sample (affects duration)
samples_per_period = 10;    % Samples per period (affects resolution and fs)
```

**Key relationships:**
- Increasing `num_periods` → longer signal duration, more data
- Increasing `samples_per_period` → higher sampling frequency, better resolution
- Total samples: `N = num_periods × samples_per_period`
- Sampling frequency: `fs = samples_per_period × target_freq`

## Expected Outputs

The script prints:
- Generated signal parameters (amplitude, phase, frequency)
- Sampling parameters (num_periods, samples_per_period, N, fs, duration, SNR)
- Detected amplitude and phase with error percentages
- Comparison with FFT results for validation

The script generates 3 separate figure windows:
- **Figure 1**: Time domain analysis (2 plots)
- **Figure 2**: Frequency domain analysis with logarithmic scale (3 plots)
- **Figure 3**: Pole-zero diagram (1 plot)

## Implementation Notes

- The Goertzel algorithm is computationally more efficient than FFT when detecting a single frequency
- The IIR filter has poles on the unit circle at ±ω, creating a resonance at the target frequency
- Amplitude scaling factor `(2/N)` normalizes the result to match the actual signal amplitude
- The algorithm works best when `k = f_target * N / f_s` is an integer (frequency bin alignment)
