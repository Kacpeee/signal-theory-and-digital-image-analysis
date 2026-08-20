% =========================================================================
%  EXAM PREPARATION - signals
%  Source files: Signal/Zadania_Kolokwium_sygnalu.m
%                Signal/OSTATECZNE_CWICZENIA_PRZED_KOLOWKIUM.m
%                Signal/Zadania_cwiczenia_finallballs.m (last sections)
%
%  The exam always mixed three kinds of questions:
%    1) synthesise a signal from given components and remove one of them,
%    2) denoise a measured series and report the L2 score,
%    3) locate a template inside a long signal with cross-correlation.
% =========================================================================

%% Task 1 - build the signal and remove the 27 Hz component
% components: triangle (t=2), Gaussian (t=7), 27 Hz with growing amplitude,
% 10 Hz, uniform noise

Fs=200;
t = 0 : 1/Fs : 10;

z = linspace(0.7,1.0,length(t));

x = 1*(1-abs(t-2)/0.5).*(abs(t-2)<0.5) + 0.75*exp(-(t-7).^2/(2*0.5*0.5)) + z.* sin(2*pi*27.*t) + 0.5*sin(2*pi*10.*t)+ 0.1*rand(size(t));

XT = fftshift(fft(x));
WA = abs(XT);

f = linspace(-Fs/2,Fs/2,length(t));

BS = 1./(1+(3*f./(f.*f-27^2)).^(2*3));   % band-stop centred at 27 Hz, width 3, order 3
xn = real(ifft(ifftshift(BS.*XT)));

figure;
subplot(211), plot(t,x,'g', t,xn,'r');
subplot(212), plot(f, WA,'g',f,20*BS,'r');

figure;
subplot(221), plot(t,1*(1-abs(t-2)/0.5).*(abs(t-2)<0.5));
title('a) Triangle');

subplot(222), plot(t, 0.75*exp(-(t-7).^2/(2*0.5*0.5)));
title('b) Gaussian');

subplot(223), plot(t, z.*sin(2*pi*27*t));
title('c) 27 Hz');

subplot(224), plot(t, 0.5*sin(2*pi*10*t));
title('d) 10 Hz');

%% Task 1b - the same exercise written component by component

close all; clear; clc;

Fs =200;
t = 0 : 1/Fs : 10;

N=length(t);
z = linspace(0.7,1.0,N);

trojk = 1*(1-abs(t-2)./0.5) .* (abs(t-2)<0.5);

harmoniczna_p = z.* sin(2*pi*27.*t);

harmoniczna_d = 0.5 *sin(2*pi*10.*t);

szum_gaussowski = 0.1.*(randn(size(t)));

sygnal = trojk + harmoniczna_d + harmoniczna_p + szum_gaussowski;

plot(t,sygnal);

XT =  fftshift(fft(sygnal));
WA = abs(XT);
f = linspace(-Fs/2,Fs/2,N);

BS= 1./(1+(4*f./(f.*f-27^2)).^(2*3));   % the same notch, width 4 this time

sygnal_minus_c = ifft(ifftshift(XT.*BS));

%subplot(211), plot(f,WA/max(WA),'g',f,BS,'r');

figure
subplot(211), plot(t,sygnal,'b',t,sygnal_minus_c,'r');

figure
subplot(2,2,1), plot(t,trojk);
subplot(2,2,2), plot(t,harmoniczna_p);
subplot(2,2,3), plot(t,harmoniczna_d);
subplot(2,2,4), plot(t,szum_gaussowski);

%% Task 2 - denoise 2024_Gin_szum_1c.txt and report L2

close all; clear; clc;
a = load("2024_Gin_szum_1c.txt");

t = a(:,1)';
x = a(:,2)';
xs = a(:,3)';

% quality function
L2 = @(x,y,N)(sqrt((100/N)*sum((x-y).^2)));
N=length(t);

XT = fftshift(fft(xs));
WA =abs(XT);
Fs = 1/(t(2)-t(1));

