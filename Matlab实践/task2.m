%% 
% 一、

Ts = 0.05;
Fs = 1/Ts;
t = -10:Ts:10;
y = cos(3*pi*t);
L = length(y);%做傅里叶变换的点数
f1 = 0:Fs/L:Fs-Fs/L;%正频率的谱
f2 = -Fs/2+Fs/L:Fs/L:Fs/2;%%正、负频率的谱
Y1 = fft(y,L);%傅里叶变换，频率为正频率
Y2 = fftshift(Y1);%通过该命令，可以将谱转换到正、负频率

figure()
subplot(411);plot(t,y);
title('时域波形');
subplot(412);plot(f1,abs(Y1));
title('幅度谱(正频率)');
subplot(413);plot(f2,abs(Y2));
title('幅度谱');
subplot(414);plot(f2,angle(Y2));
title('相位谱');


%
t = -10:Ts:10;%定义的时间段
y = sinc(t);%根据时间段进行赋值
L = length(y);%做傅里叶变换的点数
f1 = 0:Fs/L:Fs-Fs/L;%正频率的谱
f2 = -Fs/2+Fs/L:Fs/L:Fs/2;%%正、负频率的谱
Y1 = fft(y,L);%傅里叶变换，频率为正频率
Y2 = fftshift(Y1);%通过该命令，可以将谱转换到正、负频率

figure()
subplot(411);plot(t,y);
title('时域波形');
subplot(412);plot(f1,abs(Y1));
title('幅度谱(正频率)');
subplot(413);plot(f2,abs(Y2));
title('幅度谱');
subplot(414);plot(f2,angle(Y2));
title('相位谱');

%
Ts = 0.2;
Fs = 1/Ts;
n1= -3:Ts:0;
n2 = 0.2:Ts:3;
f1 = n1+3;
f2 = -n2+3;
y = [f1,f2];

L = 1024;%做傅里叶变换的点数
f1 = 0:Fs/L:Fs-Fs/L;%正频率的谱
f2 = -Fs/2+Fs/L:Fs/L:Fs/2;%%正、负频率的谱

Y1 = fft(y,L);%傅里叶变换，频率为正频率
Y2 = fftshift(Y1);%通过该命令，可以将谱转换到正、负频率

figure()
subplot(411);plot([n1,n2],y);
title('时域波形');
subplot(412);plot(f1,abs(Y1));
title('幅度谱(正频率)');
subplot(413);plot(f2,abs(Y2));
title('幅度谱');
subplot(414);plot(f2,angle(Y2));
title('相位谱');


%% 
% 二
x =[1 2 3 4 5 6 6 5 4 3 2 1 ];
L = 100;
w = 2*pi/L*(0:L-1);
y=fftshift(fft(x,L));
figure();
subplot(211);stem(x);title('时域波形');
subplot(212);plot(w,abs(y));title('幅度谱');

%% 
% 三
% 
b = 1;
a = [1 1];
figure();
freqz(b,a);

 % 
num = [2 0];
den = [1 sqrt(2) 1];
figure()
freqs(num,den);

% 
b = conv([1 1],[1 1]); 
a = [1 0 0.61];
figure()
freqz(b,a)

%
z = [ 1 2]';
p = [-1 -2]';
k=3;
w= logspace(-1,2);
[num den]=zp2tf(z,p,k);
figure()
freqs(num,den,w)

%% 
% 四
% 频率设置
a = 0.1;
n = 0:128;
L = 1024;
frequencies = [0.06, 0.3]; % 两个不同的频率

figure;
%原指数衰减信号的时域波形和频谱
% 生成衰减正弦信号
x = exp(-a*n);

% 频谱计算
X = fftshift(fft(x,L));
f_fft = (-L/2:L/2-1)/L; % 频率范围 
magnitude = abs(X);
subplot(321);
plot(n, x,'linewidth',2);
xlabel('n');
ylabel('幅值');
title('指数衰减时域波形');

subplot(322);plot(f_fft, magnitude,'linewidth',3);
title('指数衰减时域波形');
xlabel('频率');
ylabel('幅值');
 xlim([0 0.5]); % 限制x轴范围
grid on;

for i = 1:length(frequencies)
    f = frequencies(i);

    % 生成衰减正弦信号
    x = exp(-a * n) .* sin(2 * pi * f * n);

    % 时域波形
    subplot(3, 2, 2*i+1);
    plot(n, x,'linewidth',3);
    title(['时域波形f = ', num2str(f)]);
    xlabel('n');
    ylabel('幅值');
    grid on;

    % 频谱计算
    Y = fftshift(fft(x,L));
    f_fft = (-L/2:L/2-1)/L; % 频率范围
    magnitude = abs(Y);

    % 频谱图
    subplot(3, 2, 2*i + 2);
    plot(f_fft, magnitude,'linewidth',2);
    title(['频谱f = ', num2str(f)]);
    xlabel('频率');
    ylabel('幅值');
    xlim([0 0.5]); % 限制x轴范围，即显示正频谱的幅度谱
    grid on;
end


% 这题频谱差异就在于频谱主瓣的位置发生变化，因为sin(2πfn)的作用是进行频谱搬移
% f较小时，主瓣在低频区域，f较大时，主瓣在高频区域
% 频域主瓣宽度不发生变化
