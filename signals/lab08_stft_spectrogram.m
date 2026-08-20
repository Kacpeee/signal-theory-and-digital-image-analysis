% =========================================================================
%  LAB 08 - Short-Time Fourier Transform (spectrogram)
%  Source files: Signal/Sygnaly_8_STFT.m
%                Signal/zajecia_8_cwiczenia_szybka_transforamta.m
%  Data: data/E-A-D.mp3
%
%  A single fft says WHICH frequencies are present, but not WHEN. The STFT
%  slides a window along the signal and computes a spectrum for every
%  position, which gives the time-frequency image (spectrogram).
%
%  Parameters:
%    okno    - window length in samples (long window = good frequency
%              resolution, poor time resolution; short window = the opposite)
%    krok    - hop between consecutive windows
%    okienko - window function: hanning, hamming, blackman, kaiserwin,
%              gausswin (four of them had to be remembered for the exam)
%  Only the first half of the spectrum is kept (1:okno/2), because the
%  spectrum of a real signal is symmetric.
% =========================================================================

%% 1. Guitar recording (E-A-D strings) - spectrogram of an audio file

close all;clear;clc

a = audioread("E-A-D.mp3");
x = a(:,1)';   % first channel only
FS=44100;      % standard audio sampling rate
t = (0:length(x)-1)/FS;

XT =  fftshift(ifft(x));
f = linspace(-FS/2, FS/2,length(x));
WA = abs(XT);

okno = 8*512;   % a long window, the notes are stationary
krok = 100;
ile = floor((length(t)-okno)/krok);
A = zeros(okno/2,ile);
okienko = hamming(okno)';

for k = 1 :ile
    st = 1+(k-1)*krok;
    xx = x(st:st + okno-1).*okienko;
    WAA =abs(fft(xx));
    A(:,k)= WAA(1:okno/2)';
end

%subplot(211), plot(t,x);
%subplot(212), plot(f,WA);

ff = linspace(0,FS/2,okno/2);
tt = (0:ile-1)*krok/FS;
imagesc(tt,ff,A); ylim([0,2500]);
xlabel('time'); ylabel('frequency');

%% 2. Linear chirp - the spectrogram shows a straight line

close all;clear;clc
Fs= 200;
Amp = 1;

t = 0:1/Fs:10;

x = 1* sin (2*pi*(12-t/2).*t);   % the slope of the frequency line is ALWAYS divided by 2
XT = fftshift(fft(x));
WA =abs(XT);
f = linspace(-Fs/2,Fs/2,length(t));

%subplot(211),plot(t ,x);
%subplot(212), plot(f,WA);

okno = 512;
krok = 1;
ile = floor((length(t)-okno)/krok);
A = zeros(okno/2,ile);
okienko = hamming(okno)';

for k = 1 :ile
    st = 1+(k-1)*krok;
    xx = x(st:st + okno-1).*okienko;
    WAA =abs(fft(xx));
    A(:,k)= WAA(1:okno/2)';
end

ff = linspace(0,Fs/2,okno/2);
tt = (0:ile-1)*krok/Fs;
imagesc(tt,ff,A); ylim([0,100]);
xlabel('time'); ylabel('frequency');

%% 3. Synthetic signal built from four components + STFT

close all; clear; clc;

Fs = 50;
t = 0:1/Fs:20;

% ---- SIGNAL ----

trojkat = 1.5*(1 - abs(t-3)/2) .* (abs(t-3) <= 2);      % triangle at t = 3 s

prost = 1 * (abs(t-7) < 1);                             % rectangle at t = 7 s

harmoniczna_p = 0.1 * sin(2*pi*17*t);                   % constant 17 Hz harmonic

f_lin = linspace(11,1,length(t));                       % frequency falling from 11 to 1 Hz
harmoniczna_d = 0.75 * sin(2*pi .* f_lin .* t) .* (t >= 10);

sygnal = trojkat + prost + harmoniczna_p + harmoniczna_d;

% ---- STFT with the window length given in seconds ----

czas_okna = 2.55;
okno = floor(czas_okna * Fs)+1;
win = hamming(okno)';

krok = 1;
ile = floor((length(t)-okno)/krok);

A = zeros(okno/2, ile);

for k = 1:ile
    st = 1 + (k-1)*krok;
    segment = sygnal(st : st + okno - 1) .* win;
    W = abs(fft(segment));
    A(:,k) = W(1:okno/2);
end

ff = linspace(0, Fs/2, okno/2);
tt = (0:ile-1) / Fs;

figure;
imagesc(tt, ff, A);
