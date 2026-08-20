% =========================================================================
%  LAB 02 - Image filtering: linear, non-linear, edge detection
%  Source file: Obraz/obras02.m (sections 2-7)
%  Images: built-in MATLAB demo image cameraman.tif
% =========================================================================

%% 1. Low-pass filters and border handling

close all; clear; clc;
a = imread('cameraman.tif');
N = 7;

% --- linear filters ---
% averaging blur
%b = imfilter(a,ones(7)/(7^2), 'replicate');   % border: 'replicate', 'symmetric', 'circular'
% Gaussian
% b = imfilter(a, fspecial('gaussian', [N,N], N/4), 'symmetric');

% --- non-linear filters ---
% median filter
% b = medfilt2(a, [N,N], 'symmetric');   % only 'symmetric' is available here:
%                                        % details are lost, but edges stay sharp
% Wiener filter
b = wiener2(a, [N,N]);   % offers no border option at all

% so the border is padded by hand and cut off afterwards
N2 = floor(N/2);
temp = padarray(a, [N2 N2],'both', 'replicate');
temp = wiener2(temp, [N N]);

[Nz, Nx] = size(a);
c = temp(1+N2:Nz+N2, 1+N2:Nx+N2);

subplot(131), imshow(a)
subplot(132), imshow(b)
subplot(133), imshow(c)

%% 2. High-pass (gradient) masks

close all; clear; clc;
a = imread('cameraman.tif');
a = double(a)/255;   % convert to double, otherwise negative values are clipped
mask = [ 1 1 1; 0 0 0; -1 -1 -1];

b1 = imfilter(a, mask);
b2 = imfilter(a, mask');       % the transposed mask detects the other direction
b = sqrt(b1.^2 + b2.^2);       % the magnitude needs no abs()

subplot(131), imshow(a)
subplot(132), imshow(b)
subplot(133), imshow(abs(b2))  % only the left edge of the coat shows up with uint8 data,
                               % hence the conversion to double above;
                               % imshow displays negative values as positive

% Sobel mask - the centre row/column is weighted twice
mask = [ 1 2 1; 0 0 0; -1 -2 -1];

c1 = imfilter(a, mask);
c2 = imfilter(a, mask');
b = sqrt(b1.^2 + b2.^2);

subplot(131), imshow(a)
subplot(132), imshow(b)
subplot(133), imshow(abs(c2))

%% 3. Exercise - keep only the corners of a square
% build a 256x256 black array with a white 128x128 square in the middle and
% design a filtering that leaves only the four corners of the square

a = zeros(256,256);
a(65:192, 65:192) = 1;

mask = [ 1 0 -1 ];
b = abs(imfilter(imfilter(a,mask), mask'));   % gradient in both directions
b = b.*a;                                     % keep what is inside the square
map = uint8(a) + uint8(b);                    % the index map must be integer
legend = [0 0 0; 1 1 1; 1 0 0];               % index 0 -> black, 1 -> white, 2 -> red
imshow(map, legend);
% subplot(121), imshow(a)
% subplot(122), imshow(b)

%% 4. Laplacian masks - edges and sharpening

close all; clear; clc;
a = imread('cameraman.tif');
maska_4s1 = [ 0 -1 0; -1 4 -1; 0 -1 0];
maska_4s2 = [ 0 -1 0; -1 5 -1; 0 -1 0];

b1 = imfilter(a, maska_4s1);   % classic edge detector
b2 = imfilter(a, maska_4s2);   % 5 in the centre -> image sharpening

subplot(131), imshow(a)
subplot(132), imshow(b1)
subplot(133), imshow(b2)

%% 5. Non-linear edge detectors: Canny and Sobel

close all; clear; clc;
a = imread('cameraman.tif');
b1 = edge(a, 'canny');    % much stronger detector
b2 = edge(a, 'sobel');

subplot(131), imshow(a)
subplot(132), imshow(b1)
subplot(133), imshow(b2)

%% 6. Statistical filters: local standard deviation and entropy

close all; clear;clc;
a = imread('cameraman.tif');
b1 = stdfilt(a, ones(9));
b2 = entropyfilt(a, ones(9));
subplot(131), imshow(a)
subplot(132), imagesc(b1); axis image; colorbar('vertical');
% a classic edge map: yellow = filter weakly, blue = filter strongly
subplot(133), imagesc(b2); axis image; colorbar('vertical');
% a soft edge map, but the grass turns into complete noise
