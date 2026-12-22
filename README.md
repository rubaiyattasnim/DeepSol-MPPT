# DeepSol MPPT

An ANFIS-based maximum power point tracking (MPPT) controller for bifacial solar panels, simulated in MATLAB/Simulink. It targets agrivoltaic and riverbank (char-land) sites in Bangladesh, where moving shadows and changing ground reflection shift the operating point quickly.

**Champion, PowerUp 4.0 Idea Challenge** (title shared with Team SolArm). Robo Carnival 2026, organized by the BUET Robotics Society.

![Simulink model of the PV array, boost converter and ANFIS controller](results/simulink-model.png)

## How it works

Perturb and observe (P&O) controllers search for the maximum power point step by step. DeepSol estimates the target voltage directly from measured conditions and lets a PID loop drive the converter to it.

1. **Bifacial irradiance:** rear-side light is added to front-side light, `G_eff = G × (1 + albedo × 0.75)`, where 0.75 is the bifaciality factor.
2. **ANFIS controller:** a 27-rule Sugeno fuzzy system maps irradiance, temperature and albedo to the target voltage `Vmpp`.
3. **PID and PWM:** the voltage error sets the duty cycle of a 5 kHz boost converter, which moves the panel to `Vmpp`.

The training targets come from a semi-empirical fractional open-circuit voltage model:

```
Vmpp = [Voc + Kv × (T − 25)] × 0.81 × [1 + 0.05 × log10(G_eff / 1000)]
Voc = 64.2 V, Kv = −0.125 V/°C   (SunPower SPR-305-WHT-U)
```

## Repository structure

```
DeepSol-MPPT/
├── matlab/
│   ├── Data_Factory.m         Generates the training set
│   ├── Train_Brain.m          Trains the ANFIS model (100 epochs)
│   ├── Map_Generator.m        Plots Vmpp as a 3D map
│   ├── AI_Training_Set.mat    Generated training set
│   ├── DeepSol_Brain.fis      Trained fuzzy system
│   └── Bifacial_Circuit.slx   PV array, boost converter and controller
├── docs/
│   ├── concept-note.pdf       Stage 1 submission
│   ├── poster.pdf             Final-round poster
│   └── pitch-deck.pdf         Final-round slides, with node budget
└── results/                   Figures used in this README
```

## Running it

You need MATLAB and Simulink **R2025b** or later, with Fuzzy Logic Toolbox and Simscape Electrical.

Set the current folder to `matlab/`, because the scripts and the model look for their files there.

To run the simulation with the trained controller already included:

```matlab
open_system('Bifacial_Circuit')
sim('Bifacial_Circuit')
```

To rebuild the controller from scratch:

```matlab
Data_Factory     % writes AI_Training_Set.mat
Map_Generator    % optional; uses training_data from the workspace
Train_Brain      % writes DeepSol_Brain.fis
```

## Results

**Training data.** 6,000 points: 50 irradiance levels (100–1000 W/m²), 40 temperatures (15–65 °C) and 3 albedo values (0.15, 0.25, 0.45).

| Training targets | Vmpp map |
|---|---|
| ![Target Vmpp for every training point](results/training-data.png) | ![Vmpp against irradiance and temperature](results/vmpp-map.png) |

**Training.** RMSE on the training set falls to 0.0226 V after 100 epochs.

![ANFIS training error by epoch](results/anfis-training-error.png)

**Tracking.** Front irradiance ramps from 1000 W/m² to zero in 0.1 s. The panel voltage (blue) oscillates around the ANFIS target (yellow), and the oscillation shrinks from several volts to under 1 V. The drop at 0.1 s is where the irradiance reaches zero.

![Panel voltage and ANFIS target voltage over time](results/mppt-voltage-tracking.png)

## Limitations

- **Simulation only.** Nothing here has been tested on hardware, and the training targets are synthetic, not measured.
- **Albedo between training values.** The model is accurate near the three trained albedo values, but its output is unreliable between 0.25 and 0.45. A denser albedo grid is the first thing to fix.
- **No P&O baseline.** The poster's speed and tracking-efficiency figures (10× faster, 98%) can't be reproduced from the files in this repository.
- **Dataset size.** The poster and one figure title say 10,000 points; the script and data file contain 6,000.

## Team Undefined

- Abdullah Sad Tahmid
- Ahmed Reza Junaid
- Rubaiyat Tasnim Chowdhury
- Sabbir Ahmed Dipto

## Reference

H. Ayed Chraiga, O. Jeddi and Z. Khantouch, "MATLAB based modeling to study the performance of bifacial solar PV system under various operating conditions," ICME 2023, Sousse, Tunisia. [hal-04709785](https://hal.science/hal-04709785v1)

Stock photos and logos in the poster and slides belong to their respective owners.
