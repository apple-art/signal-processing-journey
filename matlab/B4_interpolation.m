% B.4 练习：插值方法对比
% 信号参数：fs=10Hz，信号频率1Hz，降采样因子2（模拟"低采样率"输入）
% 任务：分别用ZOH、线性插值、MATLAB内置interp将信号上采样2倍，对比结果

fs = 10;
t = 0:1/fs:2-1/fs;            % 原始时间轴
x = sin(2*pi*1*t);            % 1Hz正弦信号

% 模拟低采样率输入（每2个点取1个）
x_low = x(1:2:end);
t_low = t(1:2:end);

%% 方法1：零阶保持（ZOH）
x_zoh = repelem(x_low, 2);   % 每个样本重复2次

%% 方法2：线性插值
x_linear = interp1(t_low, x_low, t, 'linear');

%% 方法3：MATLAB内置（sinc型）
x_sinc = interp(x_low, 2);   % 内置低通插值

%% 可视化对比
figure;
subplot(3,1,1);
plot(t, x, 'k--', 'LineWidth', 1.5, 'DisplayName', '原始'); hold on;
plot(t, x_zoh(1:length(t)), 'r-o', 'DisplayName', 'ZOH');
legend; title('零阶保持'); grid on;

subplot(3,1,2);
plot(t, x, 'k--', 'LineWidth', 1.5, 'DisplayName', '原始'); hold on;
plot(t, x_linear, 'b-o', 'DisplayName', '线性插值');
legend; title('线性插值'); grid on;

subplot(3,1,3);
plot(t, x, 'k--', 'LineWidth', 1.5, 'DisplayName', '原始'); hold on;
plot(t, x_sinc(1:length(t)), 'g-o', 'DisplayName', 'sinc型（interp）');
legend; title('MATLAB interp（sinc近似）'); grid on;
xlabel('时间 (s)');

%% 频域对比（运行后观察各方法的高频衰减差异）
figure;
nfft = 128;
f = (0:nfft/2) * fs / nfft;
plot(f, 20*log10(abs(fft(x_zoh(1:length(t)), nfft)(1:nfft/2+1))), 'r', 'LineWidth', 1.5); hold on;
plot(f, 20*log10(abs(fft(x_linear, nfft)(1:nfft/2+1))), 'b', 'LineWidth', 1.5);
plot(f, 20*log10(abs(fft(x_sinc(1:length(t)), nfft)(1:nfft/2+1))), 'g', 'LineWidth', 1.5);
legend('ZOH', '线性', 'sinc型');
xlabel('频率 (Hz)'); ylabel('幅度 (dB)');
title('三种插值方法的频域特性对比'); grid on;
% 观察：ZOH衰减最慢（高频残留最多），sinc型衰减最陡
