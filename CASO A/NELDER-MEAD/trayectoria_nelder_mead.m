%% ========================================
%% VISUALIZAR TRAYECTORIA NELDER-MEAD
%% ========================================
clear; clc; close all;

%% 1. CARGAR TRAYECTORIA
load('trajectory_nelder_mead.mat', 'trajectory_nm');

fprintf('Nelder-Mead: %d iteraciones\n', size(trajectory_nm, 1));

%% 2. FUNCIÓN GRIEWANK EN 2D
griewank_2d = @(x1, x2) 1 + (x1.^2 + x2.^2)/4000 - cos(x1/sqrt(1)).*cos(x2/sqrt(2));

%% 3. CREAR MAPA DE CONTORNOS
x1_range = linspace(-300, 150, 200);
x2_range = linspace(-100, 300, 200);
[X1, X2] = meshgrid(x1_range, x2_range);
F = griewank_2d(X1, X2);

figure('Position', [100, 100, 1000, 850]);

%% 4. CONTORNOS + RELLENO
contourf(X1, X2, F, 30, 'LineColor', 'none');
hold on;
contour(X1, X2, F, 15, 'LineWidth', 0.5, 'Color', [0.3 0.3 0.3]);
colormap('jet');
cbar = colorbar;
cbar.Label.String = 'f(x_1, x_2)';

traj_2d = trajectory_nm(:, 1:2);

%% 5. DIBUJAR TRAYECTORIA
plot(traj_2d(:,1), traj_2d(:,2), 'w-', 'LineWidth', 2.5);

%% 6. PUNTOS ITERATIVOS
plot(traj_2d(:,1), traj_2d(:,2), ...
    'o', 'Color', 'white', 'MarkerSize', 8, 'MarkerFaceColor', 'yellow', 'MarkerEdgeColor', 'black', 'LineWidth', 1.5);

%% 7. PUNTO INICIAL
plot(traj_2d(1,1), traj_2d(1,2), ...
    'o', 'MarkerSize', 16, 'Color', 'white', 'MarkerFaceColor', 'red', 'MarkerEdgeColor', 'black', 'LineWidth', 2);

%% 8. PUNTO FINAL
plot(traj_2d(end,1), traj_2d(end,2), ...
    '*', 'MarkerSize', 20, 'Color', 'green', 'LineWidth', 2);

%% 9. ÓPTIMO TEÓRICO
plot(0, 0, '^', 'MarkerSize', 14, 'Color', 'cyan', 'MarkerFaceColor', 'cyan', 'MarkerEdgeColor', 'black', 'LineWidth', 2);

%% 10. ETIQUETAS
for i = 1:size(traj_2d, 1)
    if mod(i, 4) == 1 || i == size(traj_2d, 1)
        text(traj_2d(i,1), traj_2d(i,2), sprintf('%d', i-1), ...
            'FontSize', 7, 'FontWeight', 'bold', 'Color', 'black', ...
            'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', ...
            'BackgroundColor', 'yellow', 'EdgeColor', 'black');
    end
end

%% 11. ETIQUETAS Y FORMATO
xlabel('x_1', 'FontSize', 13, 'FontWeight', 'bold');
ylabel('x_2', 'FontSize', 13, 'FontWeight', 'bold');
title(sprintf('Nelder-Mead (fminsearch) - Griewank 2D (%d iteraciones)\nInicio: [%.1f, %.1f] → Final: [%.1f, %.1f]', ...
    size(trajectory_nm, 1)-1, traj_2d(1,1), traj_2d(1,2), traj_2d(end,1), traj_2d(end,2)), ...
    'FontSize', 13, 'FontWeight', 'bold');

grid on; grid minor;
hold off;

%% 12. TABLA DE VALORES
fprintf('\n========== VALORES EN CADA ITERACIÓN ==========\n');
fprintf('Iter |     x1     |     x2     |    f(x1,x2)   \n');
fprintf('-----|------------|------------|---------------\n');
for i = 1:min(size(trajectory_nm, 1), 50) % Mostrar primeras 50
    f_2d = griewank_2d(traj_2d(i,1), traj_2d(i,2));
    fprintf('%3d  | %10.4f | %10.4f | %13.6f\n', i-1, traj_2d(i,1), traj_2d(i,2), f_2d);
end
if size(trajectory_nm, 1) > 50
    fprintf('...\n');
    for i = max(size(trajectory_nm, 1)-2, 51):size(trajectory_nm, 1)
        f_2d = griewank_2d(traj_2d(i,1), traj_2d(i,2));
        fprintf('%3d  | %10.4f | %10.4f | %13.6f\n', i-1, traj_2d(i,1), traj_2d(i,2), f_2d);
    end
end

fprintf('\n✓ Visualización completada.\n');
