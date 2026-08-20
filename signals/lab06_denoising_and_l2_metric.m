% =========================================================================
%  LAB 06 - Denoising a measured signal, scored with the L2 metric
%  Source files: Signal/Zajecia_7.m (sections 3-4)
%                Signal/Zadania_cwiczenia_finallballs.m (first sections)
%                Signal/trzy_dziewiec.m
%                Signal/odszuamniae_ostanie_podjescie.m, Signal/lol.m (variants)
%  Data: data/2024_Gin_szum_1a.txt, _1b, _1c, data/2022_tsd_hrm1.txt,
%        data/dem_201.txt
%
%  The noise files carry: col 1 = time, col 2 = clean signal,
%  col 3 = noisy signal. The task is to bring the noisy signal as close as
%  possible to the clean one and to prove it with the L2 score.
%
%  Working recipe:
%    1) look at the amplitude spectrum of the noisy signal,
%    2) kill the dominant noise band in the frequency domain (BS / LP),
%    3) smooth what is left in the time domain
%       (Gaussian conv / medfilt1 / wiener2 / sgolayfilt),
%    4) sweep the window length in a loop and keep the best L2.
%
%  Notes from the class:
%    - even windows behave worse than odd ones, so the sweep is 3:2:201,
%    - sgolayfilt likes long windows; okno+4 is used because the window
%      must be longer than the polynomial order,
%    - the answer to hand in is ONE filtered vector, not the search loop.
% =========================================================================

%% A. 2022_tsd_hrm1.txt - low-pass + median + window search

close all;clear;clc;

a = load("2022_tsd_hrm1.txt");
x = a(:,1)';
xs = a(:,2)';

Fs = 200;

N = length(x);
t = 0 : 1/Fs :(N-1)/Fs;
w = mean(x);

L2= @(x,y,N)(sqrt(1./N.*sum((x-y).^2)));

f = linspace(-Fs/2,Fs/2,N);
XT = fftshift(fft(xs));
WA = abs(XT);

% a small library of filter shapes to choose from
BS= 1./(1+(14*f./(f.*f-80^2)).^4);        % band-stop around 80 Hz
LP = 1./(1+(f/30).^(2*3));                % low-pass, cut-off 30 Hz
fg = exp(-f.^2/(2*3^2));                  % Gaussian low-pass
HG = exp(-(abs(f)-0.04).^2./(2*0.02^2));  % narrow Gaussian band-pass

xs = real(ifft(ifftshift(XT.*LP)));

subplot(211), plot(t,x,'g', t,xs,'r');
subplot(212), plot(f, WA/max(WA),'g',f,LP,'r');

xs = medfilt1(xs,19);

min_oc =Inf;
for okno =3:2:201

     % ---- Gaussian ----
     LP = fspecial('gaussian', [1,okno], okno/4);
     y = conv(xs,LP,'same');
     oc = L2(x,y,N);
     if oc < min_oc
         min_oc = oc;
         disp(['Gaussian, window = ', int2str(okno)])
     end

     % ---- Median ----
     y = medfilt1(xs,okno);
     oc = L2(x,y,N);
     if oc < min_oc
         min_oc = oc;
         disp(['Median, window = ', int2str(okno)])
     end

     % ---- Wiener ----
     y = wiener2(xs,[1,okno]);
     oc = L2(x,y,N);
     if oc < min_oc
         min_oc = oc;
         disp(['Wiener, window = ', int2str(okno)])
     end

     % ---- Savitzky-Golay ----
     y = sgolayfilt(xs,3,okno+4);
     oc = L2(x,y,N);
     if oc<min_oc
        min_oc = oc;
        disp(['sgolay, window = ', int2str(okno)]);
     end
end

%y = sgolayfilt(xs,3,39);

disp(min_oc)

%plot( t,y,'r', t,x,'g');

%% B. 2024_Gin_szum_1a.txt - band-stop at 22 Hz + Savitzky-Golay

close all;clear;clc;

