%% PHASE 2: P AND PI CONTROLLER COMPARISON

clear;
clc;
close all;

s = tf('s');

%% Plant Model
Km = 10;
tau_m = 0.2;

G = Km / (s * (tau_m*s + 1));

%% Define Controllers

% Proportional controller
Kp = 2;
C_P = Kp;

% PI controller
Kp_PI = 2;
Ki_PI = 5;

C_PI = Kp_PI + Ki_PI/s;

%% Closed-Loop Systems
T_P = feedback(C_P*G, 1);
T_PI = feedback(C_PI*G, 1);

%% Display Transfer Functions
disp('P Controller Closed-Loop Transfer Function:');
T_P

disp('PI Controller Closed-Loop Transfer Function:');
T_PI

%% Stability Analysis
disp('P Controller Poles:');
pole(T_P)

disp('PI Controller Poles:');
pole(T_PI)

disp('P Controller Stable?');
isstable(T_P)

disp('PI Controller Stable?');
isstable(T_PI)

%% Step Response Comparison
figure('Name', 'P vs PI Controller');

step(T_P, T_PI, 5);
grid on;

legend('P Controller', 'PI Controller', ...
       'Location', 'best');

title('P vs PI Controller Step Response');
xlabel('Time (seconds)');
ylabel('Output');

%% Performance Metrics
info_P = stepinfo(T_P);
info_PI = stepinfo(T_PI);

disp('P Controller Performance:');
disp(info_P);

disp('PI Controller Performance:');
disp(info_PI);

%% Steady-State Error for Unit Step
ess_P = abs(1 - dcgain(T_P));
ess_PI = abs(1 - dcgain(T_PI));

fprintf('P Controller Steady-State Error: %.6f\n', ess_P);
fprintf('PI Controller Steady-State Error: %.6f\n', ess_PI);

%% Open-Loop Stability Margins
figure('Name', 'P Controller Margins');
margin(C_P*G);
grid on;
title('P Controller: Gain and Phase Margins');

figure('Name', 'PI Controller Margins');
margin(C_PI*G);
grid on;
title('PI Controller: Gain and Phase Margins');