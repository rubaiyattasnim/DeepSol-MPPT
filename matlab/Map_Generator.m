% --- DeepSol: 3D Intelligence Map Generator ---

% 1. Create a professional white-background figure
figure('Color', 'w'); 

% 2. Plot the data using scatter3
% We use 'filled' circles, size 10, and color them based on the Vmpp value
scatter3(training_data(:,1), training_data(:,2), training_data(:,4), 10, training_data(:,4), 'filled');

% 3. Add professional labeling with LaTeX-style units
xlabel('Sunlight (W/m^2)', 'FontSize', 11, 'FontWeight', 'bold');
ylabel('Temperature (^{\circ}C)', 'FontSize', 11, 'FontWeight', 'bold');
zlabel('Target Vmpp (Volts)', 'FontSize', 11, 'FontWeight', 'bold');
title('DeepSol AI: Intelligent Voltage Mapping for Bifacial Systems', 'FontSize', 14);

% 4. Add the "Heat Map" color bar
colormap(jet); % Professional "Heat" color range
c = colorbar;
ylabel(c, 'Voltage Amplitude (V)', 'FontSize', 10);

% 5. Final Visual Polish
grid on;
view(-35, 30); % Sets the standard "3D Engineering" angle
axis tight;


for i = 1:2600, view(i, 30); drawnow; end