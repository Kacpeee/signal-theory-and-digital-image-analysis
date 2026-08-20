% =========================================================================
%  LAB 03 - Mathematical morphology: erosion, dilation, opening, closing
%  Source files: Obraz/obras02.m (morphology sections), Obraz/obraz03.m (first section)
%  Images: built-in MATLAB demo images (circles.png, blobs.png, cameraman.tif)
%
%  erosion  = minimum filter  -> objects shrink
%  dilation = maximum filter  -> objects grow
%  opening  = dilation of an erosion  (removes small bright details)
%  closing  = erosion of a dilation   (fills small dark gaps)
%  The structuring element (SE) decides the shape of the operation.
% =========================================================================

%% 1. Structuring elements and erosion

SE1 = strel('disk', 7);
SE2 = strel('line', 12, 60);
SE3 = ones(5);   % a 5x5 square

a = imread('circles.png');
a1 = imerode(a,SE1);
a2 = imerode(a, SE2);
a3 = imerode(a, SE3);

subplot(221), imshow(a)
subplot(222), imshow(a1)
subplot(223), imshow(a2)
subplot(224), imshow(a3)

%% 2. Dilation - the opposite operation

c = imread('cameraman.tif');

c1 = imdilate(c, SE1);
c2 = imdilate(c, SE2);
c3 = imdilate(c, SE3);

subplot(221), imshow(c)
subplot(222), imshow(c1)
subplot(223), imshow(c2)
subplot(224), imshow(c3)

%% 3. Exercise - how many small dilations equal one big dilation?
% dilate with SE1 = ones(13) and then dilate the input image repeatedly
% with SE2 = ones(3): how many iterations give an identical result?

close all; clear; clc;
a = imread('circles.png');

SE1 = ones(13);
SE2 = ones(3);

a_SE1 = imdilate(a, SE1);
iter = 0;

while ~isequal (a, a_SE1)
    a = imdilate(a, SE2);
    iter = iter +1
end

%% 4. Opening and closing

close all; clear; clc;

a = imread('blobs.png');

SE1 = strel('disk', 7);
SE2 = strel('line', 12, 60);
SE3 = ones(5);

a1 = imopen(a, SE1);
a2 = imopen(a, SE2);
a3 = imopen(a, SE3);

subplot(221), imshow(a)
subplot(222), imshow(a1)
subplot(223), imshow(a2)
subplot(224), imshow(a3)

a1 = imclose(a, SE1);
a2 = imclose(a, SE2);
a3 = imclose(a, SE3);

subplot(221), imshow(a)
subplot(222), imshow(a1)
subplot(223), imshow(a2)
subplot(224), imshow(a3)

%% 5. Morphological gradient - four ways of extracting a contour

a = imread("circles.png");

SE = ones(3);
b1 = imdilate(a, SE) - a;                      % external contour
b2 = a - imerode(a,SE);                        % internal contour
b3 = imdilate(a, SE) - imerode(a, SE);         % full gradient (2 px wide)
b4 = (imdilate(a, SE) - imerode(a, SE))/2;     % gradient scaled to 1 px

subplot(221),imshow(a)
subplot(222), imshow(b1)
subplot(223), imshow(b2)
subplot(224), imshow(b3)
