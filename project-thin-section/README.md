# Final project — mineral content of a thin section

Measuring how much **glauconite** and **quartz** a rock thin section contains,
directly from microscope photographs, using the image-analysis techniques from
Module 2.

![Classification result](results/classification_result.jpg)

## Input data

Photographs of the same field of view taken with a 20× objective:

| File | Description |
|---|---|
| `data/1n_00.jpg` | plane-polarised light (1N) — glauconite is clearly green here |
| `data/xn_00.jpg` | crossed polarisers (XN), stage at 0° — quartz shows its interference colours |
| `data/xn_30.jpg`, `data/xn_60.jpg`, `data/xn_90.jpg` | the same field with the stage rotated by 30°, 60° and 90°, which changes the extinction of the grains |
| `data/skala_20x.jpg` | the scale bar of the 20× objective, used to calibrate the pixel size |

## Method

1. **Scale** — the 500 µm bar spans 1865 px, so one pixel is
   `500/1865 ≈ 0.268 µm` and one pixel covers `≈ 0.0719 µm²`.
2. **Glauconite** — thresholded on the 1N photograph, where the green channel
   dominates both other channels (`G > R`, `G > B`, plus a limit on brightness);
   the mask is completed with a second threshold on the XN photograph.
3. **Quartz** — thresholded on the XN photograph as bright and nearly neutral
   in colour (`|R − B|` small), then extended with several correction masks
   for the darker and the very bright grains.
4. **Cleaning** — `bwareaopen` removes noise blobs, `imfill(...,'holes')`
   closes the interiors of the grains, and every new class is subtracted from
   the ones already assigned (`& ~glaukonit`, `& ~kwarc`, ...).
5. **Result** — the two masks are painted into one RGB image
   (green = glauconite, white = quartz) and the pixel counts are converted to
   an area in mm².

```matlab
area_g = sum(glaukonit_final(:)) * px_area / 1e6;   % um^2 -> mm^2
area_k = sum(kwarc_final(:))     * px_area / 1e6;
```

## Files

| Path | Description |
|---|---|
| `thin_section_mineral_analysis.m` | the complete analysis, five cells |
| `results/classification_result.jpg` | the final classification image |
| `results/classification_result.fig` | the same result as a MATLAB figure |
| `results/project_report_pl.pdf` | the report handed in for the project (in Polish) |

## Known issue

`kwarc_dodatek` and `czarny_next` subtract `kwarc_maska`, which the script
builds a few lines further down. Run the analysis cell twice, or move the
`kwarc_maska` block above them, if MATLAB reports an undefined variable on the
first run. The masks were tuned interactively, in the order they were added,
and the file keeps that order.