f = linspace(-Fs/2, Fs/2,length(t));
BS = 1./(1+(f/500).*2);

xs = real(ifft(ifftshift(BS.*XT)));

okno = 11;

 LP=fspecial('gaussian',[1,okno],okno/11);
 y = conv(xs,LP,'same');
 L2(x,y,N)

subplot(212), plot(f,WA, 'r', f, 120*BS, 'g');

% window sweep
min_oc = Inf;
for okno = 3 :2: 201
    % Gaussian average
    LP = fspecial('gaussian',[1,okno],okno/6);
    y = conv(xs,LP,'same');
    oc = L2(x,y,N);
    if oc<min_oc
        min_oc = oc;
        disp(['avg, window = ', int2str(okno)]);
    end
    % median
     y=medfilt1(xs,okno);
     oc=L2(x,y,N);
     if oc<min_oc
        min_oc = oc;
        disp(['med, window = ', int2str(okno)]);
     end
     % Wiener
     y = wiener2(xs, [1,okno]);
     oc = L2(x,y,N);
    if oc<min_oc
        min_oc = oc;
        disp(['wiener2, window = ', int2str(okno)]);
    end
    % Savitzky-Golay
    y = sgolayfilt(xs,5,okno+4);
    oc = L2(x,y,N);
    if oc<min_oc
        min_oc = oc;
        disp(['sgolay, window = ', int2str(okno)]);
    end
end
disp(min_oc)

y=medfilt1(xs,21);   % the vector handed in

%subplot(211), plot(t,x,'r',t,y,'g');

%% Task 3 - denoise 2024_Gin_szum_1a.txt with a chain of sgolay filters

close all; clear; clc;

a = load('2024_Gin_szum_1a.txt');

t = a(:,1)';
x = a(:,2)';
xs = a(:,3)';

N= length(t);
dt = t(2)-t(1);
Fs=1/dt;

L2 = @(x,y,N)(sqrt((100/N)*sum((x-y).^2)));

XT =  fftshift(fft(xs));
WA = abs(XT);
f = linspace(-Fs/2,Fs/2,N);

BS= 1./(1+(1*f./(f.*f-23^2)).^(2*4));

xs = ifft(ifftshift(XT.*BS));

%subplot(211), plot(f,WA/max(WA),'g',f,BS,'r');

%xs =medfilt1(xs,7);
%xs = wiener2(xs,[1,11]);
%xs = sgolayfilt(xs,3,15);
xs = sgolayfilt(xs,3,79);   % long window first, then shorter ones
xs = sgolayfilt(xs,3,51);
xs = sgolayfilt(xs,3,31);
xs =medfilt1(xs,3);
L2(x,xs,N)

min_oc = Inf;
for okno = 3:2:201
    LP = fspecial('gaussian',[1,okno],okno/4);
    y= conv(xs,LP,'same');
    oc = L2(x,y,N);
    if oc < min_oc
        min_oc = oc;
        disp(['gauss, window =', int2str(okno)])
    end
      y= medfilt1(xs,okno);
    oc = L2(x,y,N);
    if oc < min_oc
        min_oc = oc;
        disp(['medfilt, window =', int2str(okno)])
    end
    y= wiener2(xs,[1,okno]);
    oc = L2(x,y,N);
    if oc < min_oc
        min_oc = oc;
        disp(['wiener, window =', int2str(okno)])
    end
    y= sgolayfilt(xs,3,okno+4);
    oc = L2(x,y,N);
    if oc < min_oc
        min_oc = oc;
        disp(['sgolay, window =', int2str(okno)])
    end
end

disp(min_oc)

%figure
%subplot(211), plot(t,x,'r', t,xs,'g')

%% Task 4 - denoise dem_201.txt (very low cut-off, Fs = 500)

close all; clear; clc;

a = load("dem_201.txt");

x = a(:,1)';
xs = a(:,2)';

Fs = 500;
N = length(x);
t = 0 : 1/Fs : (N-1)/Fs;

w = mean(xs);
f = linspace(-Fs/2, Fs/2, N);

