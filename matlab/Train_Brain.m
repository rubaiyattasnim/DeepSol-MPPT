% --- DeepSol: ANFIS Training Script ---
clear; clc;

% 1. Load the "Textbook" data
load('AI_Training_Set.mat'); % Loads variable 'training_data'

% 2. Separate Inputs (Questions) and Output (Answer)
% Inputs: Column 1 (Sun), Column 2 (Temp), Column 3 (Albedo)
Inputs = training_data(:, 1:3);
% Output: Column 4 (Target Voltage)
Output = training_data(:, 4);

% 3. Create the Initial Structure
% We use 'genfis' to create a basic Fuzzy Inference System
% 'GridPartition' creates overlapping rules for every combination
opt = genfisOptions('GridPartition');
opt.NumMembershipFunctions = [3 3 3]; % Low, Med, High for each input
opt.InputMembershipFunctionType = 'gaussmf'; % Bell curves are smooth

disp('Building initial structure...');
init_fis = genfis(Inputs, Output, opt);

% 4. Train the ANFIS Model (The Learning Process)
% It will loop 100 times to minimize the error
trainOpt = anfisOptions('InitialFIS', init_fis, 'EpochNumber', 100);
trainOpt.DisplayANFISInformation = 0;
trainOpt.DisplayErrorValues = 1;

disp('Training started... (This may take a minute)');
[trained_fis, trainError] = anfis([Inputs Output], trainOpt);

% 5. Save the Brain
% This .fis file is what Simulink will read
writeFIS(trained_fis, 'DeepSol_Brain.fis'); 

disp('Training Complete! Brain saved as "DeepSol_Brain.fis"');
plot(trainError); title('Learning Curve (Error vs Epoch)');
grid on;