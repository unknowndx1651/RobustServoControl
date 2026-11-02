%% PHASE 4: LAG COMPENSATOR DESIGN
clear;
clc;
close all;

s = tf('s');

%% Plant
Km = 10;
tau_m = 0.2;
G = Km / (s * (tau_m*s + 1));

%% Baseline P Controller
Kp = 2;
C_P = Kp;
L_P = C_P * G;
T_P = feedback(L_P, 1);

%% Lead Compensator from Phase 3
C_lead = (1 + 0.2045*s) / (1 + 0.05541*s);

L_lead = C_lead * C_P * G;
T_lead = feedback(L_lead, 1);

%% Lag Compensator
% Illustrative initial design parameters
beta = 5;
wz_lag = 0.5;

T_lag = beta / wz_lag;

C_lag = (1 + T_lag*s) / (1 + beta*T_lag*s);

L_lag = C_P * C_lag * G;
T_lag_cl = feedback(L_lag, 1);

%% Performance Comparison
info_P = stepinfo(T_P);
info_lead = stepinfo(T_lead);
info_lag = stepinfo(T_lag_cl);

fprintf('\n--- P Controller ---\n');
fprintf('Settling time: %.4f s\n', info_P.SettlingTime);
fprintf('Overshoot: %.2f%%\n', info_P.Overshoot);

fprintf('\n--- Lead Compensator ---\n');
fprintf('Settling time: %.4f s\n', info_lead.SettlingTime);
fprintf('Overshoot: %.2f%%\n', info_lead.Overshoot);

fprintf('\n--- Lag Compensator ---\n');
fprintf('Settling time: %.4f s\n', info_lag.SettlingTime);
fprintf('Overshoot: %.2f%%\n', info_lag.Overshoot);

%% Stability Margins
[~, PM_P] = margin(L_P);
[~, PM_lead] = margin(L_lead);
[~, PM_lag] = margin(L_lag);

fprintf('\n--- Phase Margins ---\n');
fprintf('P Controller: %.2f degrees\n', PM_P);
fprintf('Lead Compensator: %.2f degrees\n', PM_lead);
fprintf('Lag Compensator: %.2f degrees\n', PM_lag);

%% Step Response Comparison
figure('Name', 'P, Lead and Lag Comparison');

step(T_P, T_lead, T_lag_cl, 5);
grid on;

legend('P Controller', 'P + Lead', 'P + Lag', ...
       'Location', 'best');

title('Comparison of P, Lead and Lag Controllers');
xlabel('Time (seconds)');
ylabel('Output');

%% Bode Plot Comparison
figure('Name', 'Open-Loop Frequency Response');

margin(L_P);
hold on;
margin(L_lead);
margin(L_lag);

grid on;
legend('P Controller', 'P + Lead', 'P + Lag', ...
       'Location', 'best');

title('Open-Loop Frequency Response Comparison');
