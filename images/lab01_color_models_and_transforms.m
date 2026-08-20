% =========================================================================
%  LAB 01 - Colour reduction and geometric transforms
%  Source files: Obraz/obrazy01.m, Obraz/obras02.m (first section)
%  Images: built-in MATLAB demo images (onion.png, cameraman.tif)
% =========================================================================

%% 1. RGB -> indexed image -> RGB (colour quantisation)

a = imread('onion.png');
[map, leg] = rgb2ind(a, 2250);   % 2250 colours in the palette
b = ind2rgb(map, leg);
subplot(121), imshow(a)
subplot(122), imshow(b)

%% 2. Rotation and affine / projective transforms

close all; clear;clc;
a = imread('cameraman.tif');
b = imrotate(a, 30, 'crop', 'bilinear');
% 30 = angle in degrees, 'crop' or 'loose' decides whether the image is cut
% or fitted to the rotated content, the 4th argument is the interpolation
imshow(b)

% a rotation is a special case of an affine transform

% T = [1 0 0; 0 1 0; 0 0 1];   % identity - what do the coefficients do?
T = [ 1 0 0;  0 1 -0.01; 0 0 1];
% T = [ cosd(30) -sind(30), 0; sind(30) cosd(30), 0; 0 0 1];   % rotation matrix
% Tf = affine2d(T);
Tf = projective2d(T);
b = imwarp(a,Tf);
imshow(b); axis on

%% 3. Fitting a transform to control points picked by hand

a = imread('cameraman.tif');
b = imrotate(a,30);
% pick the point pairs first, in the command window: cpselect(b,a)

T = fitgeotform2d(fixedPoints, movingPoints, 'affine');
T.A
