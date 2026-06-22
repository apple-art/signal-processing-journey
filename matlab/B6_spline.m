% B.6 练习：三次样条插值
% 任务：用正文的四个样本点，手动实现三弯矩法，验证手算结果，
%       并与 MATLAB 内置 spline() 对比；最后观察三种边界条件的差异。

t = [0 1 2 3];
y = [0 1 0.5 0];

%% ── 任务1：手动实现三弯矩法（自然边界）────────────────────────────────
%
% 正文推导的三弯矩方程（等间隔 h=1，自然边界 M0=M3=0）：
%   [ 4  1 ] [ M1 ]   [ 6*(y0 - 2*y1 + y2) ]
%   [ 1  4 ] [ M2 ] = [ 6*(y1 - 2*y2 + y3) ]
%
% 手算答案：M1 = -2.4，M2 = 0.6
% 下面用代码验证

h = 1;
n = length(t);          % 4 个节点，3 段
M = zeros(1, n);        % M(i) = S''(t_i)，端点自然边界 = 0

% 组装三对角右端向量（内节点 i=2,3 对应下标 2,3）
rhs = zeros(n-2, 1);
for k = 1:n-2
    rhs(k) = 6 * (y(k) - 2*y(k+1) + y(k+2)) / h^2;
end

% 组装三对角矩阵（等间隔时主对角4，次对角1）
A = 4 * eye(n-2) + diag(ones(n-3,1), 1) + diag(ones(n-3,1), -1);

M_inner = A \ rhs;      % 解出内节点二阶导
M(2:n-1) = M_inner';

fprintf('手动三弯矩法结果：\n');
fprintf('  S''''(t1) = %.4f  （正文手算：-2.4）\n', M(2));
fprintf('  S''''(t2) = %.4f  （正文手算：0.6）\n',  M(3));

%% ── 任务2：由节点二阶导算出 [1,2] 段系数，验证手算 ─────────────────────
%
% 正文手算系数：a=1, b=0.2, c=-1.2, d=0.5

seg = 2;                % [1,2] 段，下标对应 t(2)=1, t(3)=2
yi  = y(seg);
yi1 = y(seg+1);
Mi  = M(seg);
Mi1 = M(seg+1);

a = yi;
c = Mi / 2;
d = (Mi1 - Mi) / (6 * h);
b = (yi1 - yi) / h - h * (2*Mi + Mi1) / 6;

fprintf('\n[1,2] 段系数：\n');
fprintf('  a = %.4f （应为 1.0）\n', a);
fprintf('  b = %.4f （应为 0.2）\n', b);
fprintf('  c = %.4f （应为 -1.2）\n', c);
fprintf('  d = %.4f （应为 0.5）\n', d);

% 代入 t=1.5 验证
u = 1.5 - 1;
val_manual = a + b*u + c*u^2 + d*u^3;
fprintf('\nS(1.5) 手动计算 = %.4f （正文答案：0.8625）\n', val_manual);

%% ── 任务3：与 MATLAB 内置 spline() 对比 ─────────────────────────────────

tq = linspace(0, 3, 300);
yq_builtin = spline(t, y, tq);
val_builtin = spline(t, y, 1.5);

fprintf('\nspline(t,y,1.5) = %.4f\n', val_builtin);
fprintf('两者差值 = %.2e\n', abs(val_manual - val_builtin));

figure;
plot(tq, yq_builtin, 'g-',  'LineWidth', 2.0, 'DisplayName', 'MATLAB spline'); hold on;
% 画出手动实现的逐段曲线
colors = {'b', 'r', 'm'};
for seg = 1:n-1
    yi  = y(seg);   yi1 = y(seg+1);
    Mi  = M(seg);   Mi1 = M(seg+1);
    a_ = yi;
    c_ = Mi / 2;
    d_ = (Mi1 - Mi) / (6*h);
    b_ = (yi1 - yi)/h - h*(2*Mi + Mi1)/6;
    uu = linspace(0, h, 100);
    plot(t(seg) + uu, a_ + b_*uu + c_*uu.^2 + d_*uu.^3, '--', ...
        'Color', colors{seg}, 'LineWidth', 1.5, ...
        'DisplayName', sprintf('手动段%d', seg));
end
plot(t, y, 'ko', 'MarkerFaceColor', 'k', 'MarkerSize', 7, 'DisplayName', '样本点');
scatter(1.5, val_manual, 60, 'r', 'filled', 'DisplayName', 'S(1.5)=0.8625');
legend('Location', 'best'); grid on;
xlabel('t'); ylabel('S(t)');
title('手动三弯矩法 vs MATLAB spline（自然边界）');

%% ── 任务4：三种边界条件对比 ──────────────────────────────────────────────
%
% MATLAB spline() 支持钳制边界：在 y 向量首尾各插入端点斜率
% not-a-knot 是 spline() 的默认行为

d0 = 0;   dn = 0;   % 钳制边界：两端斜率设为 0

yq_natural  = spline(t, y,           tq);   % 自然（这里借 csape，见下方注释）
yq_clamped  = spline(t, [d0 y dn],   tq);   % 钳制边界
yq_nak      = spline(t, y,           tq);   % not-a-knot（spline 默认）

% 注：MATLAB 原生 spline() 默认是 not-a-knot，不是自然边界。
% 真正的自然边界需要用 csape(t, y, 'variational')（Curve Fitting Toolbox）。
% 这里为演示三种行为差异，用钳制边界和 not-a-knot 对比即可。

figure;
plot(tq, yq_nak,     'b-',  'LineWidth', 2.0, 'DisplayName', 'not-a-knot（默认）'); hold on;
plot(tq, yq_clamped, 'r--', 'LineWidth', 2.0, 'DisplayName', '钳制边界（端点斜率=0）');
plot(t, y, 'ko', 'MarkerFaceColor', 'k', 'MarkerSize', 7, 'DisplayName', '样本点');
% 阴影标出端点区域
xregion(t(1), t(2),     'FaceColor', [0.9 0.9 0.9], 'FaceAlpha', 0.4, 'EdgeColor', 'none');
xregion(t(end-1), t(end), 'FaceColor', [0.9 0.9 0.9], 'FaceAlpha', 0.4, 'EdgeColor', 'none');
legend('Location', 'best'); grid on;
xlabel('t'); ylabel('S(t)');
title('边界条件对比——中间段几乎重合，端点附近分开');

% 观察：中间段两条曲线几乎重叠，灰色阴影区（端点附近）才有明显差异。
% 钳制边界强制端点斜率=0，曲线在端点水平进出；not-a-knot 则让端点段自由弯曲。
