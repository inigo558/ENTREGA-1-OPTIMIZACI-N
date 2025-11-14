%% ========================================
%% VISUALIZAR TRAYECTORIA PSO
%% ========================================
clear; clc; close all;

%% 1. CARGAR TRAYECTORIA
load('pso_best_trajectory.mat', 'best_particle_history', 'best_value_history', ...
    'best_x_pso_final', 'best_f_pso_final');

fprintf('Trayectoria PSO: %d iteraciones\n', size(best_particle_history, 1));
fprintf('Mínimo encontrado: %.10e\n', best_f_pso_final);

%% 2. FUNCIÓN GRIEWANK EN 2D
griewank_2d = @(x1, x2) 1 + (x1.^2 + x2.^2)/4000 - cos(x1/sqrt(1)).*cos(x2/sqrt(2));

%% 3. MAPA DE CONTORNOS
x1_range = linspace(-150, 150, 200);
x2_range = linspace(-150, 150, 200);
[X1, X2] = meshgrid(x1_range, x2_range);
F = griewank_2d(X1, X2);

figure('Position', [100, 100, 1000, 850]);

%% 4. CONTORNOS
contourf(X1, X2, F, 40, 'LineColor', 'none');
hold on;
contour(X1, X2, F, 20, 'LineWidth', 0.5, 'Color', [0.3 0.3 0.3]);
colormap('jet');
cbar = colorbar;
cbar.Label.String = 'f(x_1, x_2)';

traj_2d = best_particle_history(:, 1:2);

%% 5. TRAYECTORIA (línea blanca)
plot(traj_2d(:,1), traj_2d(:,2), 'w-', 'LineWidth', 2);

%% 6. PUNTOS ITERATIVOS
for i = 1:size(traj_2d, 1)
    size_point = 3 + 5*(i/size(traj_2d, 1));
    plot(traj_2d(i,1), traj_2d(i,2), 'o', 'Color', 'yellow', ...
    'MarkerSize', size_point, 'MarkerEdgeColor', 'black');
end

%% 7. INICIO
plot(traj_2d(1,1), traj_2d(1,2), 'o', 'MarkerSize', 16, ...
    'Color', 'white', 'MarkerFaceColor', 'red', 'MarkerEdgeColor', 'black', 'LineWidth', 2);

%% 8. FINAL
plot(traj_2d(end,1), traj_2d(end,2), '*', 'MarkerSize', 20, ...
    'Color', 'green', 'LineWidth', 2);

%% 9. ÓPTIMO TEÓRICO
plot(0, 0, '^', 'MarkerSize', 14, 'Color', 'cyan', 'MarkerFaceColor', 'cyan', ...
    'MarkerEdgeColor', 'black', 'LineWidth', 2);
text(15, 15, 'Óptimo teórico (0,0)', 'FontSize', 10, 'FontWeight', 'bold', ...
    'Color', 'cyan', 'BackgroundColor', 'black');

%% 10. ETIQUETAS
for i = 1:max(1, round(size(traj_2d, 1)/20)):size(traj_2d, 1)
    text(traj_2d(i,1), traj_2d(i,2), sprintf('%d', i-1), ...
        'FontSize', 6, 'FontWeight', 'bold', 'Color', 'black', ...
        'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', ...
        'BackgroundColor', 'yellow', 'EdgeColor', 'black');
end

%% 11. TÍTULOS
xlabel('x_1', 'FontSize', 13, 'FontWeight', 'bold');
ylabel('x_2', 'FontSize', 13, 'FontWeight', 'bold');
title(sprintf('PSO - Trayectoria de Mejor Partícula (%d iteraciones)\nInicio: [%.2f, %.2f] → Final: [%.6f, %.6f] | f = %.2e', ...
    size(best_particle_history, 1)-1, traj_2d(1,1), traj_2d(1,2), traj_2d(end,1), traj_2d(end,2), best_f_pso_final), ...
    'FontSize', 12, 'FontWeight', 'bold');
grid on; grid minor;
xlim([-150, 150]);
ylim([-150, 150]);
hold off;

%% 12. CONVERGENCIA
figure('Position', [1100, 100, 700, 600]);
semilogy(1:length(best_value_history), best_value_history, 'b-', 'LineWidth', 2);
xlabel('Iteración', 'FontSize', 12, 'FontWeight', 'bold');
ylabel('Mejor f(x)', 'FontSize', 12, 'FontWeight', 'bold');
title('PSO: Convergencia (escala logarítmica)', 'FontSize', 12, 'FontWeight', 'bold');
grid on; grid minor;

fprintf('\n✓ Visualización completada.\n');

