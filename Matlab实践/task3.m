close all
clear all
clc

%%
% % % % % % % % % % % % % % % % % % % % % % % 
% % % 实验作业三: 零极点与系统稳定性
% % % % % % % % % % % % % % % % % % % % % % % 
%% 
% 一、
% 
num = [0 1];
den = [1 1];
sys = tf(num,den);
figure()
pzmap(sys);

%
num = [10  10];
den = [1 0];
sys = tf(num,den);
figure()
pzmap(sys);
%
num = 10;
den = [1 -5 0];
sys = tf(num,den);
figure()
pzmap(sys);

%% 
% 二、
% 
num = conv([1,-1],[1 -2])*3;
den = conv([1,1],[1,2]);
sys = tf(num,den);
figure()
pzmap(sys);

%
num = [1];
den = [1 0];
sys = tf(num,den);
figure()
pzmap(sys);

%
b = [3 2 2 5];
a = [1 3 2 1];
figure()
zplane(b,a)

%% 
% 三
% 定义系统矩阵
A = [2, 2, 1; 1, 3, 1; 1, 2, 2];
B = [3; 3; 4];
C = eye(3);
D = zeros(3, 1);
% 创建状态空间模型
sys = ss(A, B, C, D);
% 获取零极点
p = round(pole(sys), 4);
z = tzero(sys);
% 绘制零极点图
pzmap(sys)
hold on;
% 找出多重极点
[unique_poles, ~, ic] = unique(p);
counts = accumarray(ic, 1);
% 标记多重极点
for i = 1:length(unique_poles)
    if counts(i) > 1
        % 添加文本标注显示重数
        text(real(unique_poles(i))-0.1, imag(unique_poles(i))+0.1, ...
            sprintf('重数: %d', counts(i)), 'Color', 'black', 'FontWeight', 'bold');
    end
end

% 
num = [15 45];
den = conv([1 1],conv([1 5],[1 15]));
sys = tf(num,den);
figure()
pzmap(sys);

% 
b = conv([1 -1.414  1],[1 1]);
a = conv([1 0.9 0.81],[1 -0.3]);
figure()
zplane(b,a);

%% 
% 四
N = 3;%多项式最高幂
M = N+1;
A = zeros(M,M);
A(1:2,1:2) = [1,8;5,10];%第一行和第二行的系数
for n = 3:M
    for m = 1:M-n+1
        A(n,m) = (A(n-2,m+1)*A(n-1,1)-A(n-2,1)*A(n-1,m+1))/A(n-1,1);
    end
end
A %显示计算结果

% 
N=4;%多项式最高幂
M=N+1;
A=zeros(M,M);
A(1:2,1:3)=[1,6,1;1,8,0];%第一行和第二行的系数
for n=3:M
    for m=1:M-n+1
        A(n,m)=(A(n-2,m+1)*A(n-1,1)-A(n-2,1)*A(n-1,m+1))/A(n-1,1);
    end
end
A %显示计算结果

%  
N=4;%多项式最高幂
M=N+1;
A=zeros(M,M);
A(1:2,1:3)=[1,2 3;1,2,0];%第一行和第二行的系数

for n=1:2
    if(A(n,1)==0)%&&sum(A(n,2:M))~=0)
        A(n,1)=eps;
    end
end

for n=3:M
    for m=1:M-n+1
        A(n,m)=(A(n-2,m+1)*A(n-1,1)-A(n-2,1)*A(n-1,m+1))/A(n-1,1);
    end
    if(A(n,1)==0)%&&sum(A(n,2:M))~=0)
        A(n,1)=eps;
    end

end
A %显示计算结果