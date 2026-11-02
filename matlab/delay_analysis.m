%% PHASE 6: TIME-DELAY ROBUSTNESS ANALYSIS
clear;
clc;
close all;

s = tf('s');

%% Plant
Km = 10;
tau_m = 0.2;

G = Km / (s * (tau_m*s + 1));

%% Controller Definitions
Kp = 2;

C_P = Kp;

C_lead = (1 + 0.2045*s) / (1 + 0.05541*s);

beta = 5;
wz_lag = 0.5;
T_lag = beta / wz_lag;

C_lag = (1 + T_lag*s) / (1 + beta*T_lag*s);

C_lead_lag = C_P * C_lead * C_lag;

controllers = {
    'P', C_P;
    'P + Lead', C_P*C_lead;
    'P + Lag', C_P*C_lag;
    'P + Lead-Lag', C_lead_lag
};

%% Time Delays to Test
delays = [0, 0.02, 0.05, 0.1, 0.2];

%% Results Storage
numControllers = size(controllers, 1);
numDelays = length(delays);

settlingTimes = NaN(numControllers, numDelays);
overshoots = NaN(numControllers, numDelays);
stableResults = false(numControllers, numDelays);

%% Simulations
for i = 1:numControllers

    controllerName = controllers{i, 1};
    C = controllers{i, 2};

    fprintf('\n===== %s =====\n', controllerName);

    for j = 1:numDelays

        td = delays(j);

        % Approximate the pure delay using a Pade approximation.
        % This is useful for initial stability analysis.
        if td == 0
            D = tf(1);
        else
            [numD, denD] = pade(td, 1);
            D = tf(numD, denD);
        end
        
        % Open-loop transfer function
        L = C * G * D;
        
        % Closed-loop transfer function with unity feedback
        T = feedback(L, 1);

        stableResults(i, j) = isstable(T);

        fprintf('\nDelay = %.3f s\n', td);
        fprintf('Stable: %d\n', stableResults(i, j));

        if stableResults(i, j)

            info = stepinfo(T);

            settlingTimes(i, j) = info.SettlingTime;
            overshoots(i, j) = info.Overshoot;

            fprintf('Settling Time: %.4f s\n', ...
                info.SettlingTime);

            fprintf('Overshoot: %.2f%%\n', ...
                info.Overshoot);

        else
            fprintf('Unstable: transient metrics omitted.\n');
        end
    end
end

%% Plot Settling Time vs Delay
figure('Name', 'Settling Time vs Delay');
hold on;

for i = 1:numControllers
    plot(delays, settlingTimes(i, :), '-o', ...
        'DisplayName', controllers{i, 1});
end

grid on;
xlabel('Time Delay (seconds)');
ylabel('Settling Time (seconds)');
title('Settling Time Under Increasing Time Delay');
legend('Location', 'best');

%% Plot Overshoot vs Delay
figure('Name', 'Overshoot vs Delay');
hold on;

for i = 1:numControllers
    plot(delays, overshoots(i, :), '-o', ...
        'DisplayName', controllers{i, 1});
end

grid on;
xlabel('Time Delay (seconds)');
ylabel('Overshoot (%)');
title('Overshoot Under Increasing Time Delay');
legend('Location', 'best');

%% Display Stability Table
fprintf('\n===== STABILITY SUMMARY =====\n');

for i = 1:numControllers
    fprintf('\n%s\n', controllers{i, 1});

    for j = 1:numDelays
        fprintf('Delay %.3f s: Stable = %d\n', ...
            delays(j), stableResults(i, j));
    end
end
