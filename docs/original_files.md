# Map of the original working files

The repository was assembled from three working folders kept during the course:
`Signal/`, `Obraz/` and `Dwroniks_projexc/28/`. Nothing was rewritten — the
scripts were grouped by topic, renamed, and their Polish comments translated.
This page says where every piece ended up, so any file can be traced back.

## Signals

| Original file | Where it is now |
|---|---|
| `zajecia_1.m` | `signals/lab01_signals_energy_and_convolution.m` |
| `Zajecia_2_filtracja_czestotliwosciowa.m` | mostly repeated `zajecia_1.m`; its unique three-component filtering exercise is the last cell of `signals/lab02_time_domain_filtering.m` |
| `Filtracja_w_domenie_czasu.m` | `signals/lab02_time_domain_filtering.m` (tasks 1–3) |
| `Zadania_matlab_transformata.m` | `signals/lab03_fourier_transform.m` (cells 1–4) |
| `Cwiczenia_6.m` | `signals/lab03_fourier_transform.m` (cells 5–6) + all of `signals/lab04_frequency_domain_filtering.m` |
| `Cwiczenia_korelacje_fitracje_wzorce.m` | `signals/lab07_...` (cell 1) + the short DFT block in `signals/lab03_...` (cell 6) |
| `Zajecia_7.m` | `signals/lab05_removing_periodic_components.m` + `signals/lab06_...` (cells C and D) |
| `untitled.m` | byte-identical copy of `Zajecia_7.m` — not carried over |
| `Dwornik_ogranie_co_sie_dzieje.m` | copy of `Zajecia_7.m` differing in two filter lines — not carried over |
| `odszuamniae_ostanie_podjescie.m` | `signals/lab06_...` (cell "C-variant") |
| `lol.m` | `signals/lab06_...` (cell "D-variant") + `signals/lab07_...` (cell 5) |
| `trzy_dziewiec.m` | `signals/lab06_...` (cell E) |
| `Kolreacje_Transforamta.m` | `signals/lab07_...` (cells 3–4) + `signals/lab03_...` (cell 7) |
| `Zadania_cwiczenia_finallballs.m` | `signals/lab06_...` (cells A–B), `signals/lab07_...` (cells 2 and 6), `signals/exam_prep_signals.m` (tasks 1b and 6) |
| `Sygnaly_8_STFT.m` | `signals/lab08_stft_spectrogram.m` (cells 1–2) |
| `zajecia_8_cwiczenia_szybka_transforamta.m` | `signals/lab08_stft_spectrogram.m` (cell 3; its first half repeated `Sygnaly_8_STFT.m`) |
| `Zadania_Kolokwium_sygnalu.m` | `signals/exam_prep_signals.m` (tasks 1, 2, 4) |
| `OSTATECZNE_CWICZENIA_PRZED_KOLOWKIUM.m` | `signals/exam_prep_signals.m` (tasks 1b, 3, 5) |
| `Cwiczenia_8.m` | empty file — dropped |
| `*.asv` | MATLAB autosaves — dropped |
| `*.txt`, `testowe.dat`, `E-A-D.mp3` | `signals/data/` (unchanged) |

## Images

| Original file | Where it is now |
|---|---|
| `obrazy01.m` | `images/lab01_color_models_and_transforms.m` (cells 1–2) |
| `obras02.m` | `images/lab01_...` (cell 3), all of `images/lab02_linear_and_nonlinear_filtering.m`, `images/lab03_morphology_basics.m` (cells 1–4) |
| `obraz03.m` | `images/lab03_morphology_basics.m` (cell 5) + all of `images/lab04_morphology_reconstruction_and_skeletons.m` |
| `obwody_przyklady.m` | `images/lab05_perimeter_estimators.m` (cell 1) |
| `obwody.m` | earlier, shorter version of the same exercise — not carried over separately |
| `obowody_ostatek.m` | `images/lab05_perimeter_estimators.m` (cell 2) |
| `ksztalty.m` | `images/lab06_shape_classification.m` (cell 1) |
| `ksztaltyy.m` | `images/lab06_shape_classification.m` (cell 2) |
| `Nauka_japierdole.m` | `images/lab06_shape_classification.m` (cell 3) |
| `obrazy_kolos_final.m` | `images/lab06_shape_classification.m` (cell 4) |
| `monety_nauka.m` | `images/lab07_coin_detection_and_counting.m` (cells 1–1b) |
| `monetki_v2.m` | `images/lab07_...` (cell 2) |
| `monety_finall.m` | `images/lab07_...` (cell 3) |
| `monety_przed_kolos.m` | `images/lab07_...` (cell 4) |
| `obraz04.m` | empty file — dropped |
| `projekt_Kacper_Pilecki.pdf` | `project-thin-section/results/project_report_pl.pdf` |
| `monety.png`, `thumbnail.jpg` | not referenced by any script (and 14 MB in one case) — not carried over |
| shape and coin images | `images/data/` (unchanged) |

## Project

| Original file | Where it is now |
|---|---|
| `Dwroniks_projexc/28/projekt_Kacper_Pilecki.m` | `project-thin-section/thin_section_mineral_analysis.m` |
| `1n_00.jpg`, `xn_00/30/60/90.jpg`, `skala_20x.jpg` | `project-thin-section/data/` |
| `wynik.jpg`, `wynik.fig` | `project-thin-section/results/classification_result.jpg` / `.fig` |
| `New Text Document.txt` | accidental keyboard input — dropped |

## What changed inside the scripts

* Comments, cell titles, plot labels (`xlabel`, `title`) and printed messages
  were translated to English; variable names were left as they were written.
* Duplicated blocks that appeared in several files were kept once.
* Two deliberate syntax errors used to stop a script mid-run (`asd` lines in
  `monety_finall.m`) were replaced by a comment, and one unfinished statement
  (`gauss = ` in `OSTATECZNE_CWICZENIA_PRZED_KOLOWKIUM.m`) is now a commented
  hint instead of a parse error.
* Known quirks that were **not** silenced: `L2(x,y,'same')` in one sweep loop,
  and the forward reference to `kwarc_maska` in the project — both are flagged
  in place with a comment.
