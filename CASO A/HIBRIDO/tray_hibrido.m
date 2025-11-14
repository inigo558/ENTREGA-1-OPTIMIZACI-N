%% ========================================
%% VISUALIZAR MÉTODO HÍBRIDO
%% ========================================
clear; clc; close all;

%% CARGAR RESULTADOS
load('hybrid_result.mat', 'x_pso', 'f_pso', 'x_hybrid', 'f_hybrid');

fprintf('Resultado PSO: f = %.10e\n', f_pso);
fprintf('Resultado Híbrido: f = %.15e\n', f_hybrid);

%% FUNCIÓN GRIEWANK EN 2D
griewank_2d = @(x1, x2) 1 + (x1.^2 + x2.^2)/4000 - cos(x1/sqrt(1)).*cos(x2/sqrt(2));

%% MAPA DE CONTORNOS
x1_range = linspace(-150, 150, 200);
x2_range = linspace(-150, 150, 200);
[X1, X2] = meshgrid(x1_range, x2_range);
F = griewank_2d(X1, X2);

figure('Position', [100, 100, 1000, 850]);

%% CONTORNOS
contourf(X1, X2, F, 40, 'LineColor', 'none');
hold on;
contour(X1, X2, F, 20, 'LineWidth', 0.5, 'Color', [0.3 0.3 0.3]);
colormap('jet');
cbar = colorbar;
cbar.Label.String = 'f(x_1, x_2)';

%% PUNTOS 
x_pso_1 = x_pso(1);
x_pso_2 = x_pso(2);
x_hybrid_1 = x_hybrid(1);
x_hybrid_2 = x_hybrid(2);

%% PUNTO INICIAL (PSO start)
plot(x_pso_1, x_pso_2, 'o', 'MarkerSize', 16, ...
    'Color', 'white', 'MarkerFaceColor', [1 0.5 0], 'MarkerEdgeColor', 'black', 'LineWidth', 2);
text(x_pso_1+10, x_pso_2+10, 'PSO', 'FontSize', 9, 'FontWeight', 'bold', ...
    'Color', 'white', 'BackgroundColor', 'black');

%% LÍNEA PSO → HÍBRIDO
plot([x_pso_1, x_hybrid_1], [x_pso_2, x_hybrid_2], 'g--', 'LineWidth', 2);

%% PUNTO FINAL (Híbrido)
plot(x_hybrid_1, x_hybrid_2, '^', 'MarkerSize', 18, ...
    'Color', 'black', 'MarkerFaceColor', [0 1 0], 'MarkerEdgeColor', 'black', 'LineWidth', 2);
text(x_hybrid_1+15, x_hybrid_2+15, 'Hybrid', 'FontSize', 9, 'FontWeight', 'bold', ...
    'Color', 'white', 'BackgroundColor', 'black');

%% ÓPTIMO TEÓRICO
plot(0, 0, '^', 'MarkerSize', 14, 'Color', 'black', 'MarkerFaceColor', 'yellow', ...
    'MarkerEdgeColor', 'black', 'LineWidth', 2);
text(15, 15, 'Óptimo teórico (0,0)', 'FontSize', 10, 'FontWeight', 'bold', ...
    'Color', 'yellow', 'BackgroundColor', 'black');

%% TÍTULOS
xlabel('x_1', 'FontSize', 13, 'FontWeight', 'bold');
ylabel('x_2', 'FontSize', 13, 'FontWeight', 'bold');
title(sprintf('Método Híbrido: PSO + fminunc\nPSO: [%.2f, %.2f] (f=%.2e) → Híbrido: [%.2f, %.2f] (f=%.2e)', ...
    x_pso_1, x_pso_2, f_pso, x_hybrid_1, x_hybrid_2, f_hybrid), ...
    'FontSize', 12, 'FontWeight', 'bold');
grid on; grid minor;
xlim([-150, 150]);
ylim([-150, 150]);
hold off;

fprintf('\n✓ Visualización completada.\n');

