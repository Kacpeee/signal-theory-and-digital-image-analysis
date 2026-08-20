# MATLAB cheat sheet — signals & images

Everything that had to be remembered for the labs and the midterms, collected
in one place. `Fs` is the sampling rate, `N = length(x)`, `f` is the shifted
frequency axis.

---

## 1. Signals — basics

```matlab
t  = 0 : 1/Fs : T;                 % time axis
x  = (sin(2*t) + 1i*cos(2*t));     % complex signal: 1i, 2i, ...
plot(t, real(x), 'r', t, imag(x), 'b');   % never plot a complex vector directly

mean(x)                  % mean value
sum(abs(x).^2)           % DISCRETE energy
sum(abs(x).^2)/Fs        % CONTINUOUS energy  (divide by Fs)
```

Building blocks of a synthetic signal:

| Component | Formula |
|---|---|
| rectangle, centre `t0`, width `w` | `A*(abs(t-t0) < w/2)` |
| triangle, centre `t0`, half-width `s` | `A*(1-abs(t-t0)/s) .* (abs(t-t0)<s)` |
| Gaussian, centre `t0`, sigma `s` | `A*exp(-(t-t0).^2/(2*s^2))` |
| harmonic, frequency `f0` | `A*sin(2*pi*f0*t)` |
| growing amplitude | `z = linspace(0.7,1.0,N); z.*sin(2*pi*f0*t)` |
| linear chirp from `f1` | `sin(2*pi*(f1 - a/2).*t)` — **the slope is halved** |
| Gaussian noise / uniform noise | `randn(size(t))` / `rand(size(t))` |
| single spikes | `A*(rand(size(t)) < 0.05)` |

---

## 2. Convolution and time-domain filters

```matlab
conv(x, y)                      % full convolution
conv(x, y, 'same')              % central part, same length as x

y = ones(1,N)/N;                        % moving average (low-pass)
y = fspecial('gaussian', [1,N], N/8);   % Gaussian mask, sigma = N/8 (N/10 ... N/2)
y = [1 0 -1];                           % high-pass / differentiator
```

Non-linear smoothing (all of them like **odd** windows):

```matlab
medfilt1(x, okno)          % median - kills spikes, keeps edges
wiener2(x, [1 okno])       % adaptive Wiener
sgolayfilt(x, order, okno) % Savitzky-Golay, okno > order (use okno+4)
```

---

## 3. Fourier transform

```matlab
XT = fftshift(fft(x));
WA = abs(XT);                              % amplitude spectrum
WF = angle(XT);                            % phase spectrum
f  = linspace(-Fs/2, Fs/2, length(x));     % axis AFTER the shift

x  = real(ifft(ifftshift(XT)));            % the way back
```

* Rectangle ↔ `sinc`; triangle ↔ `sinc²`; Gaussian ↔ Gaussian.
* MATLAB defines `sinc(x) = sin(pi*x)/(pi*x)`, so a triangle of width 2 gives
  `8*sinc(2*f).^2`, **not** `8*sinc(f).^2`.
* To compare an analytical curve with `abs(fft(...))`, multiply it by `Fs`.
* Subtract the mean before the FFT (`x - mean(x)`) and add it back afterwards,
  otherwise the zero-frequency peak dominates the plot.

---

## 4. Frequency-domain filters

| Filter | Formula |
|---|---|
| ideal low-pass | `1.0*(abs(f) <= f0)` |
| ideal band-stop | `1.0*(abs(f) <= f0 \| abs(f) > fn)` |
| Butterworth low-pass | `1./(1+(f/f0).^(2*n))` |
| Butterworth band-stop | `1./(1+(W*f./(f.^2-f0^2)).^(2*n))` |
| Gaussian low-pass | `exp(-f.^2/(2*sigma^2))` |
| Gaussian notch (band-stop) | `1 - exp(-(abs(f)-f0).^2/(2*sigma^2))` |
| two notches at once | `BS = min(BS1, BS2)` |

Relations: `LP + HP = 1`, `BP + BS = 1`. Keep the Butterworth exponent even.
Apply as `xn = real(ifft(ifftshift(H .* XT)))` and plot the filter scaled to
the spectrum, e.g. `plot(f, WA/max(WA), 'g', f, H, 'r')`.

---

## 5. Denoising scored with L2

```matlab
L2 = @(x,y,N)(sqrt((1/N)*sum((x-y).^2)));   % the scaling constant varied per task

min_oc = Inf;
for okno = 3:2:201
    y = conv(xs, fspecial('gaussian',[1,okno],okno/6), 'same');
    oc = L2(x,y,N);  if oc < min_oc, min_oc = oc; disp(okno); end
    y = medfilt1(xs, okno);        % ... and the same check for
    y = wiener2(xs, [1,okno]);     % wiener2 and
    y = sgolayfilt(xs, 5, okno+4); % sgolayfilt
end
```

Order of work: **spectrum → notch/low-pass → time-domain smoothing → sweep**.
What gets handed in is one filtered vector, e.g. `y = sgolayfilt(xs,3,49)`,
not the search loop.

