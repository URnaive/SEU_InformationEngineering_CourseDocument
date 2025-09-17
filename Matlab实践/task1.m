%% 
%%一、
t = 0:0.01:10;
f = 3-exp(-t);
figure()
plot(t,f);

%
t = 0:0.01:3;
f = exp(-t).*sin(2*pi*t);
figure()
plot(t,f);
% 
t = -3:0.01:3;
f = sinc(3*t);
figure()
plot(t,f)
%
k = 0:1:40;
f = exp(-k/5);
figure()
subplot(211);stem(k,f);
subplot(212);plot(k,f);


%% 
% 二、
% 
A = [2 3 1 ; 1 1 1; 3 -1  -1];
B = [11 6 -2 ]';
root = inv(A)*B

% 
A = [1 1 0 ; 0 1 1; 1 0 1];
B = [27 33 30]';
root = inv(A)*B

%% 
% 三
%
k = -30:30;
f = k.*sin(k/3).*stepfun(k,3);
figure()
stem(k,f);

%
k = -30:30;
f=(-1).^k+(0.5).^k.*stepfun(k,0);
figure()
stem(k,f)

%% 
% 四、
% 
f1 = [1 1 1 1];
f2 = [3 2 1];
s = conv(f1,f2)
figure()
stem(s)

%
n = -20:20;
f1= stepfun(n,0);
f2 = (-0.5).^n.*stepfun(n,0);
s = conv(f1,f2)
hold on;
figure()
stem(s)

%% 
%五 
x=-3*pi:0.01:3*pi;
y1=sinc(x/pi);
y2=2*sinc(x/pi*2);
y3=3*sinc(x/pi*3);
%设置当前绘图区
figure;
%绘图
plot(x,y1,'k-x',x,y2,'r--o',x,y3,'b-+','linewidth',1);
%设置坐标轴和网格线属性
axis([-8 8 -1 4]);
grid on;
%标注图形
xlabel('x');
ylabel('y');
legend('sin(x)','sin(2x)','sin(3x)')

%%
% 六
Fs = 100;
t=-5:1/Fs:5;

f1=stepfun(t,0);
f2=sawtooth(2*pi*t,1);
f3=square(2*pi*0.2*t);
f4=sin(2*pi*0.5*t);

figure()
subplot(221);
plot(t,f1);
xlabel('t');ylabel('y1(t)');
title('阶跃信号');
grid on;axis([-5 5 -1.2 1.2]);
subplot(222);
plot(t,f2);
xlabel('t');ylabel('y2(t)');
title('三角脉冲信号');
grid on;axis([-5 5 -1.2 1.2]);
subplot(223);
plot(t,f3);
xlabel('t');ylabel('y3(t)');
title('方波信号');
grid on;axis([-5 5 -1.2 1.2]);
subplot(224);
plot(t,f4);
xlabel('t');ylabel('y4(t)');
title('正弦信号');
grid on;axis([-5 5 -1.5 1.5]);