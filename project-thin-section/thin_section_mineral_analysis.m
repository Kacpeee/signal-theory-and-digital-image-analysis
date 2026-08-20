% =========================================================================
%  PROJECT - Mineral content of a thin section measured from microscope photos
%  Source file: Dwroniks_projexc/28/projekt_Kacper_Pilecki.m
%  Data: data/1n_00.jpg  - plane-polarised light (1N)
%        data/xn_00.jpg  - crossed polarisers (XN), analyser at 0 deg
%        data/xn_30.jpg, xn_60.jpg, xn_90.jpg - stage rotated by 30/60/90 deg
%        data/skala_20x.jpg - scale bar for the 20x objective
%
%  Goal: separate GLAUCONITE (green grains, best visible in 1N) from QUARTZ
%  (grey/white grains, best visible under crossed polarisers) and report the
%  area occupied by each mineral in mm^2.
%
%  Method: threshold the two photographs in RGB, clean the masks with
%  bwareaopen/imfill, subtract the classes that were already assigned, then
%  convert the pixel count to a physical area with the scale factor.
%
%  NOTE: kwarc_dodatek and czarny_next below refer to kwarc_maska, which is
%  built further down the script. Run the section twice (or move the
%  kwarc_maska block up) if MATLAB complains about an undefined variable.
% =========================================================================

%% 1. LOADING

img_1N = im2double(imread('1n_00.jpg'));

%% 2. SCALE
% the 500 um scale bar is 1865 pixels long on the 20x photographs

scale_factor = 500 / 1865;   % micrometres per pixel
px_area = scale_factor^2;    % square micrometres per pixel

%% 3. RGB CHANNELS

R = img_1N(:,:,1);
G = img_1N(:,:,2);
B = img_1N(:,:,3);

img_NX = im2double(imread('xn_00.jpg'));
RR = img_NX(:,:,1);
GG = img_NX(:,:,2);
BB = img_NX(:,:,3);

%% 4. ANALYSIS

% --- glauconite in plane-polarised light: green dominates ---
glaukonit = (G > R) & (G > B) & (G < 0.52);
glaukonit = glaukonit & (G - R > 0.001);
glaukonit = glaukonit & (G > 0.2 & G < 0.50);
glaukonit = bwareaopen(glaukonit, 1200);

glaukonit = imfill(glaukonit, 'holes');

% --- glauconite under crossed polarisers ---
glaukonit_00 = (GG > RR) & (GG > BB) & (GG < 0.50);
glaukonit_00  = glaukonit_00  & (GG - RR > 0.0015);
glaukonit_00  = glaukonit_00  & (GG > 0.1 & G < 0.50);
glaukonit_00  = bwareaopen(glaukonit_00 , 5000);
glaukonit_00 = imfill(glaukonit_00 , 'holes');

glaukonit_final = glaukonit | glaukonit_00;

% --- quartz: bright and almost neutral in colour (R close to B) ---
kwarc = RR > 0.25 & GG > 0.25 & BB > 0.25;
kwarc = kwarc & (abs(RR - BB) < 0.12);
kwarc = kwarc & ~glaukonit;
kwarc = bwareaopen(kwarc, 3700);
kwarc = imfill(kwarc, 'holes');

% --- correction: darker quartz grains ---
kwarc_poprawka = RR > 0.19 & GG > 0.19 & BB > 0.19;
kwarc_poprawka = kwarc_poprawka & (RR - BB < 0.9);
kwarc_poprawka = bwareaopen(kwarc_poprawka, 2);
kwarc_poprawka = kwarc_poprawka & ~glaukonit;
kwarc_poprawka = imfill(kwarc_poprawka, 'holes');
kwarc_poprawka = kwarc_poprawka & ~ kwarc;

% --- large additional quartz areas ---
kwarc_dodatek = RR > 0.1 & GG > 0.13 & BB > 0.14;
kwarc_dodatek=  kwarc_dodatek & ~ kwarc;
kwarc_dodatek= kwarc_dodatek & ~ glaukonit;
kwarc_dodatek = kwarc_dodatek & ~ kwarc_maska;
kwarc_dodatek= kwarc_dodatek & ~ kwarc_poprawka;
kwarc_dodatek = bwareaopen(kwarc_dodatek, 22000);
kwarc_dodatek = imfill(kwarc_dodatek, 'holes');

% --- black areas (resin / holes) removed from the quartz classes ---
czarny_next = RR < 0.09 & GG < 0.09 & BB < 0.09;
czarny_next=  czarny_next & ~ kwarc;
czarny_next= czarny_next & ~ glaukonit;
czarny_next = czarny_next & ~ kwarc_maska;
czarny_next= czarny_next & ~ kwarc_poprawka;
czarny_next = bwareaopen(czarny_next, 50);
czarny_next = imfill(czarny_next, 'holes');
 %kwarc_next = bwareaopen(kwarc_next, 50000);

% --- bright quartz seen in plane-polarised light ---
kwarc_d = R > 0.49 & G > 0.49 & B > 0.5;
kwarc_d=  kwarc_d & ~ kwarc;
kwarc_d= kwarc_d & ~ glaukonit;
kwarc_d = kwarc_d & ~ kwarc_maska;
kwarc_d= kwarc_d & ~ kwarc_poprawka;
kwarc_d = kwarc_d & ~ czarny_next;
kwarc_d = bwareaopen(kwarc_d, 90000);
kwarc_d = imfill(kwarc_d, "holes");

% --- neutral-colour mask, everything not classified so far ---
kwarc_maska = R > 0.1 & G > 0.1 & B > 0.1;
kwarc_maska = kwarc_maska & (abs(R - B) < 0.0195);
kwarc_maska = kwarc_maska & ~glaukonit;
kwarc_maska = kwarc_maska & ~czarny_next;
kwarc_maska = kwarc_maska & ~kwarc_d;
kwarc_maska = kwarc_maska & ~kwarc_dodatek;
kwarc_maska = kwarc_maska & ~kwarc;
kwarc_maska = bwareaopen(kwarc_maska, 50000);
kwarc_maska = imfill(kwarc_maska, 'holes');

kwarc_final =  kwarc_d | kwarc_maska | kwarc | kwarc_dodatek ;

%% 5. COMBINING THE RESULTS AND DISPLAYING THEM

[h, w, ~] = size(img_1N);
wynik = zeros(h, w, 3);
wynik(:,:,2) = glaukonit_final;              % glauconite -> green channel
wynik(:,:,1) = wynik(:,:,1) | kwarc_final;   % quartz -> all three channels = white
wynik(:,:,2) = wynik(:,:,2) | kwarc_final;
wynik(:,:,3) = wynik(:,:,3) | kwarc_final;
figure('Name', 'Final classification');

imshow(wynik); title('Green: glauconite | White: quartz');

area_g = sum(glaukonit_final(:)) * px_area / 1e6;   % um^2 -> mm^2
area_k = sum(kwarc_final(:)) * px_area / 1e6;

fprintf('Glauconite area: %.4f mm^2\n', area_g);
fprintf('Quartz area: %.4f mm^2\n', area_k);
