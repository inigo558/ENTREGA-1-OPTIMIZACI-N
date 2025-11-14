%% ========================================
%% VISUALIZAR MEJOR TRAYECTORIA MULTISTART
%% ========================================
clear; clc; close all;

%% 1. CARGAR
load('trajectory_multistart_best.mat', 'trajectory_multistart_best');
load('multistart_results.mat', 'all_f_values');

fprintf('Mejor trayectoria: %d iteraciones\n', size(trajectory_multistart_best, 1));
fprintf('Mínimo de 50 ejecuciones: %.6e\n', min(all_f_values));

%% 2. FUNCIÓN GRIEWANK EN 2D
griewank_2d = @(x1, x2) 1 + (x1.^2 + x2.^2)/4000 - cos(x1/sqrt(1)).*cos(x2/sqrt(2));

%% 3. MAPA DE CONTORNOS
x1_range = linspace(-300, 150, 200);
x2_range = linspace(-100, 300, 200);
[X1, X2] = meshgrid(x1_range, x2_range);
F = griewank_2d(X1, X2);

figure('Position', [100, 100, 1000, 850]);

%% 4. CONTORNOS
contourf(X1, X2, F, 30, 'LineColor', 'none');
hold on;
contour(X1, X2, F, 15, 'LineWidth', 0.5, 'Color', [0.3 0.3 0.3]);
colormap('jet');
cbar = colorbar;
cbar.Label.String = 'f(x_1, x_2)';

traj_2d = trajectory_multistart_best(:, 1:2);

%% 5. TRAYECTORIA
plot(traj_2d(:,1), traj_2d(:,2), 'w-', 'LineWidth', 2.5);

%% 6. PUNTOS
plot(traj_2d(:,1), traj_2d(:,2), ...
    'o', 'Color', 'white', 'MarkerSize', 7, 'MarkerFaceColor', 'yellow', 'MarkerEdgeColor', 'black', 'LineWidth', 1);

%% 7. INICIO
plot(traj_2d(1,1), traj_2d(1,2), ...
    'o', 'MarkerSize', 14, 'Color', 'white', 'MarkerFaceColor', 'red', 'MarkerEdgeColor', 'black', 'LineWidth', 2);

%% 8. FINAL
plot(traj_2d(end,1), traj_2d(end,2), ...
    '*', 'MarkerSize', 18, 'Color', 'green', 'LineWidth', 2);

%% 9. ÓPTIMO
plot(0, 0, '^', 'MarkerSize', 12, 'Color', 'cyan', 'MarkerFaceColor', 'cyan', 'MarkerEdgeColor', 'black', 'LineWidth', 2);

%% 10. ETIQUETAS
for i = 1:size(traj_2d, 1)
    if mod(i, max(1, round(size(traj_2d, 1)/10))) == 1 || i == size(traj_2d, 1)
        text(traj_2d(i,1), traj_2d(i,2), sprintf('%d', i-1), ...
            'FontSize', 6, 'FontWeight', 'bold', 'Color', 'black', ...
            'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', ...
            'BackgroundColor', 'yellow', 'EdgeColor', 'black');
    end
end

%% 11. TÍTULOS
xlabel('x_1', 'FontSize', 13, 'FontWeight', 'bold');
ylabel('x_2', 'FontSize', 13, 'FontWeight', 'bold');
title(sprintf('Multistart: Mejor Trayectoria de 50 Ejecuciones (%d iter)\nInicio: [%.1f, %.1f] → Final: [%.1f, %.1f] | f = %.6e', ...
    size(trajectory_multistart_best, 1)-1, traj_2d(1,1), traj_2d(1,2), traj_2d(end,1), traj_2d(end,2), ...
    griewank_2d(traj_2d(end,1), traj_2d(end,2))), ...
    'FontSize', 12, 'FontWeight', 'bold');

grid on; grid minor;
hold off;

fprintf('\n✓ Visualización completada.\n');
