% =========================================================================
%  LAB 05 - Removing a periodic component from real measurement series
%  Source file: Signal/Zajecia_7.m (first two sections)
%               (Signal/untitled.m and Signal/Dwornik_ogranie_co_sie_dzieje.m
%                were byte-identical copies of the same exercise)
%  Data: data/temp_pow.txt, data/pasazer.txt
% =========================================================================

%% 1. Air temperature - removing the 24 h (daily) cycle

close all;clear;clc;
a = load('temp_pow.txt');
% column 1: time in [s], column 2: air temperature in [degC]
t = a(:,1)'/3600;   % divided by 3600 to get the time in hours
x = a(:,2)';
w = mean(x);
x = x - w;
% normalisation: the mean of the series is computed and subtracted
Fs = 1/(t(2)-t(1));
XT = fft(x);
XT = fftshift(XT);
WA = abs(XT);
f = linspace(-Fs/2, Fs/2, length(t));
subplot(211), plot(t,x);
xlabel('time [h]'); ylabel('temperature [^oC]');
subplot(212), plot(f, WA,'r');
% there is a peak near f = 0.04, because 1/0.041 is about 24 - the daily cycle

% assume f0 = 1/24
% band-stop Butterworth
f0 = 1/24;

BS = 1 ./ ( 1 + (0.01*f./(f.*f - f0^2)).^8); % W = 0.01
xn = real(ifft(ifftshift(BS.*XT)));
subplot(211), plot(t,x+w,'g', t,xn+w,'r');
subplot(212), plot(f, WA,'g',f,500*BS,'r');  % 500 only scales the filter for plotting

% the same notch built from a Gaussian
BS_gauss = 1 - exp(-(abs(f)-f0).^2/(2*0.01^2));
xn = real(ifft(ifftshift(BS.*XT)));
subplot(211), plot(t,x+w,'g', t,xn+w,'r');
subplot(212), plot(f, WA,'g',f,500*BS_gauss,'r'); xlim([0, Fs/2]);

%% 2. Air-passenger series - removing the annual component

close all;clear;clc;
a = load('pasazer.txt');
rok = a(:,1)';       % year
miesiac = a(:,2)';   % month
x = a(:,3)';

t = rok + (miesiac - 1)/12;   % time in years; the -1 keeps December inside its own year
plot(t,x);

Fs = 1 / (t(2) - t(1));   % Fs = 12, because there are 12 months in a year
w = mean(x);
XT = fft(x-w);
XT = fftshift(XT);
WA = abs(XT);
f = linspace(-Fs/2, Fs/2, length(t));
subplot(211),plot(t,x);
subplot(212), plot(f,WA);

% now the annual component is removed from the data
f0 = 1;
BS = 1 ./ ( 1 + (0.5*f./(f.^2 - f0^2)).^6); % W = 0.75
xn = real(ifft(ifftshift(BS.*XT))) + w;  % +w because the mean was subtracted before the fft
subplot(211), plot(t,x,'g', t,xn,'r');
subplot(212), plot(f, WA,'g',f,1.4E7*BS,'r');   % 1.4E7 is the amplitude read off the first plot
