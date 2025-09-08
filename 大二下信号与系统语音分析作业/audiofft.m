[x,Fs]=audioread("AnalysisAudio.wav");
x=x(:,1);
N=length(x);
t=(0:N-1)/Fs;
figure(1);
plot(t,x); %绘制声音信号的时域图
xlabel('Time(s)');
X=fftshift(fft(x)); %计算声音频谱
f=-Fs/2+(0:N-1)*Fs/N;
figure(2);
plot(f,abs(X)); %绘制声音信号的幅频图
xlabel('Hz')