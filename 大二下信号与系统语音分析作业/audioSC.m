[y, Fs] = audioread('AnalysisAudio.wav');
if size(y, 2) > 1
    y = mean(y, 2);
end
N = length(y);
Y = abs(fft(y));
Y = Y(1:floor(N/2));
f = (0:length(Y)-1)*(Fs/N);

centroid = sum(f .* Y') / sum(Y);
fprintf('频谱质心：%.2f Hz\n', centroid);
