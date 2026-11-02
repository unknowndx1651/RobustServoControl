%% PHASE 3: LEAD COMPENSATOR DESIGN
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

%% Baseline Margins
[GM_P, PM_P, Wcg_P, Wcp_P] = margin(L_P);

fprintf('--- P Controller ---\n');
fprintf('Gain Margin: %g\n', 20*log10(GM_P));
fprintf('Phase Margin: %.2f degrees\n', PM_P);
fprintf('Gain Crossover Frequency: %.4f rad/s\n', Wcp_P);

%% Lead Compensator Design
% Desired additional phase lead
phi_max = 35;  % degrees

% Lead parameter
alpha = (1 - sind(phi_max)) / (1 + sind(phi_max));

% Choose desired maximum phase-lead frequency
% Start near the baseline gain crossover frequency
wc = Wcp_P;

% Calculate lead time constant
T = 1 / (wc * sqrt(alpha));

% Lead compensator (unity gain at the maximum phase-lead frequency)
C_lead = (1 + T*s) / (1 + alpha*T*s);

%% Compensated System
L_lead = C_lead * L_P;
T_lead = feedback(L_lead, 1);

%% Display Controller
disp('Lead Compensator:');
C_lead

disp('Compensated Closed-Loop Transfer Function:');
T_lead

%% Stability Margins
[GM_L, PM_L, Wcg_L, Wcp_L] = margin(L_lead);

fprintf('\n--- Lead-Compensated Controller ---\n');
fprintf('Gain Margin: %g dB\n', 20*log10(GM_L));
fprintf('Phase Margin: %.2f degrees\n', PM_L);
fprintf('Gain Crossover Frequency: %.4f rad/s\n', Wcp_L);

%% Step Response Comparison
figure('Name', 'P vs Lead Compensation');
step(T_P, T_lead, 5);
grid on;
legend('P Controller', 'P + Lead Compensator', ...
       'Location', 'best');
title('Effect of Lead Compensation');
xlabel('Time (seconds)');
ylabel('Output');

%% Performance Metrics
info_P = stepinfo(T_P);
info_lead = stepinfo(T_lead);

disp('P Controller Performance:');
disp(info_P);

disp('Lead-Compensated Performance:');
disp(info_lead);

%% Open-Loop Bode Plot and Margins
figure('Name', 'Lead Compensation Bode Plot');
margin(L_P);
hold on;
margin(L_lead);
grid on;
legend('P Controller', 'P + Lead Compensator', ...
       'Location', 'best');
title('Open-Loop Stability Margins');