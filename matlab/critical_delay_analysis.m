clear; clc; close all;

% Define Laplace variable and plant
s = tf('s');

Km = 10;
tau_m = 0.2;

G = Km / (s * (tau_m*s + 1));

% Define controllers
C_P = 2;

C_lead = (1 + 0.2045*s) / (1 + 0.05541*s);

beta = 5;
wz_lag = 0.5;
T_lag = beta / wz_lag;

C_lag = (1 + T_lag*s) / (1 + beta*T_lag*s);

C_lead_lag = C_P * C_lead * C_lag;

controllers = {
    C_P, 'P';
    C_P*C_lead, 'P + Lead';
    C_P*C_lag, 'P + Lag';
    C_lead_lag, 'P + Lead-Lag'
};

% Delay values to test
delays = [0:0.005:0.1, 0.12:0.02:0.3, ...
          0.35:0.05:0.5];

% Store results
numControllers = size(controllers, 1);
numDelays = length(delays);

stability = false(numControllers, numDelays);

fprintf('\n===== CRITICAL DELAY ANALYSIS =====\n');

for i = 1:numControllers

    C = controllers{i, 1};
    controllerName = controllers{i, 2};

    fprintf('\n===== %s =====\n', controllerName);

    for j = 1:numDelays

        td = delays(j);

        % First-order Pade approximation
        if td == 0
            D = tf(1);
        else
            [numD, denD] = pade(td, 1);
            D = tf(numD, denD);
        end

        % Closed-loop system
        L = C * G * D;
        T = feedback(L, 1);

        % Check closed-loop poles
        p = pole(T);

        isStable = all(real(p) < -1e-8);

        stability(i, j) = isStable;

        fprintf('Delay = %.3f s | Stable = %d\n', ...
                td, isStable);

    end
end

% Find first tested delay that is unstable
fprintf('\n===== STABILITY BOUNDARY SUMMARY =====\n');

for i = 1:numControllers

    controllerName = controllers{i, 2};

    firstUnstable = find(~stability(i, :), 1);

    if isempty(firstUnstable)

        fprintf('%s: Stable for all tested delays up to %.3f s\n', ...
            controllerName, delays(end));

    elseif firstUnstable == 1

        fprintf('%s: Unstable even at zero delay\n', ...
            controllerName);

    else

        fprintf(['%s: First tested unstable delay = %.3f s; ' ...
                 'previous tested delay = %.3f s\n'], ...
            controllerName, ...
            delays(firstUnstable), ...
            delays(firstUnstable - 1));

    end
end
