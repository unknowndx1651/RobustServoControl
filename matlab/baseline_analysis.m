%% PHASE 1: BASELINE CLOSED-LOOP ANALYSIS

clear;
clc;
close all;

%% Motor Model

s = tf('s');

Km = 10;
tau_m = 0.2;

G = Km / (s * (tau_m*s + 1));

%% Proportional Controller

Kp = 2;

C = Kp;

%% Closed-Loop System

T = feedback(C*G, 1);

%% Display Results

disp('Closed-Loop Transfer Function:');
T

disp('Closed-Loop Poles:');
pole(T)

disp('Closed-Loop Stability:');
isstable(T)

%% Step Response

figure('Name', 'Baseline Step Response');

step(T, 5);

grid on;

title('Servo Motor: P Controller Step Response');

%% Step Response Information

info = stepinfo(T);

disp('Step Response Performance:');
disp(info);

%% Stability Margins

figure('Name', 'Baseline Stability Margins');

margin(C*G);

grid on;

title('Open-Loop Gain and Phase Margins');

%% Compare Multiple Proportional Gains

Kp_values = [0.5, 1, 2, 5, 10];

figure('Name', 'P Controller Comparison');

hold on;

for i = 1:length(Kp_values)

    Kp = Kp_values(i);

    C = Kp;

    T = feedback(C*G, 1);

    step(T, 5);

end

grid on;

legend('Kp = 0.5', ...
       'Kp = 1', ...
       'Kp = 2', ...
       'Kp = 5', ...
       'Kp = 10', ...
       'Location', 'best');

title('Effect of Proportional Gain on Servo Response');

xlabel('Time (seconds)');
ylabel('Normalised Position');