a = load("2024_Gin_szum_1a.txt");

t = a(:,1)';
x = a(:,2)';
xs = a(:,3)';
N = length(t);
L2 = @(x,y,N)(sqrt((100./N).*sum((x-y).^2)));

dt = t(2)-t(1);

%plot(t,xs)
Fs = 1/dt;

f = linspace(-Fs/2,Fs/2,N);

XT = fftshift(fft(xs));
WA = abs(XT);

BS = 1./(1+(f.*2./(f.^2-22^2)).^2);

xs = real(ifft(ifftshift(XT.*BS)));

%subplot(211), plot(t,x,'g',t,xs,'r');
subplot(212), plot(f,WA/max(WA),'g',f,BS,'r');

xs= sgolayfilt(xs,6,181);

%LP = fspecial('gaussian',[1,9],9/2);
%xs = conv(xs, LP,'same');

oc_min = Inf;
for okno = 3:2:401
    LP = fspecial('gaussian',[1,okno],okno/2);
    y = conv(xs, LP,'same');
    oc = L2(x,y,'same');   % NOTE: 'same' is passed instead of N - left as written
    if oc < oc_min
       oc_min = oc;
       disp(['conv, window =', int2str(okno)]);
    end
    y = medfilt1(xs,okno);
    oc = L2(x,y,N);
    if oc < oc_min
       oc_min = oc;
       disp(['medfilt1, window =', int2str(okno)]);
    end
    y = wiener2(xs, [1,okno]);
    oc = L2(x,y,N);
    if oc < oc_min
       oc_min = oc;
       disp(['wiener2, window =', int2str(okno)]);
    end
    y = sgolayfilt(xs,6,okno+4);
    oc = L2(x,y,N);
    if oc < oc_min
       oc_min = oc;
       disp(['sgolay, window =', int2str(okno)]);
    end
end

L2(x,xs,N)

%disp(oc_min)
subplot(211), plot(t,x,'r',t,xs,'g');

%% C. 2024_Gin_szum_1b.txt - the reference exercise done in class

close all;clear;clc;
a=load('2024_Gin_szum_1b.txt');
% col 1: time, col 2: clean signal, col 3: noisy signal
t = a(:,1)';
x = a(:,2)';
xs = a(:,3)';

% quality function: arguments in the first bracket, formula in the second
L2 = @(x,xod,N)(100*sqrt(sum((x-xod).^2)/N));
okno = 21;   % even windows give larger errors than odd ones - avoid them
N = length(t);
XT = fftshift(fft(xs));
%XT = fftshift(fft(x-xs));
WA=abs(XT);
Fs = 1/(t(2)-t(1));
f = linspace(-Fs/2,Fs/2,N);

%BS = 1 ./ (1+(15*f./(f.^2 - 21^2)).^8);   % the typical exam-style band-stop
BS = 1./(1+(f/17).^8);
%BS = 1./(1+(f/555).^8);
xs = real(ifft(ifftshift(BS .* XT)));
subplot(212), plot(f,WA);
%subplot(211), plot(t, xs-x);
subplot(211), plot(t, xs);

L2(x,xs,N)

% single filters, tried one by one before the sweep:
% %Gaussian average
% LP = fspecial('gaussian',[1,okno],okno/6);
% xod = conv(xs,LP,'same');
% L2(x,xod,N)
%
% %median
% xod=medfilt1(xs,okno);
% L2(x,xod,N)
%
% %Wiener
% xod=wiener2(xs, [1,okno]);
% L2(x,xod,N)
%
% %Savitzky-Golay
% xod = sgolayfilt(xs,5,okno);
% L2(x,xod,N)

