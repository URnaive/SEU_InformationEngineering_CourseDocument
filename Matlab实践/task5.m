close all
clear all
clc

%%
% % % % % % % % % % % % % % % % % % % 
% % % % 实验作业五：信号调制与解调
% % % % % % % % % % % % % % % % % % % 
%% 
% 一
Ts = 0.02;%采样间隔
Fs = 50;%采样率
t = -2:Ts:2;
L = max(length(t),1024);%FFT变换点数
x = cos(2*pi*t);  %原始信号
X = fftshift(fft(x,L));%原始信号频谱
y = x.*cos(20*pi*t);%调制信号
Y = fftshift(fft(y,L));
z = y.*cos(20*pi*t);%解调信号
Z = fftshift(fft(z,L));

f = -Fs/2+Fs/L:Fs/L:Fs/2;%频率范围
figure()
subplot(411);plot(t,x,'linewidth',1);xlabel('采样点');title('调制信号时域波形')
subplot(412);plot(f,abs(X),'linewidth',1);xlabel('频率：Hz');title('原始信号幅度谱')
subplot(413);plot(f,abs(Y),'linewidth',1);xlabel('频率：Hz');title('调制信号幅度谱')
subplot(414);plot(f,abs(Z),'linewidth',1);xlabel('频率：Hz');title('解调信号幅度谱')

%% 
% 二
Ts = 0.01;
Fs = 1/Ts;
t = 0:Ts:10;
e = sinc(t-5);
h = cos(2*pi*40*t);
x = e.*h;
y = x.*h;
num = 10;
den = [1 10];
z = lsim(num,den,y,t);
figure()
subplot(411);plot(t,e,'LineWidth',1);
subplot(412);plot(t,x,'LineWidth',1);
subplot(413);plot(t,y,'LineWidth',1);
subplot(414);plot(t,z,'LineWidth',1);

L= length(e);
f = -Fs/2+Fs/L:Fs/L:Fs/2;%频率范围
% w = 2*pi*(-L/2:L/2-1)/L;

figure()
subplot(411);plot(f,abs(fftshift(fft(e))),'LineWidth',1);
subplot(412);plot(f,abs(fftshift(fft(x))),'LineWidth',1);
subplot(413);plot(f,abs(fftshift(fft(y))),'LineWidth',1);
subplot(414);plot(f,abs(fftshift(fft(z))),'LineWidth',1);

w2 = logspace(-1,2);
figure()
freqs(num,den,w2);



%% 
% 三
Ts = [0.2  0.05];
for i=1:2
    t = -1:Ts(i):1;
    Fs = 1/Ts(i);
    L = max(length(t),1024);
    f = -Fs/2+Fs/L:Fs/L:Fs/2;%频率范围
    y = sinc(10*t);
    Y = abs(fftshift(fft(y,L)));
    figure()    
    subplot(211);stem(t,y,'filled','linewidth',1); 
    title(['The sampling time is  ', num2str(Ts(i))]);
    subplot(212);plot(f,Y,'linewidth',1);
end