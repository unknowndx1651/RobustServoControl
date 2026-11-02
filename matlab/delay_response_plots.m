clear; clc; close all;

% Plant
s = tf('s');

Km = 10;
tau_m = 0.2;
G = Km / (s * (tau_m*s + 1));

% Controllers
C_P = 2;

C_lead = (1 + 0.2045*s) / (1 + 0.05541*s);

beta = 5;
wz_lag = 0.5;
T_lag = beta / wz_lag;

C_lag = (1 + T_lag*s) / (1 + beta*T_lag*s);

controllers = {
    C_P, 'P';
    C_P*C_lead, 'P + Lead';
    C_P*C_lag, 'P + Lag';
    C_P*C_lead*C_lag, 'P + Lead-Lag'
};

%% FIGURE 1: P controller under different delays

figure('Name', 'P Controller Delay Responses');
hold on;
grid on;

delays_P = [0, 0.02, 0.05];

for i = 1:length(delays_P)

    td = delays_P(i);

    if td == 0
        D = tf(1);
    else
        [numD, denD] = pade(td, 1);
        D = tf(numD, denD);
    end

    T = feedback(C_P*G*D, 1);

    if isstable(T)
        [y, t] = step(T, 10);
        plot(t, y, 'DisplayName', ...
            sprintf('Delay = %.2f s', td));
    end

end

yline(1, '--k', 'Reference');
xlabel('Time (s)');
ylabel('Output');
title('P Controller: Effect of Time Delay');
legend('Location', 'best');
hold off;


%% FIGURE 2: P + Lead-Lag under different delays

figure('Name', 'Lead-Lag Delay Responses');
hold on;
grid on;

C_LL = C_P*C_lead*C_lag;
delays_LL = [0, 0.05, 0.10, 0.20];

for i = 1:length(delays_LL)

    td = delays_LL(i);

    if td == 0
        D = tf(1);
    else
        [numD, denD] = pade(td, 1);
        D = tf(numD, denD);
    end

    T = feedback(C_LL*G*D, 1);

    if isstable(T)
        [y, t] = step(T, 10);
        plot(t, y, 'DisplayName', ...
            sprintf('Delay = %.2f s', td));
    end

end

yline(1, '--k', 'Reference');
xlabel('Time (s)');
ylabel('Output');
title('P + Lead-Lag: Effect of Time Delay');
legend('Location', 'best');
hold off;


%% FIGURE 3: Settling time versus delay

figure('Name', 'Settling Time Comparison');
hold on;
grid on;

% Use a common delay grid for the comparison
delays = 0:0.01:0.30;

for i = 1:size(controllers, 1)

    C = controllers{i, 1};
    name = controllers{i, 2};

    settlingTimes = nan(size(delays));

    for j = 1:length(delays)

        td = delays(j);

        if td == 0
            D = tf(1);
        else
            [numD, denD] = pade(td, 1);
            D = tf(numD, denD);
        end

        T = feedback(C*G*D, 1);

        if isstable(T)

            info = stepinfo(T);

            if isfinite(info.SettlingTime)
                settlingTimes(j) = info.SettlingTime;
            end

        end

    end

    plot(delays, settlingTimes, ...
        'LineWidth', 1.5, ...
        'DisplayName', name);

end

xlabel('Time Delay (s)');
ylabel('Settling Time (s)');
title('Settling Time versus Time Delay');
legend('Location', 'best');
hold off;


%% SAVE FIGURES

if ~exist('../figures', 'dir')
    mkdir('../figures');
end

figures = findall(groot, 'Type', 'figure');

for i = 1:length(figures)
    figure(figures(i));
    filename = sprintf('../figures/delay_figure_%d.png', i);
    exportgraphics(figures(i), filename, 'Resolution', 300);
end

fprintf('\nAll figures generated and saved.\n');
