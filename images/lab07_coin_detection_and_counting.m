% =========================================================================
%  LAB 07 - Counting coins: segmentation, watershed, classification by area
%  Source files: Obraz/monety_nauka.m, Obraz/monetki_v2.m,
%                Obraz/monety_finall.m, Obraz/monety_przed_kolos.m
%  Images: data/2024_Gin_monety_01.png, _02, _03, data/monety.jpg
%
%  The recipe that worked on every image:
%    1) build the binary mask from an RGB condition on the background,
%    2) clean it: bwareaopen / medfilt2 / imopen / imclose,
%    3) SPLIT THE TOUCHING COINS with a watershed:
%         tt = imerode(bin, ones(40));   % strongly eroded seeds
%         D  = bwdist(tt);               % distance transform
%         L  = watershed(D);
%         bin = (L>0) & bin;             % the ridges cut the coins apart
%    4) bwlabel + regionprops, then classify the denominations by Area
%       (with Circularity as a sanity check) and count them,
%    5) draw the result: bwperim + imdilate + imoverlay in three colours.
%
%  Sorting all areas is the fastest way to find the thresholds:
%       all_area = [pp.Area];
%       [value, idx] = sort(all_area, 'descend');
% =========================================================================

%% 1. 2024_Gin_monety_01.png - 1, 5 and 10 grosz

a = imread('2024_Gin_monety_01.png');

R = a(:,:,1);
B = a(:,:,2);
G = a(:,:,3);
bin = ~(R >60  & R < 110 & G>100 & B > 100 & B<190);

%bin = medfilt2(bin,[3 3]);
bin = imopen(bin,strel("disk",8));

tt = imerode(bin, ones(40));
D =bwdist(tt);
L = watershed(D);
bin = (L>0) & bin;

[aseg,N] = bwlabel(bin);
pp = regionprops(aseg,'all');

%gr1 = [pp(10),pp(223),pp(259),pp(188),pp(213),pp(102)];
gr5 = [pp(188)];
gr10 = [pp(257)];

grosz1 = false(size(bin));
grosz5 = false(size(bin));
grosz10 = false(size(bin));

gr_1 = 0;
gr_5 = 0;
gr_10 = 0;

for k = 1:N
    area= pp(k).Area;
      bwk = pp(k).Circularity;
    if area > 3100 & area < 3500 & bwk > 0.92
        grosz1 = grosz1 | aseg == k;
        gr_1 = gr_1 +1;
    end
end

for k = 1:N
    bwk = pp(k).Circularity;
    area= pp(k).Area;
    if area > 4800& area < 5515 & bwk > 0.9
        grosz5 = grosz5 | aseg == k;
          gr_5 = gr_5 +1;
    end
end

for k = 1:N
    area= pp(k).Area;
    bwk = pp(k).Circularity;
    if area > 3490 & area < 3950 & bwk > 0.95
        grosz10 = grosz10 | aseg == k;
         gr_10 = gr_10 +1;
    end
end

gr_10
gr_5
gr_1

%% 1b. Drawing the result - contours overlaid on the original image

grosz1 = bwperim(grosz1);

grosz1 = imdilate(grosz1,strel('disk',2)) ;

wynik = imoverlay(a, grosz1, 'red');

grosz5 = bwperim(grosz5);
grosz5 = imdilate(grosz5,strel('disk',2)) ;

wynik = imoverlay(wynik, grosz5, 'blue');

grosz10 = bwperim(grosz10);
grosz10 = imdilate(grosz10,strel('disk',2)) ;

wynik = imoverlay(wynik, grosz10, 'green');
figure(1);

%% 2. 2024_Gin_monety_02.png - 2, 20 and 50 grosz

a = imread("2024_Gin_monety_02.png");

R = a(:,:,1);
G = a(:,:,2);
B = a(:,:,3);

bin = ~(R>G & G>B & R>B);

%srubka = ~( R< 47 & B<47  & G <47);   % the screw lying among the coins
imshow(bin)
%bin  = bin & srubka;
%bin =  imopen(bin, strel('disk', 8));

bin = imopen(bin,strel('disk',3));
bin = imclose(bin, strel('disk', 2));

tt = imerode(bin,ones(40));
D = bwdist(tt);
L =watershed(D);
bin = (L>0) & bin;

 %bin = imopen(bin,strel('disk',3));
% bin = medfilt2(bin,[3 3]);
% bin = imopen(bin,strel("disk",5)); bin = imclose(bin,strel('disk',3));
% bin = imfill(bin, "holes");

[aseg,N] = bwlabel(bin);
pp = regionprops(aseg,'all');

% reference coins used to read the area ranges:
% gr2 = [pp(51),pp(62),pp(342),pp(62),pp(170),pp(151)];
% gr20 = [pp(252),pp(223),pp(281),pp(248),pp(352),pp(113),pp(42)];
% gr50 = [pp(9),pp(26),pp(192),pp(309),pp(199),pp(30)];

grosz2 = false(size(bin));
grosz20 = false(size(bin));
grosz50 = false(size(bin));

for k = 1:N
bwk = pp(k).Circularity;
area = pp(k).Area;
 if bwk > 0.99 & area >4450 & area < 4750
    grosz2 = grosz2 | aseg == k;
 end
end

for k = 1:N
bwk = pp(k).Circularity;
area = pp(k).Area;
 if bwk > 0.97 & area >5000 & area < 5350
    grosz20 = grosz20 | aseg == k;
 end
end

for k = 1:N
bwk = pp(k).Circularity;
area = pp(k).Area;
 if bwk > 0.97 & area > 6150 & area <6500
    grosz50 = grosz50 | aseg == k;
 end
