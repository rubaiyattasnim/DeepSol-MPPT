% --- DeepSol AI: Synthetic Data Factory ---
clear; clc;

% 1. Define the ranges (Bangladesh Environmental Context)
G_front = linspace(100, 1000, 50); % 50 levels of sunlight
Temp = linspace(15, 65, 40);      % 40 levels of temperature
Albedo = [0.15, 0.25, 0.45];      % Crops, Grass, and Sand

% 2. Constants for your SunPower SPR-305 panel
Voc_STC = 64.2;   % Open Circuit Voltage at 25C
Kv = -0.125;      % Temperature coefficient (Voltage drops when hot)
Bifacial_Factor = 0.75; 

% 3. Generate the Data
training_data = [];

for alb = Albedo
    for g = G_front
        for t = Temp
            % Calculate effective light (Front + Reflected Back)
            G_eff = g + (g * alb * Bifacial_Factor);
            
            % Step A: Adjust Voltage for Temperature
            Voc_t = Voc_STC + Kv * (t - 25);
            
            % Step B: Calculate Vmpp using the "Smart 81%" rule 
            % (Includes a correction for low light levels)
            target_Vmpp = Voc_t * 0.81 * (1 + 0.05 * log10(G_eff/1000));
            
            % Save to our "Textbook": [Sunlight, Temp, Albedo, Target_Voltage]
            training_data = [training_data; g, t, alb, target_Vmpp];
        end
    end
end

% 4. Save and Plot
save('AI_Training_Set.mat', 'training_data');
plot(training_data(:,4), 'b.'); 
title('The "Sawtooth" Pattern: 10,000 AI Training Points');
xlabel('Data Index'); ylabel('Target Vmpp (Volts)');
grid on;