% the goal was to push L2 below 3 - hence the sweep below
min_oc = Inf;
for okno = 3 : 2 : 201
    LP = fspecial('gaussian',[1,okno],okno/6);
    xod = conv(xs,LP,'same');
    oc = L2(x,xod,N);
    if oc<min_oc
        min_oc=oc;
        disp(['avg, window = ', int2str(okno)]);
    end

    xod=medfilt1(xs,okno);
    oc=L2(x,xod,N);
    if oc<min_oc
        min_oc=oc;
        disp(['med, window = ', int2str(okno)]);
    end
    xod=wiener2(xs, [1,okno]);
    oc=L2(x,xod,N);
    if oc<min_oc
        min_oc=oc;
        disp(['wiener, window = ', int2str(okno)]);
    end
    xod = sgolayfilt(xs,5,okno+4);   % sgolay likes long windows; +4 because the
    oc=L2(x,xod,N);                  % window must be longer than the polynomial order
    if oc<min_oc
        min_oc=oc;
        disp(['sgolay, window = ', int2str(okno)]);
    end
end
disp(min_oc)
subplot(211), plot(t,xs,'g',t,x,'r');

% the sweep pointed at sgolay with window 137, so the vector handed in was
% xod = sgolayfilt(xs,4,137+24) - the for loop itself is not the answer

%% C-variant. 2024_Gin_szum_1b.txt - second attempt, different pre-filter
%  Source: Signal/odszuamniae_ostanie_podjescie.m

close all;clear;clc;
a = load('2024_Gin_szum_1b.txt');

t = a(:,1)';
x = a(:,2)';
xs = a(:,3)';
N = length(t);
dt = t(2)-t(1);
Fs=1/dt;

L2 = @(x,y,N)(100*sqrt((1/N)*sqrt(sum((x-y).^2))));
w = mean(xs);

XT = fftshift(fft(xs));
WA =abs(XT);

f = linspace(-Fs/2,Fs/2,N);
plot(t,xs);
BS = 1./(1+((f.*1)./(f.^2-21^2)).^(2*3));
%BTD= 1-(1./(1+(f./1).^(2*2)));
%GD = exp(-(abs(f)-1)./(2*2^2));
xs = real(ifft(ifftshift(XT.*BS)));
%xs = wiener2(xs,[1,3]);
%xs = medfilt1(xs,103);
xs =sgolayfilt(xs,3,107);
%xs=medfilt1(xs,3);
subplot(211),plot(t,x,'b',t,xs,'r');
subplot(212),plot(f,WA/max(WA),'g',f,BS,'r');

%% D. 2024_Gin_szum_1c.txt - median filtering wins here

close all;clear;clc;
a=load('2024_Gin_szum_1c.txt');
t = a(:,1)';
x = a(:,2)';
xs = a(:,3)';
plot(t,xs)

L2 = @(x,yod,N)(1000/N*sqrt(sum((x-yod).^2)));
okno = 10;
N = length(t);
XT = fftshift(fft(xs));
WA=abs(XT);
Fs = 1/(t(2)-t(1));
f = linspace(-Fs/2,Fs/2,N);

BS = 1./(1+(f/17).^8);
xs = real(ifft(ifftshift(BS .* XT)));
subplot(212), plot(f,WA);
subplot(211), plot(t, xs, 'g', t,x,'r');

min_oc = Inf;
for okno = 3 : 2 : 201
    LP = fspecial('gaussian',[1,okno],okno/6);
    yod = conv(xs,LP,'same');
    oc = L2(x,yod,N);
    if oc<min_oc
        min_oc=oc;
        disp(['avg, window = ', int2str(okno)]);
    end

    yod=medfilt1(xs,okno);
    oc=L2(x,yod,N);
    if oc<min_oc
        min_oc=oc;
        disp(['med, window = ', int2str(okno)]);
    end
    yod=wiener2(xs, [1,okno]);
    oc=L2(x,yod,N);
    if oc<min_oc
        min_oc=oc;
        disp(['wiener, window = ', int2str(okno)]);
    end
    yod = sgolayfilt(xs,5,okno+4);
    oc=L2(x,yod,N);
    if oc<min_oc
        min_oc=oc;
        disp(['sgolay, window = ', int2str(okno)]);
    end