XT = fftshift(fft(xs));
WA = abs(XT);

%plot(t,x);

BS = 1./(1+(f.*0.1./(f.^2-(0.2)^2)).^8);

xs = real(ifft(ifftshift(BS .* XT)));

subplot(211), plot(t,x,'g', t,xs,'r');
subplot(212), plot(f, WA/max(WA),'g',f,BS,'r');

L2 = @(x,y,N)(sqrt(((1./N).*sum((x-y).^2))));

min_oc = Inf;
for okno = 3 :2: 1000
    LP = fspecial('gaussian',[1,okno],okno/6);
    y = conv(xs,LP,'same');
    oc = L2(x,y,N);
    if oc<min_oc
        min_oc = oc;
        disp(['avg, window = ', int2str(okno)]);
    end
     y=medfilt1(xs,okno);
     oc=L2(x,y,N);
     if oc<min_oc
        min_oc = oc;
        disp(['med, window = ', int2str(okno)]);
     end
     y = wiener2(xs, [1,okno]);
     oc = L2(x,y,N);
    if oc<min_oc
        min_oc = oc;
        disp(['wiener2, window = ', int2str(okno)]);
    end
    y = sgolayfilt(xs,5,okno+4);
    oc = L2(x,y,N);
    if oc<min_oc
        min_oc = oc;
        disp(['sgolay, window = ', int2str(okno)]);
    end
end
disp(min_oc)

y=sgolayfilt(xs,5,83);   % the vector handed in

subplot(211), plot(t,x,'r',t,y,'g');

%% Task 5 - template matching in 2022_tsd_xcorr2.txt

close all; clear; clc;

a= load('2022_tsd_xcorr2.txt');

t = a(:,1)';
x = a(:,2)';
dt = t(2)-t(1);
Fs=1/dt;

N = length(t);

tc = (-N+1:N-1)/Fs;

tt= 0 : dt : 6;
troj = 1.4.*(1-abs(tt-3)/3) .* (abs(tt-3)<3);
xc = xcorr(x.^2,troj.^2) + xcorr(1.5-x,1.5-troj);
nr = find(xc >= 0.999999*max(xc),3,'first');
tc(nr)

tg = -4*3 : dt : 4*3;

% the Gaussian template was left unfinished in the original file:
% gauss = 1*exp(-(tg).^2/(2*3*3));   % <- how it should look

subplot(211), plot(t,x,'b',tt+89,troj,'y');

%% Task 6 - sample exam problem 3.14 (remove the 17 Hz chirp-free harmonic)

close all;clear;clc;

Fs = 125;
t = -10 : 1/Fs : 15;
z = linspace(7,2,length(t));
l=linspace(0.7,0.2,length(t));
trojkat = (pi/3) * (1-abs(t+4)./(3.5)) .* (abs(t+4)<3.5);
gauss = 1.25 * exp(-(t-6).^2./(2*2*sqrt(3)*2*sqrt(3)));
harmoniczna_p = 0.65.* sin(2*pi.*(-3.5).*t./2);
harmoniczna_d = l.*sin(2*pi*17*t) .* (t>=0);
szum = -0.1 + (0.2)*rand(size(t));

sygnal = trojkat + gauss + harmoniczna_d + harmoniczna_p + szum;

f = linspace(-Fs/2,Fs/2,length(sygnal));
XT = fftshift(fft(sygnal));
WA = abs(XT);

PG = 1-(exp(-(abs(f)-17).^2./(2*2*2)));   % Gaussian notch at 17 Hz

sygnal_poprawiony = real(ifft(ifftshift(XT.*PG)));

figure
subplot(211), plot(t,sygnal,'g',t,sygnal_poprawiony,'r');
subplot(212), plot(f,WA/max(WA),'g',f,PG,'r');

figure
subplot(2,2,1), plot(t,trojkat);
subplot(2,2,2), plot(t,gauss);
subplot(2,2,3), plot(t,harmoniczna_p);
subplot(2,2,4), plot(t,harmoniczna_d);