end

all_area = [pp.Area];
[value, idx] = sort(all_area, 'descend');
all_area = value(1:length(all_area))

imshow(grosz20);

grosz2 = bwperim(grosz2);
grosz2 = imdilate(grosz2,strel('disk',2));
wynik = imoverlay(a,grosz2,'red');

grosz20 = bwperim(grosz20);
grosz20 = imdilate(grosz20,strel('disk',2));
wynik = imoverlay(wynik,grosz20,'blue');

grosz50 = bwperim(grosz50);
grosz50 = imdilate(grosz50,strel('disk',2));
wynik = imoverlay(wynik,grosz50,'green');

%% 3. 2024_Gin_monety_03.png - 1, 5 and 50 grosz, counted

close all; clear; clc;

a = imread('2024_Gin_monety_03.png');

R = a(:,:,1);
G = a(:,:,2);
B = a(:,:,3);

bin = ~(R > G & B >G);
bin = bwareaopen(bin,250);
bin = medfilt2(bin , [3 3 ]);
%bin = imfill(bin,'holes');
bin = imopen(bin,strel("disk",3));
 bin = imclose(bin,strel("disk",2));

% (the original file had a deliberate syntax error here to stop the script
%  before the watershed - removed)

tt = imerode(bin,ones(40));
D = bwdist(tt);
L = watershed(D);
bin = (L>0) & bin;

bin = imfill(bin,'holes');

[aseg,N] = bwlabel(bin);
pp = regionprops(bin,'all');

grosz1 = false(size(bin));
grosz5 = false(size(bin));
grosz50 = false(size(bin));

% %
% % gr1= [pp(196),pp(214),pp(71),pp(173),pp(91),pp(13),pp(95)];
% % gr5=[pp(55),pp(38)];
%  gr50= [pp(306),pp(35),pp(11),pp(312),pp(266),pp(43)];

gr1_z = 0;
gr5_z = 0;
gr50_z = 0;

for k = 1 :N
    bwk = pp(k).Circularity;
    area = pp(k).Area;
    if  bwk >0.94 & area >3100 & area < 3500
        grosz1 = grosz1 | aseg == k;
        gr1_z = gr1_z +1;
    end

end

for k = 1 :N
    bwk = pp(k).Circularity;
    area = pp(k).Area;
    if bwk >0.84 & area >5000 & area < 5400
        grosz5 = grosz5 | aseg == k;
         gr5_z = gr5_z +1;
    end

end

for k = 1 :N
    bwk = pp(k).Circularity;
    area = pp(k).Area;
    if  bwk >0.97 & area >5500 & area < 5800
        grosz50 = grosz50 | aseg == k;
         gr50_z = gr50_z +1;
    end
end

all_area = [pp.Area];
[value,idx] = sort(all_area,'descend');
all_area = value(1:length(all_area))

gr1_z
gr5_z
gr50_z

%imshow(grosz50);

grosz1 = bwperim(grosz1);
grosz1 = imdilate(grosz1,strel('disk',2));
wynik = imoverlay(a,grosz1,'red');

grosz5 = bwperim(grosz5);
grosz5 = imdilate(grosz5,strel('disk',2));
wynik = imoverlay(wynik,grosz5,'blue');

grosz50 = bwperim(grosz50);
grosz50 = imdilate(grosz50,strel('disk',2));
wynik = imoverlay(wynik,grosz50,'green');

%% 4. monety.jpg - exam-style rehearsal on a photograph

close all; clear; clc;

a = imread('monety.jpg');

R = a (:,:,1);
G = a (:,:,2);
B = a (:,:,3);

bin = ~(R>140 & G > 140 & G>140 & R<195 &  G<195 &  B<200 );

bin = bwareaopen(bin,2000);

bin = imopen(bin,strel('disk',3));
bin = imclose(bin,strel('disk',3));

 %bin = medfilt2(bin, [ 3 3 ]);
%bin = imdilate(bin,strel("disk",2));

tt = imerode(bin,ones(37));
 D =bwdist(tt);
 L = watershed(D);
bin = (L>0) & bin;

bin = imerode( bin ,strel("disk",2));

[aseg,N] = bwlabel(bin);
pp = regionprops(aseg,"all");

grosz5 = false(size(bin));
grosz1 = false(size(bin));

gros5 = 0;
gros1 = 0;

gr1 = [pp(6),pp(5),pp(77),pp(93),pp(35),pp(94),pp(90)];
gr5 = [pp(46),pp(13),pp(56),pp(61),pp(69)];

for k = 1 :N
    bwk = pp(k).Circularity;
    pole = pp(k).Area;
    if bwk>0.9 & pole> 2523 & pole <2810
        grosz1 = grosz1 | aseg ==k;
        gros1 = gros1 +1;
    end
end

for k = 1 :N
    bwk = pp(k).Circularity;
    pole = pp(k).Area;
    if bwk>0 & pole > 4200 & pole <4400
        grosz5 = grosz5 | aseg ==k;
        gros5 = gros5 +1;
    end
end

gros1
gros5

% all_area = [pp.Area];
% [value,idx] = sort(all_area,'descend');
% all_area = value(1:length(all_area))

grosz1 = bwperim(grosz1);
grosz1 = imdilate(grosz1,strel('disk',2));
wynik = imoverlay(a,grosz1, 'r');

grosz5 = bwperim(grosz5);
grosz5 = imdilate(grosz5,strel('disk',2));
wynik = imoverlay(wynik,grosz5, 'b');

imshow(wynik);
