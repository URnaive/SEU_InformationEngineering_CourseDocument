[y, Fs] = audioread('AnalysisAudio.wav');
if size(y, 2) > 1
    y = mean(y, 2);
end

Y = fft(y);
N = length(Y);
f = (0:N-1)*(Fs/N);
mag = abs(Y).^2;  % 能量谱

halfN = floor(N/2);
f = f(1:halfN);
mag = mag(1:halfN);

bands = [0 300; 300 3000; 3000 8000];  % 自定义频带（Hz）
band_names = {'低频', '中频', '高频'};

total_energy = sum(mag);

fprintf('频带能量占比：\n');
for i = 1:size(bands,1)
    idx = find(f >= bands(i,1) & f < bands(i,2));
    band_energy = sum(mag(idx));
    ratio = band_energy / total_energy * 100;
    fprintf('%s：%.2f%%\n', band_names{i}, ratio);
end

bw = obw(y, Fs);
fprintf('有效带宽为 %.2f Hz\n', bw);