# Scalar V/f vs. Indirect Field-Oriented Control (FOC) for a 4 kW Induction Motor

A comparative MATLAB/Simulink study evaluating **Open-Loop / Closed-Loop Scalar V/f Control** against **Indirect Field-Oriented Control (FOC)** on the exact same 3-phase squirrel-cage induction motor, DC-link voltage, and 5 kHz SPWM inverter stage.

## System Specifications

| Parameter | Value |
| :--- | :--- |
| Rated Power / Voltage / Frequency | 4 kW, 400 V RMS (L-L), 50 Hz |
| Pole Pairs (p) / Sync Speed | 2 (4-pole) / 1500 RPM |
| Stator (Rs, Lls) | 1.405 Ω, 5.839 mH |
| Rotor (Rr', Llr') | 1.395 Ω, 5.839 mH |
| Mutual Inductance (Lm) | 172.2 mH |
| Rotor Time Constant (τr = Lr / Rr') | 0.1276 s |
| Inertia (J) / Friction (F) | 0.0131 kg·m², 0.002985 N·m·s |
| DC-Link Voltage / PWM Frequency | 565 V, 5 kHz (2-level IGBT bridge) |
| Solver Sample Time | Discrete, Ts = 10 µs |

## Repository Structure

- `model/`
  - `vfd.slx` — Open-loop scalar V/f baseline
  - `vfd_closedloop.slx` — Closed-loop V/f with PI slip compensation (20 N·m load step)
  - `vfd_closedloopspeedreversal.slx` — Closed-loop V/f (+1500 → −1500 RPM reversal)
  - `focdrive.slx` — Indirect FOC drive (20 N·m load step)
  - `focdrivespeedreversal.slx` — Indirect FOC drive (+1500 → −1500 RPM reversal)
- `scripts/parameters.m` — Motor and controller initialization parameters
- `results/` — Exported Scope waveforms (PDF)

## Control Strategies

### 1. Closed-Loop Scalar V/f (`vfd_closedloop.slx`, `vfd_closedloopspeedreversal.slx`)
- Maintains constant air-gap flux by scaling the SPWM modulation index proportionally to `|f_ref| / f_rated`.
- Uses an outer PI slip-compensation loop (`Kp = 0.005`, `Ki = 0.05`, clamped to ±3 Hz) to correct speed droop under load.

### 2. Indirect Field-Oriented Control (`focdrive.slx`, `focdrivespeedreversal.slx`)
- Transforms 3-phase stator currents (`ia, ib, ic`) into the synchronous rotating `dq` frame using amplitude-invariant Clarke and Park transforms.
- Decouples magnetic flux (`Id* = 4.5 A`) from electromagnetic torque (`Iq*`) with inner current PI loops (`Kp = 15`, `Ki = 150`, ±280 V clamp) and an outer speed PI loop (`Kp = 0.2`, `Ki = 2`, ±25 A clamp) with anti-windup clamping.
- Estimates rotor flux angle indirectly:
  - `ω_slip = Iq* / (τr · Id*)`
  - `ωe = p · ωm + ω_slip`
  - `θe = ∫ ωe dt`

## Quantitative Comparison (20 N·m Load Step at t = 1.5 s)

| Metric | Closed-Loop V/f | Indirect FOC | Observation |
| :--- | :---: | :---: | :--- |
| **Peak Startup Current (I_start)** | 32.71 A (213.4 ms) | 5.37 A (947.6 ms) | **83.6% lower** inrush (~6.1× reduction) |
| **Max Speed Dip (20 N·m step)** | 106.64 RPM (1393.36 RPM) | 63.69 RPM (1436.31 RPM) | **40.3% smaller** speed dip |
| **Settling Time (after 1.5 s)** | Did not settle by 2.5 s (1485.80 RPM) | **0.643 s** (642.7 ms) | FOC eliminates steady-state droop cleanly |
| **Torque Ripple (p-p at 20 N·m)** | 7.74 N·m | 9.67 N·m | Slightly higher in FOC due to 5 kHz SPWM switching harmonics |

## Speed Reversal Test (+1500 → −1500 RPM, No Load)
- **Closed-Loop V/f:** Exhibits high startup current (>30 A), torque spikes (~50 N·m), and visible speed/torque oscillation through the zero-crossing (1.8–2.5 s).
- **Indirect FOC:** Smooth, monotonic reversal through 0 RPM with no ringing, stator current bounded within roughly ±8.5 A, and clean negative braking torque (−9.5 to +6 N·m).

## Waveform Results
- **Open-Loop V/f Baseline:** [results/vfd.pdf](results/vfd.pdf)
- **Closed-Loop V/f Load Step (20 N·m):** [results/vfdclosedloop.pdf](results/vfdclosedloop.pdf)
- **Indirect FOC Load Step (20 N·m):** [results/focdrive.pdf](results/focdrive.pdf)
- **Closed-Loop V/f Speed Reversal (+1500 → −1500 RPM):** [results/vfdclosedloopspeedreversal.pdf](results/vfdclosedloopspeedreversal.pdf)
- **Indirect FOC Speed Reversal (+1500 → −1500 RPM):** [results/focdrivespeedreversal.pdf](results/focdrivespeedreversal.pdf)

## How to Run
1. Open MATLAB and run `scripts/parameters.m`.
2. Open any `.slx` model inside `model/` (requires Simscape Electrical).
3. Click **Run** and inspect `<Stator current is_a>`, `<Electromagnetic torque Te>`, and `Rotor speed (RPM)` on the Scope.

## Future Improvements
- Upgrade SPWM to **Space Vector PWM (SVPWM)** for ~15% higher DC-bus voltage utilization and lower torque ripple.
- Evaluate switching frequency sensitivity (5 kHz vs. 10 kHz) on FOC steady-state torque ripple.
