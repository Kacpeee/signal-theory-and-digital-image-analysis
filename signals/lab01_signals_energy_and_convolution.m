% =========================================================================
%  LAB 01 - Signal basics: complex signals, mean value, energy, convolution
%  Source file: Signal/zajecia_1.m
%  Run the file section by section (Ctrl+Enter in the MATLAB editor).
% =========================================================================

%% 1. Complex signal, mean value and CONTINUOUS energy

Fs = 100;
t = 0: 1/Fs: 2*pi;

x = (sin(2*t)+1i*cos(2*t)).*(t<=pi/2);   % complex signals are written with 1i, 2i, ...
%plot(t,x);                              % a complex vector cannot be plotted directly:
plot(t, real(x),'r', t, imag(x), 'b');   % the real and the imaginary part are plotted separately
mean(x)                                  % mean value of the signal
sum(abs(x).^2)/Fs                        % ALWAYS take the modulus of x before squaring
% dividing by Fs converts the discrete sum into the CONTINUOUS energy,
% i.e. the quantity that was derived analytically during the lecture

%% 2. The same signal, but the DISCRETE energy is required

close all; clear; clc;
Fs = 20;
t = -4 : 1/Fs : 6;
x = (2*t.*sign(t)).*(abs(t-1)<=2) + (1i.*(1-sign(t)).*(abs(t-1)>2));
plot(t,real(x),'r',t,imag(x),'b')
mean(x)
sum(abs(x).^2)
% here we do NOT divide by Fs - the signal is sampled and the goal was the
% discrete energy (dividing by Fs would give the continuous one)

%% 3. Convolution of two real vectors

close all; clear; clc;
x = [1 7 5 1];
y = [2 0 -1];
conv(x,y)   % no semicolon on purpose - we want to see the result

%% 4. Convolution of two complex vectors

close all; clear;clc;
x = [1+2i, 0, 3i, -1];
y = [2-1i, 1i, 2];
conv(x,y)

%% 5. Self-convolution of a rectangular pulse -> triangular pulse

close all; clear; clc;
Fs = 100;
t = 0:1/Fs:8;
x = 1*(t>=2.5 & t <= 5.5);
%or:  x = 1*(abs(t-4)<=1.5);
%plot(t,x)
xx = conv(x,x,'same')/Fs   % 'same' keeps the central part, as long as the longest input
subplot(211), plot(t,x);
subplot(212),plot(t,xx);   % the result is a triangle; the amplitude is divided by Fs
                           % to get back to the continuous-signal scale

%% 6. Convolution used as a filter (moving average = low-pass)

close all; clear; clc;
Fs = 100;
t = 0 : 1/Fs : 20;
% x - sum of three components:
% a) harmonic, f = 4 Hz, amp = 1, active from 1 s to 8 s
% b) Gaussian component, mean = 11, sigma = 3/4, amp = 1
% c) triangular pulse, centre = 18, width = 3, amp = 1.5

x = (1*sin(2*pi*4*t).*(t>=1 & t <= 8)) + (1*exp(-(t-11).^2)/(2*0.75*0.75)) + (1.5*(1-(abs(t-18))/(0.5*3)).*(abs(t-18)<=1.5));
plot(t,x);

% N - length of the averaging mask
N = 50;                    % the larger N, the more of the input signal is smoothed away
%y = ones(1,N)/N;          % the mask must be a vector of the same orientation
%xy = conv(x, y, 'same');
%plot(t,x,'r',t,xy,'g');

% the sine frequency is 4 Hz and Fs = 100, so every 25 samples we average
% exactly one full period - and a full period of a sine averages to 0,
% i.e. a mask as long as the period cancels the harmonic completely

% weighted (Gaussian) averaging
y = fspecial('gaussian', [1,N], N/8);   % N/8 is the sigma; sensible values are N/10 ... N/2
%xy = conv(x,y,'same');
%subplot(211), plot(t,x,'r', t, xy, 'g');
%subplot(212), plot(y);

% the same, but with noise added
xs = x + 0.1 * randn(size(t));   % randn = pseudo-random vector from the normal distribution
%xy = conv(xs,y,'same');
%subplot(211), plot(t,x,'r', t, xy, 'g');
%subplot(212), plot(y);

% high-pass mask (differentiating kernel)
y = [1 0 -1];
xy = conv(x,y,'same');
subplot(211), plot(t,x,'r', t, xy, 'g');
subplot(212), plot(xy);
