% =========================================================================
%  LAB 05 - How well do edge operators measure a perimeter?
%  Source files: Obraz/obwody_przyklady.m, Obraz/obwody.m, Obraz/obowody_ostatek.m
%
%  Synthetic binary figures (a disc and a square) of a known size are
%  generated, their contour is extracted with several operators and the
%  measured perimeter is compared with the analytical one:
%     circle: 2*pi*r        square: 4*a
%  bwarea() is used to measure the contour, because it weights the pixel
%  configurations instead of simply counting them.
% =========================================================================

%% 1. Disc of growing radius - five perimeter estimators

close all; clear; clc;

x = -100 : 1: 100;

promien = 4 : 4 : 80;   % radii
N = 20;

[XX, YY] = meshgrid(x,x);
odleglosc = sqrt(XX.^2 + YY.^2);

pole = zeros(N, 1);               % area
obwod_gradient = zeros(N, 1);     % morphological gradient
obwod_bwperim = zeros(N, 1);      % bwperim
obwod_canny = zeros(N, 1);        % Canny
obwod_laplasjans = zeros(N, 1);   % Laplacian

for k = 1 : N
    kolo = (odleglosc <= 4*k);

    pole(k) = sum(kolo(:));

    gradient = (imdilate(kolo, strel('disk', 1)) - imerode(kolo, strel('disk', 1)))/2;
    obwod_gradient(k) = bwarea(gradient)/2;

    perim = bwperim(kolo);
    obwod_bwperim(k) = bwarea(perim);

    can = edge(kolo, 'canny');
    obwod_canny(k) = bwarea(can);

    maska = [ 0 -1 0; -1 4 -1; 0 -1 0];
    lap = imfilter(kolo, maska);
    obwod_laplasjans(k) = bwarea(lap);

    figure(1);
    subplot(5,4,k), imshow(kolo)

    figure(2);
    subplot(5,4,k), imshow(gradient)

    figure(3);
    subplot(5,4,k), imshow(perim)

    figure(4);
    subplot(5,4,k), imshow(can)

    figure(5);
    subplot(5,4,k), imshow(lap)
end

pole
obwod_gradient
obwod_bwperim
obwod_canny
obwod_laplasjans

obwod_mat = 2 * pi * promien;   % analytical perimeter

figure(6);
plot(promien, obwod_laplasjans, 'g', promien, obwod_mat)
hold on;
plot(promien, obwod_canny, 'r', promien, obwod_mat, 'ow')
hold on;
plot(promien, obwod_gradient, 'm', promien, obwod_mat, 'ow')
hold on;

%% 2. Square of growing side - Canny, Sobel, Prewitt, LoG, gradient

close all;clear ; clc;

paramtr = 4 : 4 :80;   % side length
x = -100 : 1 :100;

N = length(paramtr);

[XX,YY] = meshgrid(x,x);
canny = zeros(N,1);
sobel =  zeros(N,1);
robert =  zeros(N,1);
laplasjan =  zeros(N,1);
bwperim =  zeros(N,1);
obw_grad = zeros(N,1);

prewitt=zeros(N,1);
for k = 1 :N

    parametr = paramtr(k);
    kwadrat = (abs(XX)<= parametr/2 & abs(YY) < parametr/2);
    canny(k) = bwarea(edge(kwadrat,'canny'));
    laplasjan(k) = bwarea(edge(kwadrat,'log'));
    robert(k) = bwarea(edge(kwadrat,'roberts'));
    prewitt(k) = bwarea(edge(kwadrat,'prewitt'));
    grad = imdilate(kwadrat,ones(3)) -imerode(kwadrat,ones(3));
    obw_grad(k) = bwarea(grad)/2;
    canny(k) = bwarea(edge(kwadrat, 'canny'));
    sobel(k) = bwarea(edge(kwadrat, 'sobel'));
     obw_mat = 4.*paramtr;   % analytical perimeter
end

figure;

hold on

plot(paramtr, obw_grad, 'DisplayName','Gradient');

plot(paramtr,canny,'DisplayName','Canny');
plot(paramtr,prewitt,'DisplayName','Prewitt');
plot(paramtr,sobel,'DisplayName','Sobel');
plot(paramtr, obw_mat, 'ok', 'MarkerFaceColor', 'k', 'DisplayName', 'Theory');
legend show;
hold off
[obw_mat, canny, sobel, prewitt,laplasjan, obw_grad]
