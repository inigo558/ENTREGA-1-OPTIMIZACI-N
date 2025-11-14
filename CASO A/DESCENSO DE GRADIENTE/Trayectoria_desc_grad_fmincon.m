%% ========================================
%% COMPARAR fminunc vs fmincon LADO A LADO
%% ========================================

%% 1. CARGAR AMBAS TRAYECTORIAS
load('trajectory_data.mat', 'trajectory');          % fminunc
load('trajectory_fmincon.mat', 'trajectory_fmincon'); % fmincon

fprintf('fminunc: %d iteraciones\n', size(trajectory, 1));
fprintf('fmincon: %d iteraciones\n', size(trajectory_fmincon, 1));

%% 2. FUNCIÓN GRIEWANK EN 2D
griewank_2d = @(x1, x2) 1 + (x1.^2 + x2.^2)/4000 - cos(x1/sqrt(1)).*cos(x2/sqrt(2));

%% 3. CREAR MAPA DE CONTORNOS
x1_range = linspace(-300, 150, 200);
x2_range = linspace(-100, 300, 200);
[X1, X2] = meshgrid(x1_range, x2_range);
F = griewank_2d(X1, X2);

%% 4. CREAR FIGURA CON DOS SUBPLOTS
figure('Position', [50, 50, 1600, 700]);

%% ========== SUBPLOT 1: fminunc ==========
subplot(1, 2, 1);
contourf(X1, X2, F, 30, 'LineColor', 'none');
hold on;
contour(X1, X2, F, 15, 'LineWidth', 0.5, 'Color', [0.3 0.3 0.3]);
colormap('jet');

traj1_2d = trajectory(:, 1:2);

% Línea de trayectoria
plot(traj1_2d(:,1), traj1_2d(:,2), 'w-', 'LineWidth', 2.5);

% Puntos
plot(traj1_2d(:,1), traj1_2d(:,2), ...
    'o', 'Color', 'white', 'MarkerSize', 8, 'MarkerFaceColor', 'yellow', 'MarkerEdgeColor', 'black', 'LineWidth', 1.5);

% Inicio (rojo)
plot(traj1_2d(1,1), traj1_2d(1,2), ...
    'o', 'MarkerSize', 16, 'Color', 'white', 'MarkerFaceColor', 'red', 'MarkerEdgeColor', 'black', 'LineWidth', 2);

% Final (verde)
plot(traj1_2d(end,1), traj1_2d(end,2), ...
    '*', 'MarkerSize', 20, 'Color', 'green', 'LineWidth', 2);

% Óptimo (cyan)
plot(0, 0, '^', 'MarkerSize', 14, 'Color', 'cyan', 'MarkerFaceColor', 'cyan', 'MarkerEdgeColor', 'black', 'LineWidth', 2);

% Etiquetas
for i = 1:size(traj1_2d, 1)
    if mod(i, 3) == 1 || i == size(traj1_2d, 1)
        text(traj1_2d(i,1), traj1_2d(i,2), sprintf('%d', i-1), ...
            'FontSize', 7, 'FontWeight', 'bold', 'Color', 'black', ...
            'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', ...
            'BackgroundColor', 'yellow', 'EdgeColor', 'black');
    end
end

xlabel('x_1', 'FontSize', 12, 'FontWeight', 'bold');
ylabel('x_2', 'FontSize', 12, 'FontWeight', 'bold');
title(sprintf('fminunc (%d iteraciones)\nInicio: [%.1f, %.1f] → Final: [%.1f, %.1f]', ...
    size(trajectory, 1)-1, traj1_2d(1,1), traj1_2d(1,2), traj1_2d(end,1), traj1_2d(end,2)), ...
    'FontSize', 12, 'FontWeight', 'bold', 'Color', 'white');
grid on; grid minor;
hold off;

%% ========== SUBPLOT 2: fmincon ==========
subplot(1, 2, 2);
contourf(X1, X2, F, 30, 'LineColor', 'none');
hold on;
contour(X1, X2, F, 15, 'LineWidth', 0.5, 'Color', [0.3 0.3 0.3]);
colormap('jet');

traj2_2d = trajectory_fmincon(:, 1:2);

% Línea de trayectoria
plot(traj2_2d(:,1), traj2_2d(:,2), 'w-', 'LineWidth', 2.5);

% Puntos
plot(traj2_2d(:,1), traj2_2d(:,2), ...
    'o', 'Color', 'white', 'MarkerSize', 8, 'MarkerFaceColor', 'yellow', 'MarkerEdgeColor', 'black', 'LineWidth', 1.5);

% Inicio (rojo)
plot(traj2_2d(1,1), traj2_2d(1,2), ...
    'o', 'MarkerSize', 16, 'Color', 'white', 'MarkerFaceColor', 'red', 'MarkerEdgeColor', 'black', 'LineWidth', 2);

% Final (verde)
plot(traj2_2d(end,1), traj2_2d(end,2), ...
    '*', 'MarkerSize', 20, 'Color', 'green', 'LineWidth', 2);

% Óptimo (cyan)
plot(0, 0, '^', 'MarkerSize', 14, 'Color', 'cyan', 'MarkerFaceColor', 'cyan', 'MarkerEdgeColor', 'black', 'LineWidth', 2);

% Etiquetas
for i = 1:size(traj2_2d, 1)
    if mod(i, 3) == 1 || i == size(traj2_2d, 1)
        text(traj2_2d(i,1), traj2_2d(i,2), sprintf('%d', i-1), ...
            'FontSize', 7, 'FontWeight', 'bold', 'Color', 'black', ...
            'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', ...
            'BackgroundColor', 'yellow', 'EdgeColor', 'black');
    end
end

xlabel('x_1', 'FontSize', 12, 'FontWeight', 'bold');
ylabel('x_2', 'FontSize', 12, 'FontWeight', 'bold');
title(sprintf('fmincon (%d iteraciones)\nInicio: [%.1f, %.1f] → Final: [%.1f, %.1f]', ...
    size(trajectory_fmincon, 1)-1, traj2_2d(1,1), traj2_2d(1,2), traj2_2d(end,1), traj2_2d(end,2)), ...
    'FontSize', 12, 'FontWeight', 'bold', 'Color', 'white');
grid on; grid minor;
hold off;

%% LEYENDA GLOBAL
sgtitle('Comparación: fminunc vs fmincon - Griewank 2D (x₃=x₄=x₅=0)', ...
    'FontSize', 14, 'FontWeight', 'bold');

fprintf('\n✓ Comparación lado a lado completada.\n');
