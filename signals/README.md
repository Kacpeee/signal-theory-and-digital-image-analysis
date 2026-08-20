# Module 1 — Signals

1D signal processing in MATLAB: from energy and convolution, through the
Fourier transform and filtering, to denoising, correlation and the STFT.

Run `setup_paths` from the repository root first, then execute the scripts
cell by cell (`Ctrl+Enter`).

## Labs

| # | File | What is done there |
|---|---|---|
| 01 | `lab01_signals_energy_and_convolution.m` | complex signal written with `1i`, mean value, discrete vs continuous energy (`/Fs` or not), convolution of real and complex vectors, self-convolution of a rectangle, convolution used as an averaging filter |
| 02 | `lab02_time_domain_filtering.m` | moving-average mask `ones(1,N)/N`, Gaussian mask `fspecial('gaussian',[1,N],N/8)`, high-pass mask `[1 0 -1]`, applied to real data and to a synthetic noisy harmonic |
| 03 | `lab03_fourier_transform.m` | `fft` + `fftshift`, amplitude (`abs`) and phase (`angle`) spectra of the four basic pulses, comparison with the analytical transform, DFT of short complex vectors |
| 04 | `lab04_frequency_domain_filtering.m` | ideal LP/BS filters vs continuous ones, Butterworth and Gaussian shapes, the full `fft → H(f) → ifft` cycle |
| 05 | `lab05_removing_periodic_components.m` | reading a period off the amplitude spectrum and killing it with a notch: 24 h cycle in air temperature, 12 month cycle in a passenger series |
| 06 | `lab06_denoising_and_l2_metric.m` | the core exercise of the course: spectral pre-filtering + `medfilt1` / `wiener2` / `sgolayfilt` / Gaussian convolution, scored with the L2 metric and a sweep over odd window lengths |
| 07 | `lab07_correlation_and_template_matching.m` | `xcorr` against rectangular, triangular, Gaussian and sawtooth templates, raising signals to a power to weight amplitude, inverse correlation for Gaussians |
| 08 | `lab08_stft_spectrogram.m` | sliding-window FFT, Hamming window, spectrogram of a guitar recording and of a linear chirp |
| — | `exam_prep_signals.m` | complete midterm-style problems: synthesise a signal and remove one component, denoise and report L2, find templates |

## Data

| File | Columns | Description |
|---|---|---|
| `2022_corr_01.txt` | 1 | 4901 samples, no time axis (sample index is used) |
| `2022_tsd_hrm1.txt` | 2 | clean signal, noisy signal — 2500 samples, `Fs = 200 Hz` |
| `2022_tsd_xcorr2.txt` | 2 | time, signal — `dt = 0.01 s`, contains four hidden templates |
| `2024_Gin_kor_1b.txt` | 2 | time, signal — `dt = 0.01 s`, rectangle / triangle / Gaussian to find |
| `2024_Gin_kor_1c.txt` | 1 | signal only, `Fs = 50 Hz`, sawtooth and Gaussian to find |
| `2024_Gin_szum_1a.txt` | 3 | time, clean signal, noisy signal — `dt = 0.005 s` |
| `2024_Gin_szum_1b.txt` | 3 | time, clean signal, noisy signal — `dt = 0.005 s` |
| `2024_Gin_szum_1c.txt` | 3 | time, clean signal, noisy signal — `dt = 0.0025 s` |
| `dem_201.txt` | 2 | clean signal, noisy signal — 2500 samples |
| `pasazer.txt` | 3 | year, month, number of passengers (69 months) |
| `temp_pow.txt` | 2 | time [s], air temperature [°C] — hourly samples |
| `testowe.dat` | 2 | time, signal — `dt = 0.002 s`, triangular template to find |
| `E-A-D.mp3` | — | guitar recording (E, A, D strings), `Fs = 44100 Hz`, used by the STFT lab |

The noise files always follow the same convention: **column 2 is the clean
reference, column 3 is the noisy signal to be recovered**.

## Things worth remembering from this module

* Continuous energy `sum(abs(x).^2)/Fs`, discrete energy `sum(abs(x).^2)`.
* Frequency axis after `fftshift`: `f = linspace(-Fs/2, Fs/2, length(t))`.
* Filtering cycle: `XT = fftshift(fft(x))` → `XT .* H(f)` → `real(ifft(ifftshift(...)))`.
* Butterworth band-stop: `1./(1+(W*f./(f.^2-f0^2)).^(2*n))`, keep the exponent even.
* Gaussian notch: `1 - exp(-(abs(f)-f0).^2/(2*sigma^2))`.
* Use odd smoothing windows; `sgolayfilt` needs a window longer than its order.
* Lag axis for `xcorr`: `tc = (-N+1:N-1)/Fs`.

More formulas: [../docs/matlab_cheatsheet.md](../docs/matlab_cheatsheet.md)
