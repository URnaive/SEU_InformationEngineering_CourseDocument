%%
% % % % % % % % % % % % % % % % % % % 
% % % % 实验作业六：综合
% % % % % % % % % % % % % % % % % % % 

%% 一
%系统传递函数
num = [2 4];
den = [1 6 15 24];
figure()
w=logspace(-2,6);
freqs(num,den,w);
n =0:0.1:10;
x = exp(-n);
y = lsim(num,den,x,n);
figure()
subplot(211);plot(n,x);xlabel('输入信号x(t)');
subplot(212);plot(n,y);xlabel('输出信号y(t)');
%  H(s)为低通

%% 二
% 时域信号
n = -50:50;
x = sinc(0.1*n);
s = cos(2*n);
f = x.*s;

%频域信号
L = max(length(x),512);
w =  -pi:2*pi/L:(pi-2*pi/L);
X = abs(fftshift(fft(x,L)));
S = abs(fftshift(fft(s,L)));
F = abs(fftshift(fft(f,L)));

figure()
subplot(321);plot(n,x,'LineWidth',2);title('A处时域波形')
subplot(322);plot(w,X,'LineWidth',2);title('A处信号幅度谱')

subplot(323);plot(n,s,'LineWidth',2);title('B处时域波形')
subplot(324);plot(w,S,'LineWidth',2);title('B处信号幅度谱')

subplot(325);plot(n,f,'LineWidth',2);title('C处时域波形')
subplot(326);plot(w,F,'LineWidth',2);title('C处信号幅度谱')

%经过H(z)系统
%时域
t = 0:100;
h = sinc(0.1*(t-50));
y = conv(f,h);
%频域
M = max(512,length(y));
w1 = -pi:2*pi/M:(pi-2*pi/M);
H = abs(fftshift(fft(h,M)));
Y = abs(fftshift(fft(y,M)));

figure()
subplot(311);plot(w1,H,'LineWidth',2);title('H(z)的幅度响应')
subplot(312);plot(y,'LineWidth',2);
axis([0 length(y) -2 2]);title('D处时域波形')
subplot(313);plot(w1,Y,'LineWidth',2);axis([-pi pi 0 20]);title('D处信号幅度谱')