%% ROBUST SERVO MOTOR CONTROL
% Phase 1: Mathematical Model Setup

clear;
clc;
close all;

%% Define Laplace Variable

s = tf('s');

%% Define Servo Motor Model

Km = 10;       % Illustrative motor gain
tau_m = 0.2;    % Illustrative motor time constant

G = Km / (s * (tau_m*s + 1));

%% Display Model

disp('Servo Motor Transfer Function:');
G

%% Pole-Zero Analysis

disp('Poles of the plant:');
pole(G)

disp('Zeros of the plant:');
zero(G)

%% Display Basic Model Information

disp('DC gain of the plant:');
dcgain(G);

disp('Open-loop stability:');
isstable(G)

pzmap(G)