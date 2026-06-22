% B.3 练习：分数倍采样率转换
% 信号参数：fs=10Hz，1Hz正弦信号
% 任务：将采样率从10Hz转换为15Hz（即3/2倍）

fs = 10;
t = (0:19) / fs;
x = sin(2*pi*1*t);  % 1Hz信号

% ---- 方法1：手动级联（先升L倍，再降M倍）----
L = 3; M = 2;

% 第一步：升L倍（插零）
x_up = zeros(1, length(x) * L);
x_up(1:L:end) = x;

% 第二步：低通滤波（截止频率取 min(1/L, 1/M)）
fc = min(1/L, 1/M);          % 归一化截止频率
b = fir1(60, fc);
x_filt = filter(b, 1, x_up);

% 第三步：降M倍（抽取）
y = x_filt(1:M:end);         % 结果长度 = 20 * L/M = 30点

% ---- 方法2：MATLAB内置 resample ----
y2 = resample(x, L, M);

% ---- 验证：对比两种方法 ----
figure;
subplot(3,1,1);
plot(t, x, '-o'); title('原始信号（10Hz采样）'); xlabel('时间(s)'); grid on;

subplot(3,1,2);
t_out = (0:length(y)-1) / (fs*L/M);
plot(t_out, y, '-o'); title('手动级联（15Hz采样）'); xlabel('时间(s)'); grid on;

subplot(3,1,3);
plot(t_out, y2(1:length(y)), '-o'); title('resample函数（15Hz采样）'); xlabel('时间(s)'); grid on;

% ---- 进阶：44.1kHz → 48kHz ----
% 比例 = 48000/44100 = 160/147
% y_audio = resample(x_audio, 160, 147);
% 注意：实际工程中不会真的做160倍插零，内部使用多相滤波器