end
disp(min_oc)
subplot(211), plot(t,xs,'g',t,x,'r');

% the shape shown by the lecturer - two notches combined with min()
Bs = 1./(1+(1*f./(f.^2-35^2)).^8);
BS = min(BS, 1./(1+(1*f./(f.^2-41^2)).^8));
% plotted as 300*BS in the lower subplot
% ... and the vector he handed in:
yod = wiener2(medfilt1(xs,11), [1,11]);

%% D-variant. 2024_Gin_szum_1c.txt - Gaussian notch at 35.1 Hz
%  Source: Signal/lol.m

close all;clear;clc;
a = load("2024_Gin_szum_1c.txt");

t = a(:,1)';
x= a(:,2)';
xs = a(:,3)';
N = length(t);

L2 = @(x,y,N)((1000/N).*sqrt(sum((x-y).^2)));

dt = t(2)-t(1);
Fs= 1/dt;

XT = fftshift(fft(xs));
WA = abs(XT);

f = linspace(-Fs/2,Fs/2,N);
sigma=2;
BS = (1./(1+(f.*2./(f.^2-22^2)).^2));
GD = exp(-f.^2./(2*2).^2);
PG = 1-exp(-(abs(f)-35.1).^2/(2*sigma^2));

xs = real(ifft(ifftshift(XT.*PG)));
subplot(211), plot(f,WA/max(WA),'g', f, PG,'r');

xs = medfilt1(xs,3);
xs = sgolayfilt(xs,5,7);

%% E. dem_201.txt - band-stop at 85 Hz, final answer: sgolayfilt(xs,3,49)
%  Source: Signal/trzy_dziewiec.m

close all;clear;clc;
a = load("dem_201.txt");
x = a(:,1)';
xs = a(:,2)';
Fs = 200;
N = length(x);
t = 0 : 1/Fs :(N-1)/Fs;
w = mean(x);
L2= @(x,y,N)(sqrt(1./N.*sum((x-y).^2)));
f = linspace(-Fs/2,Fs/2,N);
XT = fftshift(fft(xs));
WA = abs(XT);
BS= 1./(1+(4*f./(f.*f-85^2)).^22);
%BS= 1./(1+(3.7*f./(f.*f-84.7^2)).^22);   % variant tried in another attempt
LP = 1./(1+(f/30).^(2*3));
%LP = 1./(1+(f/60).^(2*3));               % ... together with this cut-off
fg = exp(-f.^2/(2*3^2));
HG = exp(-(abs(f)-0.04).^2./(2*0.02^2));
xs = real(ifft(ifftshift(XT.*BS)));
subplot(211), plot(t,x,'g', t,xs,'r');
subplot(212), plot(f, WA/max(WA),'g',f,BS,'r');
xs = medfilt1(xs,3);
min_oc =Inf;
for okno =3:2:201

     % ---- Gaussian ----
     LP = fspecial('gaussian', [1,okno], okno/4);
     y = conv(xs,LP,'same');
     oc = L2(x,y,N);
     if oc < min_oc
         min_oc = oc;
         disp(['Gaussian, window = ', int2str(okno)])
     end
     % ---- Median ----
     y = medfilt1(xs,okno);
     oc = L2(x,y,N);
     if oc < min_oc
         min_oc = oc;
         disp(['Median, window = ', int2str(okno)])
     end
     % ---- Wiener ----
     y = wiener2(xs,[1,okno]);
     oc = L2(x,y,N);
     if oc < min_oc
         min_oc = oc;
         disp(['Wiener, window = ', int2str(okno)])
     end
    y = sgolayfilt(xs,3,okno+4);
    oc = L2(x,y,N);
    if oc<min_oc
        min_oc = oc;
        disp(['sgolay, window = ', int2str(okno)]);
    end
end
disp(min_oc)
y = sgolayfilt(xs,3,49);
oc_finall = L2(x,y,N)
plot( t,y,'r', t,x,'g');
