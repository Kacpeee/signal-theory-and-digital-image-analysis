% =========================================================================
%  LAB 04 - Morphological reconstruction, geodesic distance, skeletons
%  Source file: Obraz/obraz03.m
%  Images: built-in demo images (circles.png, blobs.png, rice.png);
%          labirynt1.png / labirynt2.png were handed out in class and are
%          NOT part of this repository
% =========================================================================

%% 1. Geodesic distance
% the geodesic distance is the shortest distance between two points that
% stays INSIDE one figure
% start:  row 168, column 179
% end:    row 129, column 126
% method: put a marker in the start point and dilate it (inside the figure)
% until the end point becomes true - the number of iterations is the distance

close all; clear; clc;

a = imread("circles.png");

marker = false(size(a));

marker(168, 179)=true;
iter = 0;
% SE = ones(3);                       % 8-neighbourhood -> underestimates the distance
SE = [ 0 1 0; 1 1 1; 0 1 0];          % 4-neighbourhood -> overestimates it
while ~marker(129,126)
    marker = imdilate(marker, SE) & a;
    iter=iter+1;
end
iter

%% 2. Morphological reconstruction - removing objects that touch the border

close all; clear; clc;
a = imread("blobs.png");

SE = true(3);

marker = a;
% the marker keeps only the border rows and columns of the image
% marker(:,1) = a(:,1);
% marker(1,:) = a(1,:);
% marker(:,329) = a(:,329);
% marker(272,:) = a(272,:);

% or, without hard-coded sizes:
[Nz, Nx] = size(a);
marker(2:Nz-1, 2:Nx-1) = false;

temp = a;

while ~isequal(temp, marker)
    temp = marker;
    marker = imdilate(marker, SE) & a;   % dilation limited by the mask a
end
a = a & ~marker;
imshow(a);
imshow(marker);

%a = imclearborder(a);   % the built-in function doing exactly the same

%% 3. Filling holes inside objects

% step 1: negate the image
% step 2: imclearborder
% step 3: combine with the original ("|")
% or simply:

close all; clear; clc;
a = imread("blobs.png");
a = imfill(a, 'holes');
imshow(a)

%% 4. Top-hat / bottom-hat - uneven background
% imtophat: image - opening   -> dark background, bright objects
% imbothat: closing - image   -> bright background, dark objects
% the structuring element must be BIG

% task: find all the rice grains
close all; clear; clc;

a = imread("rice.png");
% imshow(a)

subplot(121), imshow(a)
bin = a > 115;             % plain thresholding fails at the darker bottom
subplot(122), imshow(bin)

SE = true(31);             % a large window is needed
b = imtophat(a, SE);
b = imadjust(a);
subplot(122), imshow(b)

%% 5. Skeletonisation
% the skeleton of a figure is the set of centres of all circles that fit
% entirely inside the figure and touch its border in at least two points

close all; clear;clc;
a = imread("labirynt1.png");
b = imread("labirynt2.png");

a1 = bwmorph(a, 'skel', inf);    % inf = repeat until the skeleton is complete
a1 = bwmorph(a1, 'spur', inf);   % remove the short spurious branches
a1 = imoverlay(a, a1, 'r');
imshow(a1)

% the walls of the second maze have to be thickened first
b = imerode(b, ones(3));
b1 = bwmorph(b, 'skel', inf);
% thinning removes the lines that are wider than one pixel
b1 = bwmorph(b1, 'thin', inf);
b1 = bwmorph(b1, 'spur', inf);
b1 = imoverlay(b, b1, 'r');
imshow(b1)

%% 6. Hit-or-miss transform
% the mask is defined with three values: 1 - must be true, x - do not care,
% 0 - must be false; in MATLAB: 1 -> 1, x -> 0, 0 -> -1

close all; clear; clc;

a = zeros(200,200);
a(141:160,41:160) = 1;
a(41:140, 71:90) = 1;

SE1 = [ 1 1 0; 1 -1 0; 1 0 -1 ];
SE2 = [ 1 1 1; 1 -1 0; 0 -1 0 ];

b = zeros(200);
while ~isequal(a,b)
    b = a;
    for k = 1 : 4                       % four rotations of each mask
        a = a | bwhitmiss(a, SE1);
        a = bwmorph(a, 'clean');
        a = a | bwhitmiss(a, SE2);
        SE1 = rot90(SE1);
        SE2 = rot90(SE2);
    end
end
