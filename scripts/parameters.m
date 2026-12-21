%% Motor & Drive Parameters (4 kW, 400 V, 50 Hz, 4-pole IM)
clc;
close all;
clear;

P_rated   = 4000;          % Rated power (W)
V_ll      = 400;           % Rated line-to-line RMS voltage (V)
f_rated   = 50;            % Rated frequency (Hz)
p_poles   = 4;             % Number of poles

% Derived reference values
N_sync    = 120 * f_rated / p_poles;         % Synchronous speed (1500 RPM)
N_rated   = 1430;                            % Rated rotor speed (RPM)
slip_rat  = (N_sync - N_rated) / N_sync;     % Rated slip (~4.67%)
w_rated   = N_rated * (2*pi/60);             % Rated speed (rad/s)
T_rated   = P_rated / w_rated;               % Rated torque (~26.7 N·m)

% Inverter & Simulation settings
V_dc      = 565;           % DC-link voltage (V)
f_sw      = 5000;          % PWM switching frequency (Hz)
T_s       = 1e-5;          % Discrete sample time (s)

disp(N_sync);
disp(T_rated);
disp(V_dc);
