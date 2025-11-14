%% ========================================
%% VISUALIZAR TRAYECTORIA DE 18 PUNTOS
%% ========================================
clear; clc; close all;

%% 1. CARGAR TRAYECTORIA
load('trajectory_data.mat', 'trajectory');

fprintf('Trayectoria cargada: %d puntos\n', size(trajectory, 1));

%% 2. FUNCIÓN GRIEWANK EN 2D (proyección x1-x2 con x3=x4=x5=0)
griewank_2d = @(x1, x2) 1 + (x1.^2 + x2.^2)/4000 - cos(x1/sqrt(1)).*cos(x2/sqrt(2));

%% 3. CREAR MAPA DE CONTORNOS
x1_range = linspace(-300, 150, 200);
x2_range = linspace(-100, 300, 200);
[X1, X2] = meshgrid(x1_range, x2_range);
F = griewank_2d(X1, X2);

figure('Position', [100, 100, 1400, 800]);

%% 4. CONTORNOS + RELLENO DE COLORES
contourf(X1, X2, F, 30, 'LineColor', 'none');
hold on;
contour(X1, X2, F, 15, 'LineWidth', 0.5, 'Color', [0.3 0.3 0.3]);
colormap('jet');
cbar = colorbar;
cbar.Label.String = 'f(x_1, x_2)';

%% 5. PROYECTAR TRAYECTORIA A 2D (x1, x2)
traj_2d = trajectory(:, 1:2); % Solo primeras 2 componentes

% DIBUJAR LÍNEA DE TRAYECTORIA (sin Alpha para compatibilidad)
plot(traj_2d(:,1), traj_2d(:,2), ...
    'w-', 'LineWidth', 2.5);
% DIBUJAR PUNTOS ITERATIVOS
plot(traj_2d(:,1), traj_2d(:,2), ...
    'o', 'Color', 'white', 'MarkerSize', 8, 'MarkerFaceColor', 'yellow', 'MarkerEdgeColor', 'black', 'LineWidth', 1.5);

% PUNTO INICIAL (círculo grande)
plot(traj_2d(1,1), traj_2d(1,2), ...
    'o', 'MarkerSize', 16, 'Color', 'white', 'MarkerFaceColor', 'red', 'MarkerEdgeColor', 'black', 'LineWidth', 2);

% PUNTO FINAL (estrella grande)
plot(traj_2d(end,1), traj_2d(end,2), ...
    '*', 'MarkerSize', 20, 'Color', 'green', 'LineWidth', 2);

% ÓPTIMO TEÓRICO EN 2D (0, 0)
plot(0, 0, '^', 'MarkerSize', 14, 'Color', 'cyan', 'MarkerFaceColor', 'cyan', 'MarkerEdgeColor', 'black', 'LineWidth', 2);

%% 6. ANOTACIONES DE ITERACIONES
for i = 1:size(traj_2d, 1)
    if mod(i, 3) == 1 || i == size(traj_2d, 1) % Etiqueta cada 3 puntos + último
        text(traj_2d(i,1), traj_2d(i,2), sprintf('%d', i-1), ...
            'FontSize', 8, 'FontWeight', 'bold', 'Color', 'black', ...
            'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', ...
            'BackgroundColor', 'yellow', 'EdgeColor', 'black');
    end
end

%% 7. LEYENDA Y ETIQUETAS
xlabel('x_1', 'FontSize', 13, 'FontWeight', 'bold');
ylabel('x_2', 'FontSize', 13, 'FontWeight', 'bold');
title(sprintf('Trayectoria de Descenso por Gradiente - Griewank (18 iteraciones)\nInicio: [%.2f, %.2f] → Final: [%.2f, %.2f]', ...
    traj_2d(1,1), traj_2d(1,2), traj_2d(end,1), traj_2d(end,2)), ...
    'FontSize', 14, 'FontWeight', 'bold');

grid on; grid minor;
legend('Óptimo teórico (0,0)', 'Inicio (iteración 0)', 'Final (iteración 17)', ...
    'Location', 'northwest', 'FontSize', 11);

hold off;

%% 8. TABLA DE VALORES
fprintf('\n========== VALORES EN CADA ITERACIÓN ==========\n');
fprintf('Iter |     x1     |     x2     |    f(x1,x2)   \n');
fprintf('-----|------------|------------|---------------\n');
for i = 1:size(trajectory, 1)
    f_2d = griewank_2d(traj_2d(i,1), traj_2d(i,2));
    fprintf('%3d  | %10.4f | %10.4f | %13.6f\n', i-1, traj_2d(i,1), traj_2d(i,2), f_2d);
end

fprintf('\n✓ Visualización completada.\n');
