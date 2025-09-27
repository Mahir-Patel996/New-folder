clc 
clear 
close all

% Task Uno
load('Elongation.csv');
load('Force.csv');

V1 = input('Enter the length, width, and height of the sample as a 1x3 vector [mm]: ');
Stress = Force/(V1(2)*V1(3));
Strain = Elongation/V1(1) * 100;

figure()
scatter(Strain,Stress,'r','filled')
axis([0 8 0 3.5])
xlabel('Strain (ε) [%]')
ylabel('Stess (σ) [MPa]')
title('Stress-Strain Tensile Test Results')
grid on
hold on

% Task Dos 
% Determine lengths and fractions
L = length(Stress);
Fraction = floor(L/3);

% Linear region
xbound = Strain(1:Fraction);
ybound = Stress(1:Fraction);
p1 = polyfit(xbound, ybound, 1);
m1 = p1(1);
b1 = p1(2);
y1 = @(x) m1 * x + b1;

% Power region
x2bound = Strain(Fraction+1:2*Fraction); % Fix overlap
y2bound = Stress(Fraction+1:2*Fraction);
p2 = polyfit(log10(x2bound), log10(y2bound), 1);
m2 = p2(1);
b2 = 10^p2(2);
y2 = @(x) b2 * x.^m2;

% Exponential region
x3bound = Strain(2*Fraction+1:end); % Fix overlap
y3bound = Stress(2*Fraction+1:end);
p3 = polyfit(x3bound, log(y3bound), 1);
m3 = p3(1);
b3 = exp(p3(2));
y3 = @(x) b3 * exp(m3 .* x);

% Find intersections
H = @(x) y1(x) - y2(x);
xint1 = fzero(H, [xbound(end), x2bound(1)]); % Adjust range dynamically

W = @(x) y2(x) - y3(x);
xint2 = fzero(W, [x2bound(end), x3bound(1)]); % Adjust range dynamically

% Plot
figure();
scatter(Strain, Stress, 'r', 'filled'); % Scatter plot of data
hold on;
fplot(y1, [min(xbound), xint1], 'k-', 'LineWidth', 3); % Linear region
fplot(y2, [xint1, xint2], 'k-', 'LineWidth', 3);       % Power region
fplot(y3, [xint2, max(x3bound)], 'k-', 'LineWidth', 3); % Exponential region

% Formatting
x_max = max(Strain);
y_max = max(Stress);
axis([0, 1.1 * x_max, 0, 1.1 * y_max]); % Dynamic axis scaling
xlabel('Strain (ε) [%]');
ylabel('Stress (σ) [MPa]');
title('Stress-Strain Curve for an Unknown Material');
grid on;
hold off;


% Task Tres
offset_strain = Strain + 0.002;  
offset_stress = m1 * offset_strain + b1;  

G = @(x) (m1 * (x + 0.002) + b1) - y2(x); 
yield_strain = fzero(G, [xbound(end), x2bound(1)]);
yield_strength = y2(yield_strain);

[tensile_strength, tensile_idx] = max(Stress);
tensile_strain = Strain(tensile_idx);

fracture_point = [Strain(end), Stress(end)];

hold on;

fplot(@(x) m1 * (x + 0.002) + b1, [0, max(Strain)], 'r-', 'LineWidth', 2, 'DisplayName', 'Offset Curve');

plot(yield_strain, yield_strength, 'bd', 'MarkerSize', 8, 'DisplayName', 'Yield Strength');  
plot(tensile_strain, tensile_strength, 'gd', 'MarkerSize', 8, 'DisplayName', 'Tensile Strength'); 
plot(fracture_point(1), fracture_point(2), 'md', 'MarkerSize', 8, 'DisplayName', 'Fracture Point');  
text(yield_strain, yield_strength, '  Yield Strength', 'FontSize', 10, 'Color', 'blue');
text(tensile_strain, tensile_strength, '  Tensile Strength', 'FontSize', 10, 'Color', 'green');
text(fracture_point(1), fracture_point(2), '  Fracture Point', 'FontSize', 10, 'Color', 'magenta');

legend('Stress-Strain Data', 'Linear Fit', 'Power Fit', 'Exponential Fit', 'Offset Curve', 'Yield Strength', 'Tensile Strength', 'Fracture Point', 'Location', 'Best');

hold off;

fprintf('Yield Strength: %.2f MPa at Strain: %.2f%%\n', yield_strength, yield_strain * 100);
fprintf('Tensile Strength: %.2f MPa at Strain: %.2f%%\n', tensile_strength, tensile_strain * 100);
fprintf('Fracture Point: %.2f MPa at Strain: %.2f%%\n', fracture_point(2), fracture_point(1) * 100);