---

## 6. Correlation / template matching

```matlab
tc = (-N+1 : N-1)/Fs;                 % lag axis
xc = xcorr(x, wzor);                  % plain correlation
nr = find(xc >= 0.999999*max(xc), 3, 'first');
tc(nr)                                % position of the template
```

* Raise both vectors to a power (`x.^2`, `x.^4`, `x.^8`) to make the match
  sensitive to amplitude; take a root to hunt for a *smaller* amplitude.
* Gaussian templates: add the inverse correlation
  `xcorr(A-x, A-wzor)` so that height and width also count.
* A template defined symmetrically around zero needs its half-length added to
  the position: `tc(nr) + 4*sigma`.

---

## 7. STFT / spectrogram

```matlab
okno = 512;  krok = 1;  okienko = hamming(okno)';
ile  = floor((length(t)-okno)/krok);
A    = zeros(okno/2, ile);
for k = 1:ile
    st  = 1 + (k-1)*krok;
    WAA = abs(fft(x(st:st+okno-1) .* okienko));
    A(:,k) = WAA(1:okno/2);
end
ff = linspace(0, Fs/2, okno/2);
tt = (0:ile-1)*krok/Fs;
imagesc(tt, ff, A);
```

Windows to remember: `hanning`, `hamming`, `blackman`, `kaiserwin`, `gausswin`.
Long window = fine frequency resolution, coarse time resolution; short window =
the opposite. Only the first half of the spectrum is kept.

---

## 8. Images — filtering

```matlab
imfilter(a, ones(N)/N^2, 'replicate')          % borders: replicate/symmetric/circular
imfilter(a, fspecial('gaussian',[N,N],N/4), 'symmetric')
medfilt2(a, [N N], 'symmetric')                % only 'symmetric' available
wiener2(a, [N N])                              % no border option -> padarray by hand

a = double(a)/255;                             % before high-pass filtering!
mask = [1 2 1; 0 0 0; -1 -2 -1];               % Sobel; mask' = other direction
b = sqrt(b1.^2 + b2.^2);                       % gradient magnitude
[0 -1 0; -1 4 -1; 0 -1 0]                      % Laplacian - edges
[0 -1 0; -1 5 -1; 0 -1 0]                      % Laplacian + 1 - sharpening
edge(a,'canny'), edge(a,'sobel'), edge(a,'log'), edge(a,'prewitt')
stdfilt(a, ones(9)), entropyfilt(a, ones(9))
```

---

## 9. Images — morphology

```matlab
SE = strel('disk',7);  strel('line',12,60);  ones(5);

imerode(a,SE)                 % minimum filter, objects shrink
imdilate(a,SE)                % maximum filter, objects grow
imopen(a,SE)                  % dilation of an erosion
imclose(a,SE)                 % erosion of a dilation
(imdilate(a,SE)-imerode(a,SE))/2      % morphological gradient
bwperim(a)                    % contour
imfill(a,'holes')             % fill holes
imclearborder(a)              % drop objects touching the frame
imtophat(a, true(31))         % uneven background, big SE
bwmorph(a,'skel',inf), bwmorph(a,'thin',inf), bwmorph(a,'spur',inf)
bwhitmiss(a, SE)              % 1 = must be true, 0 = don't care, -1 = must be false
```

Reconstruction / geodesic distance = dilate a marker inside a mask until
nothing changes: `marker = imdilate(marker,SE) & a;`

---

## 10. Images — objects and descriptors

```matlab
R = a(:,:,1); G = a(:,:,2); B = a(:,:,3);
bin = ~(background condition);          % describe the BACKGROUND, then negate
bin = bwareaopen(bin, 2000);
bin = medfilt2(bin, [3 3]);
bin = imopen(bin, strel('disk',3));  bin = imclose(bin, strel('disk',2));
bin = imfill(bin, 'holes');

% split touching objects
tt  = imerode(bin, ones(40));
D   = bwdist(tt);
L   = watershed(D);
bin = (L>0) & bin;

[aseg, N] = bwlabel(bin);
pp = regionprops(aseg, 'all');
all_area = sort([pp.Area], 'descend');   % fastest way to find thresholds
```

| Descriptor | Meaning |
|---|---|
| `Area` | pixel count — the main discriminator for coins |
| `Circularity` | `4*pi*Area/Perimeter^2`; ≈ 1 circle, 0.13–0.21 star |
| `Solidity` | `Area/ConvexArea`; low for stars and concave shapes |
| `Extent` | `Area/BoundingBox`; ≈ 1 rectangle, ≈ 0.5 triangle |
| `MajorAxisLength`, `MinorAxisLength` | ellipse test: `abs(Area/(pi*a*b) - 1) < 0.005` |
| `MaxFeretDiameter` | longest caliper distance |

Drawing the answer:

```matlab
maska  = imdilate(bwperim(maska), strel('disk',2));
wynik  = imoverlay(a, maska, 'red');
```

Pixels to physical units: `area_mm2 = sum(mask(:)) * (um_per_px^2) / 1e6`.
