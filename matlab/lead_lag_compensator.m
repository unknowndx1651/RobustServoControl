%% PHASE 5: COMBINED LEAD-LAG CONTROLLER
clear;
clc;
close all;

s = tf('s');

%% Plant
Km = 10;
tau_m = 0.2;
G = Km / (s * (tau_m*s + 1));

%% Proportional Controller
Kp = 2;
C_P = Kp;

%% Lead Compensator
C_lead = (1 + 0.2045*s) / (1 + 0.05541*s);

%% Lag Compensator
beta = 5;
wz_lag = 0.5;
T_lag = beta / wz_lag;

C_lag = (1 + T_lag*s) / (1 + beta*T_lag*s);

%% Combined Controller
C_lead_lag = C_P * C_lead * C_lag;

%% Closed-Loop Systems
T_P = feedback(C_P*G, 1);
T_lead = feedback(C_P*C_lead*G, 1);
T_lag_cl = feedback(C_P*C_lag*G, 1);
T_lead_lag = feedback(C_lead_lag*G, 1);

%% Performance Metrics
controllers = {
    'P', T_P;
    'P + Lead', T_lead;
    'P + Lag', T_lag_cl;
    'P + Lead-Lag', T_lead_lag
};

fprintf('\n===== TIME-DOMAIN PERFORMANCE =====\n');

for i = 1:size(controllers, 1)
    name = controllers{i, 1};
    sys = controllers{i, 2};
    info = stepinfo(sys);

    fprintf('\n%s\n', name);
    fprintf('Settling Time: %.4f s\n', info.SettlingTime);
    fprintf('Rise Time: %.4f s\n', info.RiseTime);
    fprintf('Overshoot: %.2f%%\n', info.Overshoot);
    fprintf('Stable: %d\n', isstable(sys));
end

%% Phase Margins
L_P = C_P*G;
L_lead = C_P*C_lead*G;
L_lag = C_P*C_lag*G;
L_lead_lag = C_lead_lag*G;

fprintf('\n===== PHASE MARGINS =====\n');

[~, PM_P] = margin(L_P);
[~, PM_lead] = margin(L_lead);
[~, PM_lag] = margin(L_lag);
[~, PM_lead_lag] = margin(L_lead_lag);

fprintf('P: %.2f degrees\n', PM_P);
fprintf('P + Lead: %.2f degrees\n', PM_lead);
fprintf('P + Lag: %.2f degrees\n', PM_lag);
fprintf('P + Lead-Lag: %.2f degrees\n', PM_lead_lag);

%% Step Response Comparison
figure('Name', 'Controller Comparison');

step(T_P, T_lead, T_lag_cl, T_lead_lag, 5);
grid on;

legend('P', 'P + Lead', 'P + Lag', 'P + Lead-Lag', ...
       'Location', 'best');

title('Comparison of Controller Architectures');
xlabel('Time (seconds)');
ylabel('Output');

%% STEADY-STATE ERROR (SSE)

ess_P = abs(1 - dcgain(T_P));
ess_lead = abs(1 - dcgain(T_lead));
ess_lag = abs(1 - dcgain(T_lag_cl));
ess_lead_lag = abs(1 - dcgain(T_lead_lag));

fprintf('\n===== STEADY-STATE ERROR =====\n');
fprintf('P Controller SSE: %.6f\n', ess_P);
fprintf('P + Lead SSE: %.6f\n', ess_lead);
fprintf('P + Lag SSE: %.6f\n', ess_lag);
fprintf('P + Lead-Lag SSE: %.6f\n', ess_lead_lag)

%% Combined Controller Frequency Response
figure('Name', 'Lead-Lag Frequency Response');

margin(L_lead_lag);
grid on;

title('Combined Lead-Lag Open-Loop Stability Margins');

disp('Combined Lead-Lag Controller:');
C_lead_lag