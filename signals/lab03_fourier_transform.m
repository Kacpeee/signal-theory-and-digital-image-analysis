% =========================================================================
%  LAB 03 - Discrete Fourier transform: amplitude and phase spectra
%  Source files: Signal/Zadania_matlab_transformata.m
%                Signal/Cwiczenia_6.m (first part)
%                Signal/Cwiczenia_korelacje_fitracje_wzorce.m (DFT part)
%
%  abs()   -> amplitude spectrum, used whenever amplitudes are compared
%  angle() -> phase spectrum (frequency shift of the spectrum)
%  fftshift moves the zero frequency to the centre of the vector, which is
%  why the frequency axis is built as linspace(-Fs/2, Fs/2, N)
% =========================================================================

%% 1. Rectangular pulse - numerical DFT vs analytical formula

Fs = 100;
t = -pi :1/Fs :pi;

x = 1 .* (abs(t)<1);

XT = fftshift(fft(x));
WA = abs(XT);
f = linspace(-Fs/2,Fs/2,length(t));

% analytical (continuous) transform of the rectangle
XTD = 2 * (sin(2*pi*f) ./ (2*pi*f));
WAD = abs(XTD)*Fs;   % multiplied by Fs so that it can be compared with the discrete one

subplot(211), plot(t,x);
subplot(212), plot(f,WA,'r',f,WAD,'g');

%% 2. Triangular pulse - phase spectrum

t1 = -5 :1/Fs : 5;
x1 = 1*(1-(abs(t1)/(0.5*2))) .* (abs(t1)<1);
XT1 = fftshift(fft(x1)) *(1/Fs);
WA1 = angle(XT1);
f1 = linspace(-Fs/2,Fs/2, length(t1));

%% 3. Gaussian pulse - the transform of a Gaussian is a Gaussian

t2 = -5: 1/Fs :5;
x2 = 1/sqrt(2*pi) * exp(-(t2).^2/2);

XT2 = fftshift(fft(x2));
WA2 = angle(XT2);
f2 = linspace(-Fs/2,Fs/2,length(t2));

%% 4. Harmonic signal - two spectral lines at +/- f0

t3 = -4*pi :1/Fs : 4*pi;
x3 = 1 *sin(2*pi .*t3) ;

XT3 = fftshift(fft(x3));
WA3 = angle(XT3);
f3 = linspace(-Fs/2,Fs/2,length(t3));

%% 5. Triangle vs analytical sinc^2 - the classic trap
% MATLAB defines sinc(x) = sin(pi*x)/(pi*x), so the argument must be scaled

close all;clear;clc;
Fs = 100;
t = -5 : 1/Fs : 5;
x = 4 * ( 1- abs(t)/2).*(abs(t)<2);
%plot(t,x)

XT = fft(x);
XT = fftshift(XT);
WA = abs(XT);
f = linspace(-Fs/2, Fs/2, length(t));
%XT2 = 8 * sinc(f).^2;      % WRONG - forgets the scaling of the sinc argument
XT2 = 8 * sinc(2*f).^2;     % correct implementation
WA2 = abs(XT2)*Fs;          % times Fs to compare the continuous with the discrete curve
subplot(211), plot(t,x);
subplot(212), plot(f,WA,'r',f,WA2,'g');
% the two curves do not overlap perfectly - a continuous transform is being
% compared with a discrete one

%% 6. DFT of short complex vectors (hand-calculation check)

close all;clear;clc;
x = [ 3, 2-1i, 2i, -1];
fft(x)

% --- three more vectors from the exercise sheet ---
x1 = [1+1i, 1-1i, -1+1i, -1-1i];
x2 = [3-1i, 3, -2i, 3+1i];
x3 = [2-1i, 3+4i, -12i, -2i];

X1 = fft(x1);
X2 = fft(x2);
X3 = fft(x3);

disp('DFT x1:'); disp(X1);
disp('DFT x2:'); disp(X2);
disp('DFT x3:'); disp(X3);

%% 7. Amplitude and phase spectrum of a triangular pulse (Fs = 200)

close all;clear;clc;
Fs = 200;
t = 0: 1/Fs :10;
x = 2*(1 - abs(t-5)/0.5).*(abs(t-5)<0.5);

XT = fft(x);
XT = fftshift(XT);
WA = abs(XT);
WF = angle(XT);
% the frequency vector is built after the shift to zero, hence +/- Fs/2
f = linspace(-Fs/2,Fs/2,length(t));
subplot(211), plot(t, x);
subplot(212), plot(f, WA);
