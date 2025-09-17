close all
clear all
clc


%%
% % % % % % % % % % % % % % % % % % % % % % % 
% % % 实验作业四: 系统响应
% % % % % % % % % % % % % % % % % % % % % % % 
%% 一、
% (1)
t=0:0.01:5;
e=sin(2*t)+cos(5*t);

num = [3 20 10];
den = [1 2 5 ];
[a b c d] = tf2ss(num,den);
% 初始状态的求解
% x0 = inv([c*a;c])*[ y'(0)  y(0)]'
x0 = inv([c*a;c])*[2 1]'
sys =ss(a,b,c,d);
y1 = initial(sys,x0,t);

y2 = lsim(sys,e,t);
y3 = lsim(sys,e,t,x0);
figure()
subplot(311);plot(y1,'r','linewidth',1),title('零输入响应')
subplot(312);plot(y2,'r','linewidth',1),title('零状态响应')
subplot(313);plot(y3,'r','linewidth',1),title('全响应');
hold on
% stem(y1+y2,'g')


%% 二
num = 1;
den = [1 1 1 0];
t = 0:0.05:10;
h1 = impulse(num,den,t);
h2 = step(num,den,t);
figure()
plot(t,h1)
title('冲激和阶跃响应')
hold on
plot(t,h2)

t = 0:0.05:10;
x = sin(t);
y = lsim(num,den,x,t);
figure()
plot(t,y)
title('零状态响应')
%% 
% 三
%
num = [1 3];
den = [1 2 2];
t = 0:40;
figure()
step(num,den,t);

%% 
% 四
b = [0 0 1];
a = [1 -1 0.25];
n = 0:1:50;
x = exp(-n/7).*(stepfun(n,0)-stepfun(n,40));
y = filter(b,a,x);
figure()
% subplot(311);stem(n,x);title('输入信号')
subplot(211);impz(b,a,n);
subplot(212);stem(n,y);title('对指数衰减信号的响应')

%% 
% 五
b = [ 0, 2 -0.3];
a = conv([1 -0.1],[1 -0.2]);
figure()
zplane(b,a);
n = 0:10;
y = 2*impz(b,a,n);
figure()
stem(n,y)
y(1:8)
%该离散系统的传递函数为：H(z)=(2*z^-1-0.3z^-2)/(1-0.3*z^-1+0.02*z^-2)