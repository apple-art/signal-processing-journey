% B.2 练习题：降采样
% 信号参数约定：fs=10Hz，信号频率1Hz和2Hz

%% 练习1：正确降采样（先滤波再抽取）
fs = 10;
t = 0:1/fs:2-1/fs;
x = sin(2*pi*1*t) + sin(2*pi*2*t);  % 1Hz + 2Hz，采样率10Hz

% TODO: 设计抗混叠低通滤波器，截止频率 = pi/M（M=2时为fs/4=2.5Hz）
M = 2;
b = fir1(40, 1/M);          % 截止频率 = Nyquist/M

% TODO: 先滤波再抽取
x_filt = filter(b, 1, x);
y_correct = x_filt(1:M:end);   % 正确：先滤波后抽取

%% 练习2：错误降采样（直接抽取，观察混叠）
y_wrong = x(1:M:end);           % 错误：直接抽取

% 比较两种方法的频谱
figure;
subplot(2,1,1); plot(abs(fft(y_wrong)));  title('错误：直接抽取（有混叠）');
subplot(2,1,2); plot(abs(fft(y_correct))); title('正确：先滤波再抽取');

%% 练习3：扫描抽取因子M，观察混叠临界点
% 信号中含2Hz分量，当M使得2Hz > fs/(2M)时出现混叠
figure; hold on;
for M = 2:5
    y = x(1:M:end);
    Y = abs(fft(y));
    plot(Y(1:floor(end/2)), 'DisplayName', ['M=' num2str(M)]);
end
legend; title('不同抽取因子M下的频谱');

% 【常见陷阱】
% 1. 截止频率写成 1 而非 1/M → 抗混叠失效
% 2. 顺序写反（先抽取再滤波）→ 混叠已发生，无法挽回
