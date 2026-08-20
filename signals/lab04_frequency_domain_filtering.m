% =========================================================================
%  LAB 04 - Filtering in the frequency domain (ideal and continuous filters)
%  Source file: Signal/Cwiczenia_6.m (second part)
%
%  Filter families:
%    LP (low-pass)   - passes low frequencies
%    HP (high-pass)  - passes high frequencies
%    BP (band-pass)  /  BS (band-stop)
%    LP + HP = 1     and     BP + BS = 1
%
%  Ideal filters take only the values 0 or 1 (a component is either killed
%  or kept). Continuous filters take intermediate values and attenuate the
%  components gradually, which avoids the ringing of ideal filters.
%
%  Recipe:  XT = fftshift(fft(x))  ->  XT .* H(f)  ->  real(ifft(ifftshift(...)))
% =========================================================================

%% Test signal: rectangular pulse + 10 Hz + 16 Hz harmonics

close all; clear;clc;
Fs = 100;
t = 0 : 1/Fs : 15;
x = 3.*(abs(t-7.5)<1) + 1*sin(2*pi*10*t) + 0.75*sin(2*pi*16*t);

XT = fftshift(fft(x));
WA = abs(XT);
f = linspace(-Fs/2, Fs/2, length(x));
%subplot(211), plot(t,x);
%subplot(212), plot(f, WA,'r');

%% 1. Ideal low-pass
% LP = 1 for |f| <= f0 and 0 for |f| > f0; f0 is read off the amplitude
% spectrum - here we want to keep as much of the sinc lobe as possible

LP = 1.0 *(abs(f)<=8);      % the value 8 was read from the spectrum plot
%LP = 1 - 1.0 *(abs(f)<=8)  % the complementary high-pass
xn = real(ifft(ifftshift(LP.*XT)));
subplot(211), plot(t,x,'g', t,xn,'r');
subplot(212), plot(f, WA,'g',f,700*LP,'r');   % 700 only scales the filter for plotting

%% 2. Ideal band-stop
% BS = 1 when |f| is OUTSIDE <f0,fn) and 0 when |f| is INSIDE that band.
% The upper edge is usually placed a bit further out, because the spectrum
% of a real signal decays slowly towards +inf

BS = 1.0*(abs(f)<= 8 | abs(f) > 12.5);
xn = real(ifft(ifftshift(BS.*XT)));
subplot(211), plot(t,x,'g', t,xn,'r');
subplot(212), plot(f, WA,'g',f,700*BS,'r');

%% 3. Continuous low-pass (Butterworth)

%LP = 1./(1+(f/8).^6);
LP = 1./(1+(f/4).^8);
xn = real(ifft(ifftshift(LP.*XT)));
subplot(211), plot(t,x,'g', t,xn,'r');
subplot(212), plot(f, WA,'g',f,700*LP,'r');

%% 4. Continuous low-pass (Gaussian)

f_gauss = exp(-f.^2/(2*3^2));
xn = real(ifft(ifftshift(f_gauss.*XT)));
%subplot(211), plot(t,x,'g', t,xn,'r');
%subplot(212), plot(f, WA,'g',f,700*f_gauss,'r');
% no ringing at the edges - a Gaussian transforms into a Gaussian; the
% drawback is that the signal is attenuated very quickly

%% 5. Band-stop Butterworth - controlled by the width W and the order n

bs_butterworth = 1./(1 + (3*f./(f.*f - 10^2)).^(2*3));   % keep the exponent even
xn = real(ifft(ifftshift(bs_butterworth.*XT)));
%subplot(211), plot(t,x,'g', t,xn,'r');
%subplot(212), plot(f, WA,'g',f,700*bs_butterworth,'r');

%% 6. Band-stop built from a Gaussian notch

bs_gauss = 1 - exp(-(abs(f) - 10).^2/(2*2^2));
xn = real(ifft(ifftshift(bs_gauss.*XT)));
%subplot(211), plot(t,x,'g', t,xn,'r');
