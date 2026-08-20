# Signal Theory and Digital Image Analysis

MATLAB coursework from the *Signal Theory and Digital Image Analysis* class
(academic year 2025/2026). Two modules — **1D signals** and **2D images** —
plus a final project that measures the mineral content of a rock thin section
from microscope photographs.

Everything here was written during the labs and while preparing for the
midterms. The scripts are kept as they were solved in class; only the comments
and file names were translated from Polish to English, and the material was
grouped by topic instead of by the date it was written.

```
Language:  MATLAB
Toolboxes: Signal Processing Toolbox, Image Processing Toolbox
```

---

## Quick start

```matlab
% from the repository root
>> setup_paths     % adds all folders (including the data folders) to the path
>> edit signals/lab06_denoising_and_l2_metric.m
```

Every script is written as a set of `%%` cells — run them one by one with
`Ctrl+Enter` in the MATLAB editor rather than pressing *Run*. Data files are
loaded by bare name (`load('temp_pow.txt')`, `imread('monety.jpg')`), which is
why `setup_paths` has to run first.

---

## Repository map

| Path | Contents |
|---|---|
| [`signals/`](signals/) | 8 labs + exam preparation, 1D signal processing |
| [`signals/data/`](signals/data/) | measurement series (`.txt`, `.dat`) and one audio file |
| [`images/`](images/) | 7 labs, 2D image analysis |
| [`images/data/`](images/data/) | shape and coin photographs used by the labs |
| [`project-thin-section/`](project-thin-section/) | final project: mineral content of a thin section |
| [`docs/`](docs/) | formula cheat sheet and the map of the original files |

---

## Module 1 — Signals

| # | File | Topic |
|---|---|---|
| 01 | [lab01_signals_energy_and_convolution.m](signals/lab01_signals_energy_and_convolution.m) | complex signals, mean value, discrete vs continuous energy, convolution |
| 02 | [lab02_time_domain_filtering.m](signals/lab02_time_domain_filtering.m) | moving average, Gaussian mask, high-pass mask |
| 03 | [lab03_fourier_transform.m](signals/lab03_fourier_transform.m) | DFT of rectangle / triangle / Gaussian / harmonic, amplitude and phase spectra, the `sinc` scaling trap |
| 04 | [lab04_frequency_domain_filtering.m](signals/lab04_frequency_domain_filtering.m) | ideal vs continuous filters, Butterworth and Gaussian LP/BS |
| 05 | [lab05_removing_periodic_components.m](signals/lab05_removing_periodic_components.m) | removing the daily cycle from air temperature and the annual cycle from a passenger series |
| 06 | [lab06_denoising_and_l2_metric.m](signals/lab06_denoising_and_l2_metric.m) | denoising scored with L2: `medfilt1`, `wiener2`, `sgolayfilt`, Gaussian convolution, window sweep |
| 07 | [lab07_correlation_and_template_matching.m](signals/lab07_correlation_and_template_matching.m) | `xcorr`, locating rectangular / triangular / Gaussian / sawtooth templates |
| 08 | [lab08_stft_spectrogram.m](signals/lab08_stft_spectrogram.m) | short-time Fourier transform, spectrogram of a guitar recording and of a chirp |
| — | [exam_prep_signals.m](signals/exam_prep_signals.m) | full midterm-style problems solved end to end |

Details and the data description: [signals/README.md](signals/README.md)

## Module 2 — Images

| # | File | Topic |
|---|---|---|
| 01 | [lab01_color_models_and_transforms.m](images/lab01_color_models_and_transforms.m) | colour quantisation, rotation, affine and projective transforms |
| 02 | [lab02_linear_and_nonlinear_filtering.m](images/lab02_linear_and_nonlinear_filtering.m) | averaging / Gaussian / median / Wiener, border handling, Sobel, Laplacian, Canny, `stdfilt`, `entropyfilt` |
| 03 | [lab03_morphology_basics.m](images/lab03_morphology_basics.m) | structuring elements, erosion, dilation, opening, closing, morphological gradient |
| 04 | [lab04_morphology_reconstruction_and_skeletons.m](images/lab04_morphology_reconstruction_and_skeletons.m) | geodesic distance, reconstruction, hole filling, top-hat, skeletonisation, hit-or-miss |
| 05 | [lab05_perimeter_estimators.m](images/lab05_perimeter_estimators.m) | how accurately Canny / Sobel / Prewitt / LoG / morphological gradient measure a known perimeter |
| 06 | [lab06_shape_classification.m](images/lab06_shape_classification.m) | `bwlabel` + `regionprops`, separating stars, ellipses, triangles and rectangles by shape descriptors |
| 07 | [lab07_coin_detection_and_counting.m](images/lab07_coin_detection_and_counting.m) | splitting touching coins with a watershed, classifying denominations by area, counting them |

Details and the data description: [images/README.md](images/README.md)

## Final project — thin-section analysis

[`project-thin-section/`](project-thin-section/) separates **glauconite** from
**quartz** on photographs of a rock thin section taken in plane-polarised light
and under crossed polarisers, and reports the area of each mineral in mm²
using the scale bar of the 20× objective.

![Classification result](project-thin-section/results/classification_result.jpg)

---

## Branches

`main` holds the complete, organised material. The module branches mark the
state of the repository as each part of the course was finished, so the work
can be browsed one block at a time:

| Branch | What it contains |
|---|---|
| `main` | everything |
| `labs/signals` | scaffold + the whole signals module |
| `labs/images` | the above + the whole images module |
| `project/thin-section` | the above + the final project |

The commit history on `main` follows the course lab by lab
(`git log --oneline`).

---

## Requirements

MATLAB with the **Signal Processing Toolbox** and the **Image Processing
Toolbox**. The newest functions used are `fitgeotform2d` (R2022b and later) in
the first image lab, and the `Circularity` / `MaxFeretDiameter` properties of
`regionprops` (R2019a and later), which the shape and coin labs rely on.

## Notes

* All the MATLAB code here is my own coursework, written during the labs and
  while preparing for the midterms.
* The scripts are exercise solutions, not a library: they are meant to be read
  and re-run cell by cell, and several of them keep alternative attempts and
  commented-out variants, because that is how the problems were solved.
* Comments were translated from Polish; the MATLAB code itself is unchanged
  apart from plot labels and printed messages, which are now in English.
* [docs/original_files.md](docs/original_files.md) maps every file in this
  repository back to the original working file it came from.
* [docs/matlab_cheatsheet.md](docs/matlab_cheatsheet.md) collects the formulas
  and recipes used across both modules (filter shapes, the L2 metric, the
  correlation trick, the watershed recipe, shape descriptors).
* `labirynt1.png` / `labirynt2.png`, used in the skeletonisation section, were
  handed out during the class and are not redistributed here. The remaining
  built-in images (`cameraman.tif`, `circles.png`, `blobs.png`, `rice.png`,
  `onion.png`) ship with MATLAB.
