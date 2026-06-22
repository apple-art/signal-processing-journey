% B.1 练习：2倍升采样
% 任务：实现插零 + 低通滤波，将10Hz采样的1Hz信号升采样到20Hz
%
% 统一参数约定：
%   fs = 10 Hz（采样率），信号长度 2 秒（20 点）
%   信号频率：1 Hz（主分量）+ 2 Hz（副分量）
%   升采样倍数 L = 2

fs = 10;
t = (0:19) / fs;
x = sin(2*pi*1*t) + 0.5*sin(2*pi*2*t);    % 原始信号：1Hz + 0.5*2Hz

L = 2;

% --- 步骤1：插零 ---
% 新序列长度 = L*length(x)，原始样本放在 1, 3, 5, ... 位置
x_up = zeros(1, L * length(x));
x_up(1:L:end) = x;

% --- 步骤2：低通滤波（去除镜像频谱）---
% 截止频率 = pi/L 归一化为 1/L = 0.5（MATLAB fir1 中 1 表示 Nyquist）
% 增益 = L，补偿插零导致的能量稀释
fc = 1 / L;
b = fir1(20, fc) * L;                      % 短信号用低阶滤波器
y = filter(b, 1, x_up);

% --- 可视化 ---
figure;
subplot(3,1,1);
stem(t, x, 'filled'); title('原始信号（10Hz采样，20点）');
xlabel('时间 (s)'); ylabel('幅度'); grid on;

subplot(3,1,2);
t_up = (0:length(x_up)-1) / (fs*L);
stem(t_up, x_up, 'filled'); title('插零后（20Hz采样，40点，未滤波）');
xlabel('时间 (s)'); ylabel('幅度'); grid on;

subplot(3,1,3);
plot(t_up, y, '-o'); title('滤波后（升采样结果）');
xlabel('时间 (s)'); ylabel('幅度'); grid on;

% --- 常见陷阱验证 ---
% 陷阱1：忘记乘 L（输出幅度缩水）
b_wrong = fir1(20, fc);                    % 没有乘 L
y_wrong = filter(b_wrong, 1, x_up);
fprintf('正确输出最大幅度: %.3f\n', max(abs(y(20:end))));
fprintf('漏增益L的最大幅度: %.3f（约为正确值的 1/L）\n', max(abs(y_wrong(20:end))));
