% =========================================================================
%  LAB 07 - Cross-correlation: finding a template inside a long signal
%  Source files: Signal/Kolreacje_Transforamta.m
%                Signal/Cwiczenia_korelacje_fitracje_wzorce.m
%                Signal/Zadania_cwiczenia_finallballs.m (template sections)
%                Signal/lol.m (second part)
%  Data: data/2024_Gin_kor_1b.txt, _1c, data/testowe.dat,
%        data/2022_tsd_xcorr2.txt
%
%  How the search is done:
%    1) build the lag axis     tc = (-N+1 : N-1)/Fs,
%    2) build the template with the same sampling step dt as the signal,
%    3) xc = xcorr(x, template) and find the maximum:
%         nr = find(xc >= 0.999999*max(xc), 3, 'first');  tc(nr)
%    4) raising both vectors to a power (x.^2, x.^4, x.^8) makes the match
%       sensitive to amplitude, not only to shape,
%    5) for a Gaussian the "inverse" correlation xcorr(A-x, A-template) is
%       added, so that the height and the width of the bump also count,
%    6) if the template is defined symmetrically around 0, its half-length
%       must be added to the position that comes out of tc(nr).
% =========================================================================

%% 1. testowe.dat - triangular template, width 2.5, height 1

a = load('testowe.dat');
t = a(:,1)';
x = a(:,2)';
dt = t(2) - t(1);   % sampling step
N = length(t);
tc = (-N+1 : N-1) * dt;

plot(t,x)

tt = -1.25 : dt : 1.25;
troj = 1*(1-abs(tt)/(0.5*2.5));
xc = xcorr(x.^2,troj.^2);
nr = find(xc >= 0.99999*max(xc),3,"first");
tc(nr)
subplot(221), plot(t,x,'r',tt+6,troj,'.g');   % the 6 was read off the plot to line the template up

%% 2. testowe.dat again - template defined from 0, so no extra offset

close all;clear;clc;

a = load('testowe.dat');
t = a(:,1)';
x = a(:,2)';

dt = t(2)-t(1);
Fs = 1/dt;

N= length(t);
dlugosc_sygnalu = (N*dt)-0.002;   % length of the signal in seconds
%tc = -10 : dt : 10;              % first attempt: the lag axis read off the plot
tc = (-N+1:N-1)/Fs;               % the general formula

tt = 0:dt :2.5;
troj = 1*(1-abs(tt-1.25)./1.25);
xc = xcorr(x.^2,troj.^2);
nr = find(xc >= 0.999999* max(xc),3,'first');
tc(nr)

subplot(221), plot(t,x,'r',tt+4.75,troj,'g');

%% 3. 2024_Gin_kor_1b.txt - rectangle, triangle and Gaussian templates

close all;clear;clc;
a= load ('2024_Gin_kor_1b.txt');
t = a(:,1)';   % time in seconds
x = a(:,2)';
dt = t(2) - t(1);
N= length(t);
dlugosc_sygnalu = (N*dt)-0.01;
tc = -106 : dt : 106;

% --- rectangular template ---
tp = 0 : dt : 8;
prostokat = 0.95* ones(size(tp));
xc = xcorr(x,prostokat);
nr = find(xc == max(xc), 3, 'first');
tc(nr);

% --- triangular template ---
tt = 0: dt :10;
trojkat = 1.35.*(1-abs(tt-5)/5);
xc1= xcorr(x.^4,trojkat.^4);
nr1 = find(xc1 >= 0.999999 * max(xc1),3,'first');
tc(nr1);

% --- Gaussian template, sigma = 1.5, amplitude = 1.3 ---
% straight plus inverse correlation, so that the height and the (narrow)
% width of the bump influence the score as well
tg = -4*1.5 :dt : 4*1.5;
gauss= 1.3 * exp((-(tg).^2)/(2*(1.5)^2));
xc2 = xcorr(x,gauss) + xcorr(1.5 - x, 1.5 - gauss);
nr2 = find(xc2 > 0.999999* max(xc2), 3, 'first');
tc(nr2)+4*1.5;   % +4*sigma because the template is centred at 0
subplot(211), plot(t,x ,'r', tg+58,gauss,'.g')

%% 4. 2024_Gin_kor_1c.txt - sawtooth and Gaussian templates

