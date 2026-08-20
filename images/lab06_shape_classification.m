% =========================================================================
%  LAB 06 - Segmentation and shape classification with regionprops
%  Source files: Obraz/ksztalty.m, Obraz/ksztaltyy.m,
%                Obraz/Nauka_japierdole.m, Obraz/obrazy_kolos_final.m
%  Images: data/2023_shape_04.png, data/shape_14.png, data/shape_zuz.jpg,
%          data/2024_Gin_shape_03.png
%
%  Standard workflow:
%    1) split the image into R, G, B and build a binary mask of the objects
%       (the background colour is the easiest thing to describe),
%    2) clean the mask: imfill / bwareaopen / medfilt2 / imopen,
%    3) label the objects with bwlabel and describe them with regionprops,
%    4) pick one class of shapes with a condition on the descriptors.
%
%  Descriptors used in this class:
%    Circularity      4*pi*Area/Perimeter^2, 1.0 for a perfect circle
%    Solidity         Area / ConvexArea, small for stars and spiky shapes
%    Extent           Area / BoundingBox area, 1.0 for an axis-aligned square
%    MaxFeretDiameter longest caliper distance across the object
%    ellipse test     compare Area with pi*a*b built from the axis lengths
%
%  A practical trick used everywhere below: display the objects of interest
%  as a struct array (e.g. gw = [pp(12),pp(21),pp(5)]) and read their
%  descriptor values in the variable browser to find the thresholds.
% =========================================================================

%% 1. 2023_shape_04.png - picking one family of figures

close all; clear; clc;
a = imread("2023_shape_04.png");

R = a(:,:,1);
G = a(:,:,2);
B = a(:,:,3);

bin = ~(B ==R & G>253);   % everything that is not the background

[aseg,N] = bwlabel(bin);

bin = imfill(bin,"holes");
pp = regionprops(aseg,"all");

fig = [pp(6),pp(10),pp(36),pp(23)];   % reference objects used to read the thresholds

figg = false(size(bin));
pros = false(size(bin));
kwadrat = false(size(bin));

p=[pp(31),pp(18)];
d=[pp(7)];

%a = imclearborder(a);   % (called without arguments in the original file)

for k = 1 :N
    bwk = pp(k).Circularity;
    sol = pp(k).Solidity;
    ext = pp(k).Extent;
    if bwk > 0.86 & bwk < 0.927  & sol > 0.7550 & sol < 0.9970 & ext >0.6900 & ext <0.76
        figg = figg | aseg == k;
    end
end

imshow(bin);

%% 2. shape_14.png - stars (Extent + Solidity + Feret) and ellipses (area test)

close all; clear; clc;

a = imread('shape_14.png');
R= a(:,:,1);
G= a(:,:,2);
B= a(:,:,3);

 bin = ~(R == G & G == B & B == G);   % the background is grey: R = G = B

 bin = imfill(bin,'holes');

 [aseg,N] = bwlabel(bin);
 pp = regionprops(aseg,'all');

gwiazdki = false(size(bin));   % stars
elipsa = false(size(bin));     % ellipses

 gw = [pp(12),pp(21),pp(5)];
 el = [pp(1),pp(10),pp(20)];

for k = 1: N
     bwk = pp(k).Circularity;
     ext = pp(k).Extent;
     sol = pp(k).Solidity;
     fd = pp(k).MaxFeretDiameter;
     if ext >0.4 & ext<0.575 & sol > 0.6 & sol <0.82  & fd > 115 & fd < 162
         gwiazdki = gwiazdki | aseg == k;
     end
 end

for k = 1: N
     bwk = pp(k).Circularity;
     % area of the fitted ellipse: pi * a * b
     pole = pi * pp(k).MajorAxisLength/2 * pp(k).MinorAxisLength/2;
     pole_porownanie = abs((pp(k).Area/pole) -1) ;
     if pole_porownanie < 0.005 & bwk < 0.98   % matches an ellipse but is not a circle
         elipsa = elipsa | aseg ==k;
     end
 end

imshow(elipsa);

wynik = imoverlay(bin,gwiazdki,'red');
wynik = imoverlay(wynik,elipsa,'green');

%% 3. shape_zuz.jpg - ellipses on a colourful background

a = imread('shape_zuz.jpg');

imshow(a);

R = a(:,:,1);
B = a(:,:,2);
G= a(:,:,3);

bin = ~( R <220 & G > 10 & G < 250 & B > 5 & B ~= G & R>G);

bin = bwareaopen(bin , 4000);     % drop small blobs
bin = medfilt2( bin , [ 15 15]);  % clean the jpeg artefacts
bin = imfill(bin , 'holes');
[aseg , N] = bwlabel(bin);
pp = regionprops(aseg , 'all');

el = [pp(4), pp(30), pp(16)];
elipsa = false(size(bin));

for k = 1 : N
    bwk = pp(k).Circularity;
    sol = pp(k).Solidity;
    ext = pp(k).Extent;
    pp(k).Area;
    pole_t = pi * (pp(k).MajorAxisLength/2) * (pp(k).MinorAxisLength/2);
    if abs(pole_t/pp(k).Area -1)<0.005 & bwk < 0.98
            elipsa = elipsa | aseg ==k;
    end
end

imshow(elipsa)

%% 4. 2024_Gin_shape_03.png - stars, triangles and rectangles (exam task)

close all; clear; clc;
a = imread("2024_Gin_shape_03.png");
bin = ~(a(:,:,1)==237 & a(:,:,2)==199 & a(:,:,3)==165);   % exact background colour
% %bin = imfill(bin, "holes");
imshow(bin);
[aseg,N] = bwlabel(bin);
pp = regionprops(aseg,'all');
gw = [pp(17), pp(25), pp(14) pp(22), pp(28)]

gwiazki = false(size(bin));

for k = 1:N
    bwk = pp(k).Circularity;
    if bwk > 0.13 & bwk < 0.21          % stars have a very low circularity
        gwiazki = gwiazki | aseg == k;
    end
end

trojkat = false(size(bin));
tr = [pp(51), pp(33), pp(40), pp(11), pp(45), pp(47)]

for k = 1:N
    bwk = pp(k).Circularity;
    sol = pp(k).Solidity;
    ext = pp(k).Extent;
    if sol > 0.9 & ext > 0.49 & ext < 0.51 & bwk > 0.34 & bwk < 0.63
        trojkat = trojkat | aseg ==k;   % a triangle fills half of its bounding box
    end
end

p = [pp(8), pp(32), pp(16), pp(53), pp(3)];
pros = false(size(bin));

for k = 1 :N
    bwk = pp(k).Circularity;
    sol = pp(k).Solidity;
    ext = pp(k).Extent;
    if sol > 0.85 & bwk > 0.5 & bwk < 0.93 & ext > 0.95   % Extent ~ 1 -> rectangle
        pros = pros | aseg == k;
    end

end

subplot(1, 2, 1);
imshow(pros);

subplot(1, 2, 2);
imshow(a);

bin = imoverlay(bin,trojkat,'g');
bin = imoverlay(bin,gwiazki,'r');
