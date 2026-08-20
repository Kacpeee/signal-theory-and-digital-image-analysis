# Module 2 — Images

2D image analysis in MATLAB: filtering, mathematical morphology, contour
measurement, shape classification and object counting.

Run `setup_paths` from the repository root first, then execute the scripts
cell by cell (`Ctrl+Enter`).

## Labs

| # | File | What is done there |
|---|---|---|
| 01 | `lab01_color_models_and_transforms.m` | `rgb2ind`/`ind2rgb` colour quantisation, `imrotate` with interpolation, affine and projective matrices with `imwarp`, fitting a transform to control points (`cpselect` + `fitgeotform2d`) |
| 02 | `lab02_linear_and_nonlinear_filtering.m` | averaging and Gaussian blur, `medfilt2`, `wiener2`, manual border padding with `padarray`, gradient and Sobel masks, Laplacian edge/sharpen masks, `edge` with Canny and Sobel, `stdfilt` and `entropyfilt` |
| 03 | `lab03_morphology_basics.m` | structuring elements (`strel` disk / line / square), erosion, dilation, the "how many small dilations equal one big one" puzzle, opening and closing, four ways of building a morphological gradient |
| 04 | `lab04_morphology_reconstruction_and_skeletons.m` | geodesic distance by iterated masked dilation, reconstruction from the image border (a hand-written `imclearborder`), `imfill(...,'holes')`, `imtophat` on uneven background (rice grains), skeletonisation with `bwmorph`, hit-or-miss with `bwhitmiss` |
| 05 | `lab05_perimeter_estimators.m` | discs and squares of known size; the perimeter measured with `bwperim`, Canny, Sobel, Prewitt, LoG and the morphological gradient is compared with `2*pi*r` and `4*a` |
| 06 | `lab06_shape_classification.m` | binary mask from an RGB condition, `bwlabel` + `regionprops`, selecting shapes by Circularity / Solidity / Extent / MaxFeretDiameter and by an ellipse-area test, results drawn with `imoverlay` |
| 07 | `lab07_coin_detection_and_counting.m` | separating touching coins with `bwdist` + `watershed`, classifying denominations by Area and Circularity, counting them and drawing the contours in three colours |

## Data

| File | Description |
|---|---|
| `2023_shape_04.png` | coloured geometric figures on a white background |
| `shape_14.png` | figures on a grey background (`R = G = B`), stars and ellipses to extract |
| `shape_zuz.jpg` | photograph of figures, needs `medfilt2` because of the JPEG artefacts |
| `2024_Gin_shape_03.png` | exam set: stars, triangles and rectangles on a beige background |
| `shape_w.png` | extra shape sample, kept as spare practice material |
| `2024_Gin_monety_01.png` | coins: 1, 5 and 10 grosz |
| `2024_Gin_monety_02.png` | coins: 2, 20 and 50 grosz (plus a screw among them) |
| `2024_Gin_monety_03.png` | coins: 1, 5 and 50 grosz |
| `monety.jpg` | photograph of coins, used as the exam rehearsal |

`cameraman.tif`, `circles.png`, `blobs.png`, `rice.png` and `onion.png` come
with MATLAB. `labirynt1.png` / `labirynt2.png` were handed out in class and are
not redistributed here, so the skeletonisation cell needs those two files to be
supplied before it runs.

## Things worth remembering from this module

* Build the mask from the **background** colour, then negate it — the
  background is almost always easier to describe than the objects.
* Cleaning order that worked: `bwareaopen` → `medfilt2` → `imopen`/`imclose`
  → `imfill(...,'holes')`.
* Touching objects: erode hard, `bwdist`, `watershed`, then `(L>0) & bin`.
* Read thresholds from real objects: collect a few of them
  (`gw = [pp(12), pp(21), pp(5)]`) and inspect their descriptors, or sort all
  the areas with `sort([pp.Area],'descend')`.
* Shape descriptors: Circularity ≈ 1 for circles, Extent ≈ 1 for rectangles,
  ≈ 0.5 for triangles, low Solidity for stars.
* Show the result as contours: `bwperim` → `imdilate` → `imoverlay`.

More formulas: [../docs/matlab_cheatsheet.md](../docs/matlab_cheatsheet.md)
