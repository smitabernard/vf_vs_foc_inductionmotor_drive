%% Motor & Drive Parameters (4 kW, 400 V, 50 Hz, 4-pole IM)
clc;
close all;
clear;

% Rated Specifications
P_rated   = 4000;          % Rated power (W)
V_ll      = 400;           % Rated line-to-line RMS voltage (V)
f_rated   = 50;            % Rated frequency (Hz)
p_poles   = 4;             % Number of poles
p         = p_poles / 2;   % Pole pairs (2)

% Derived Reference Values
N_sync    = 120 * f_rated / p_poles;         % Synchronous speed (1500 RPM)
N_rated   = 1430;                            % Rated rotor speed (RPM)
slip_rat  = (N_sync - N_rated) / N_sync;     % Rated slip (~4.67%)
w_rated   = N_rated * (2*pi/60);             % Rated speed (rad/s)
T_rated   = P_rated / w_rated;               % Rated torque (~26.7 N·m)

% Motor Equivalent Circuit Parameters
Rs        = 1.405;         % Stator resistance (ohm)
Lls       = 0.005839;      % Stator leakage inductance (H)
Rr        = 1.395;         % Referred rotor resistance Rr' (ohm)
Llr       = 0.005839;      % Referred rotor leakage inductance Llr' (H)
Lm        = 0.1722;        % Mutual inductance (H)
J         = 0.0131;        % Rotor inertia (kg·m^2)
F         = 0.002985;      % Friction factor (N·m·s)

% Derived FOC Parameters
Lr        = Llr + Lm;      % Rotor self-inductance (H) = 0.178039 H
tau_r     = Lr / Rr;       % Rotor time constant (s) = 0.1276 s
Id_ref    = 4.5;           % Flux-axis current reference (A)

% Inverter & Simulation Settings
V_dc      = 565;           % DC-link voltage (V)
f_sw      = 5000;          % PWM switching frequency (Hz)
T_s       = 1e-5;          % Discrete sample time (s)

% Closed-Loop V/f Slip-Compensation PI Gains
Kp_vf       = 0.005;
Ki_vf       = 0.05;
vf_slip_lim = 3;           % +/- Hz clamp

% Indirect FOC PI Gains (with anti-windup clamping)
Kp_speed  = 0.2;
Ki_speed  = 2;
Iq_lim    = 25;            % +/- A clamp

Kp_curr   = 15;            % Shared for inner Id and Iq loops
Ki_curr   = 150;
Vdq_lim   = 280;           % +/- V clamp

% Display Summary
fprintf('N_sync  = %.0f RPM\n', N_sync);
fprintf('T_rated = %.2f N*m\n', T_rated);
fprintf('V_dc    = %.0f V\n', V_dc);
fprintf('Lr      = %.6f H | tau_r = %.4f s\n', Lr, tau_r);
