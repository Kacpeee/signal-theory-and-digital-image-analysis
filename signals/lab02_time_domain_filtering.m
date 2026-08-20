% =========================================================================
%  LAB 02 - Filtering in the time domain (convolution masks)
%  Source files: Signal/Filtracja_w_domenie_czasu.m
%                Signal/Zajecia_2_filtracja_czestotliwosciowa.m (last part)
%  Data: data/2022_corr_01.txt
% =========================================================================

%% Task 1 - moving-average (low-pass) filtering of a real data series

a = load("2022_corr_01.txt");
x = a(:,1)';

% a vector of sample indices is needed, the file carries no time column
T = 1: length(x);

% number of samples of the mask; round(0.01*length(x)) is the "percentage" variant
N = 300;

% general form of a low-pass (averaging) mask
y = ones(1,N)/N;

xy = conv(x,y,'same');

%subplot(211), plot(T,xy,'r')

%% Task 2 - Gaussian averaging mask of a given length and standard deviation

S = N/8;

y1 = fspecial("gaussian", [1,N],S);
xy_gauss = conv(x,y1,'same');

subplot(211), plot(T,x,'r',T,xy_gauss,'g');

%% Task 3 - synthetic harmonic signal: A = 5, f = 2 Hz, t in <0,10>, Fs = 100

close all; clear; clc;

Fs = 100;
t = 0: 1/Fs:10;
                                                  % randn - Gaussian noise, rand - uniform
x = 5*sin(2*pi*2.*t)+ 0.5*sin(2*pi*60.*t) + 0.25 * randn(size(t)) + 2*(rand(size(t))<0.05);

% three kinds of filtering are tested below: averaging, high-pass, Gaussian

%% 3a - low-pass averaging

W = 30;
y = ones(1,W)/W;
xy = conv(x,y,'same');

%subplot(211), plot(t,x,'r', t,xy,'g');

%% 3b - high-pass (spike detector)
% works poorly here on purpose: a sine has no single-sample spikes

y1 = [1 0 -1];
xy1 = conv(x,y1,'same');

%subplot(211), plot(t,x,'r', t,xy1,'g');

%% 3c - Gaussian filtering

N = 40;
z = N/8;
y_g = fspecial('gaussian',[1,N],z);
xy2 = conv(x,y_g,'same');

subplot(211), plot(t,x,'r', t,xy2,'g');

%% Extra practice - the same three masks on a three-component signal

close all; clear; clc;
Fs = 100;
t = 0 : 1/Fs : 20;
% a) triangular pulse: centre 18 s, width 3, amp 1.5
% b) Gaussian component: mean 11, sigma 0.75, amp 1
% c) harmonic f = 4 Hz active between 1 s and 8 s

x = 1.5*(1-abs(t-18)/(0.5*3)) .* (abs(t-18)<1.5) + 1*exp(-(t-11).^2/(2*0.75*0.75)) + 1+sin(2*pi*4*t) .* (t>=1 & t<=8);
N = 50;

% plain averaging
%y = ones(1,N)/N            % dividing by N keeps the amplitude unchanged
%xy = conv(x,y,'same')
%plot(t,x,'r',t,xy,'g')

% Gaussian averaging
%y = fspecial('gaussian', [1,N], N/8);
%xy = conv(x,y,'same');
%subplot(211), plot(t,x,'r', t, xy, 'g');
%subplot(212), plot(y);

% the same with noise added - real measurements always carry some noise
xs = x+0.1* rand(size(t));   % rand - uniform pseudo-random vector, here a weak 0.1 noise
%xy = conv(xs,y,'same');
%subplot(211), plot(t,x,'r', t, xy, 'g');
%subplot(212), plot(y);

% high-pass mask
y = [1 0 -1];
xy = conv( x,y,'same');
subplot(211), plot(t,x,'r', t, xy, 'g');
subplot(212), plot(xy);