close all; clear;clc;
b = load('2024_Gin_kor_1c.txt');
Fs = 50;
x = b';
N = length(x);
t = (0:N-1)/Fs;
tc = (-N+1 : N-1)/Fs;

% --- sawtooth (falling ramp) ---
tz = 0 : 1/Fs : 15;
zabki = 2 - 2*tz/15;
xc_zabki = xcorr(x.^8, zabki.^8);
nr_zabki = find(xc_zabki > 0.999999 * max(xc_zabki), 3, 'first');
tc(nr_zabki)
subplot(211), plot(t,x,'r',tz+350,zabki,'.g');

% --- Gaussian, sigma = 5, amplitude = 1.5 ---
tg = -4*5 :1/Fs : 4*5;
gauss2 = 1.5 * exp(-(tg).^2/(2*5*5));
xc_gauss = xcorr(x,gauss2) + xcorr(2-x,2-gauss2);
nr_gauss = find(xc_gauss >= 0.999999 * max(xc_gauss),3,'first')
tc(nr_gauss)+4*5
subplot(221), plot(t,x,'r',tg+410,gauss2,'.g');

%% 5. 2024_Gin_kor_1c.txt - wide triangle and wide Gaussian
%  Source: Signal/lol.m

close all;clear;clc;

a = load("2024_Gin_kor_1c.txt");

x= a(:,1)';
Fs = 50;

N = length(x);
t= 0 : 1/Fs : (N-1)/Fs;
tc = (-N+1:N-1)/Fs;

tt = 0 : 1/Fs : 40;
trojk = 1.7*(1-abs(tt-20)./20) .* (abs(tt-20)<20);
xc = 2*xcorr(x.^0.4,trojk.^0.4)+ xcorr(2-x,2-trojk);
nr = find(xc >= 0.999999999 * max(xc),3,'first');
tc(nr)

tg = -10*4 :1/Fs: 10*4;
gauss = 1.7*exp(-(tg).^2./(2*10^2));
xc1 = xcorr(x.^2,gauss.^6) + xcorr(1-x,1-gauss);
nr1 = find(xc1>= 0.999999*max(xc1),3,'first');
tc(nr1)+10*4;

subplot(211), plot(t,x,'r',tt+55,trojk,'b', tg+185,gauss,'g');
subplot(223),plot(tt,trojk,'r');
subplot(224),plot(tg,gauss,'b');

%% 6. 2022_tsd_xcorr2.txt - four templates in one signal

close all;clear;clc;

a = load("2022_tsd_xcorr2.txt");

t = a(:,1)';
x = a(:,2)';

dt = t(2)-t(1);
N = length(x);

dlugosc_sygnalu = (N*dt) - 0.01;
Fs=1/dt;
tc = (-N+1:N-1)/Fs;

% rule of thumb: to hunt for a SMALLER amplitude take a root, for a LARGER
% one take a power
% --- triangle ---
tt = 0: dt : 6;
troj= 1.4*(1-abs(tt-3)./3);
xc = xcorr(x.^2,troj.^14);
nr = find(xc >= 0.999999*max(xc),6,'first');
tc(nr)

% --- Gaussian: always defined this way, an explicit support is awkward ---
tg = -4*3 : dt : 4*3;
gauss = 1*exp(-(tg).^2/(2*3*3));
xc1 = xcorr(x,gauss) + xcorr(2-x,2-gauss);
nr1 = find(xc1 >= 0.9999999*max(xc1),3,'first');
tc(nr1)+4*3

% --- rectangle, width 8 ---
tp = 0: dt : 8;
prost = 0.95 * ones(size(tp));
xc2 = xcorr(x,prost);
nr2 = find(xc2 >= 0.999999* max(xc2),3,'first');
tc(nr2)

% --- second rectangle, width 6 ---
tp1 = 0:dt:6;
prost1 = 1.1*ones(size(tp1));
xc3 = xcorr(x,prost1);
nr3 = find(xc3>= 0.999999*max(xc3),3,'first');
tc(nr3)

subplot(211), plot(t,x);
subplot(212), plot(t,x,'r',tg+76,gauss,'b',tt+89,troj,'g',tp+36,prost,'y',tp1+45,prost1,'y');
