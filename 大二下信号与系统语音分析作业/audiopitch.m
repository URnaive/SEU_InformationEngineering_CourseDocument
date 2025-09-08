[y, Fs] = audioread('AnalysisAudio.wav');
if size(y, 2) > 1
    y = y(:,1);
end
[f0, loc] = pitch(y,Fs,'Method','NCF','Range', [50 300],'WindowLength', round(0.04*Fs),'OverlapLength',round(0.03*Fs));    
figure;
plot(loc, f0, 'b');
xlabel('Time (s)');
ylabel('Fundamental Frequency (Hz)');
title('声音基频提取');
grid on;
validF0 = f0(f0 > 0);
fprintf('主频统计结果：\n');
fprintf('平均主频: %.2f Hz\n', mean(validF0));
fprintf('最大主频: %.2f Hz\n', max(validF0));
fprintf('最小主频: %.2f Hz\n', min(validF0));
disp('前10个主频值（单位：Hz）：');
disp(validF0(1:min(10, length(validF0)))');