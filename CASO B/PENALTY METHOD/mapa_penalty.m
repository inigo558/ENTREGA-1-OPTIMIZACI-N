%% Visualización 2D ZOOM: Penalty Method - CASO B

clear all; close all; clc;

fprintf('Cargando resultados del PASO 2...\n');
load('PASO2_penalty_2d_resultados.mat', 'resultados', 'mejor_x', 'mejor_f', 'f_values', 'x0_todos');

x_todos = [];
for i = 1:length(resultados)
    x_todos = [x_todos, resultados(i).x_opt];
end

fprintf('Datos cargados. Mejor f* = %.6e en x* = [%.4f, %.4f]\n\n', mejor_f, mejor_x(1), mejor_x(2));

%% Compilar TODAS las iteraciones
todas_iteraciones = [];
for run = 1:length(resultados)
    trayectoria = resultados(run).trayectoria;
    if ~isempty(trayectoria)
        todas_iteraciones = [todas_iteraciones, trayectoria];
    end
end

fprintf('Total de iteraciones compiladas: %d\n\n', size(todas_iteraciones, 2));

%% Grid
u_zoom = linspace(4, 14, 450);
v_zoom = linspace(18, 23.5, 450);
[U_z, V_z] = meshgrid(u_zoom, v_zoom);

fprintf('Calculando función objetivo en zona de zoom...\n');
F_z = zeros(size(U_z));
for i = 1:size(U_z, 1)
    for j = 1:size(U_z, 2)
        u = U_z(i, j);
        v = V_z(i, j);
        suma_cuad = 4*u^2 + v^2;
        prod_cos = cos(u) * cos(u/sqrt(2)) * cos(u/sqrt(3)) * cos(u/2) * cos(v/sqrt(5));
        F_z(i, j) = 1 + (1/4000)*suma_cuad - prod_cos;
    end
end

fprintf('Grid calculado.\n');

figure('Position', [100 100 1500 1000]);

% Contornos
[C_z_fill, h_z_fill] = contourf(U_z, V_z, F_z, 50);
colormap('bone');  
cbar_z = colorbar;
ylabel(cbar_z, '$f(u,v)$', 'Interpreter', 'latex', 'FontSize', 12);
hold on;

fprintf('Añadiendo líneas de contorno...\n');
[C_z_line, h_z_line] = contour(U_z, V_z, F_z, 35, 'LineWidth', 0.4, 'LineColor', [0.15 0.15 0.15]);

% Disco
theta = linspace(0, 2*pi, 300);
u_circle = 9 + 5*cos(theta);
v_circle = 17 + 5*sin(theta);
plot(u_circle, v_circle, 'b-', 'LineWidth', 3);  

% Sinusoide
fprintf('Calculando frontera sinusoide...\n');
u_sino_z = [];
v_sino_z = [];
for u_val = linspace(4, 14, 500)
    try
        v_val = fzero(@(v) 20.5 + 0.9*sin(0.8*(u_val - 12) + 0.35*(v - 14)) - v, 20);
        if v_val >= 18 && v_val <= 23.5
            u_sino_z = [u_sino_z, u_val];
            v_sino_z = [v_sino_z, v_val];
        end
    catch
    end
end
if ~isempty(u_sino_z)
    [u_sino_z, idx] = sort(u_sino_z);
    v_sino_z = v_sino_z(idx);
    plot(u_sino_z, v_sino_z, '-', 'Color', [0 0.8 0.8], 'LineWidth', 3.5);  % Cian para Penalty
end

% ========================================================================
% TODAS LAS ITERACIONES (pequeñas estrellas verdes)
% ========================================================================
fprintf('Plotando TODAS las iteraciones internas...\n');
if ~isempty(todas_iteraciones)
    u_iters = todas_iteraciones(1, :);
    v_iters = todas_iteraciones(2, :);
    
    dentro_zoom = (u_iters >= 4 & u_iters <= 14) & (v_iters >= 18 & v_iters <= 23.5);
    u_plot = u_iters(dentro_zoom);
    v_plot = v_iters(dentro_zoom);
    
    plot(u_plot, v_plot, '*', 'Color', [0.8 0.9 0.3], 'MarkerSize', 5, 'LineWidth', 0.8);
    
    fprintf('  Iteraciones dentro de zoom: %d\n', sum(dentro_zoom));
end

% ========================================================================
% PUNTOS INICIALES (estrellas MAGENTA - para Penalty)
% ========================================================================
fprintf('Plotando puntos iniciales...\n');
for i = 1:size(x0_todos, 2)
    if x0_todos(1, i) >= 4 && x0_todos(1, i) <= 14 && ...
       x0_todos(2, i) >= 18 && x0_todos(2, i) <= 23.5
        plot(x0_todos(1, i), x0_todos(2, i), '*', 'Color', [1 0 1], ...
            'MarkerSize', 12, 'LineWidth', 1.5);
    end
end

% ========================================================================
% ÓPTIMOS ENCONTRADOS (círculos VERDE CLARO)
% ========================================================================
fprintf('Plotando óptimos encontrados...\n');
distancias = sqrt((x_todos(1,:) - mejor_x(1)).^2 + (x_todos(2,:) - mejor_x(2)).^2);
for i = 1:length(resultados)
    if distancias(i) < 20
        plot(x_todos(1, i), x_todos(2, i), 'o', 'Color', [0.4 0.9 0.4], 'MarkerSize', 8, ...
            'MarkerFaceColor', [0.7 1 0.7], 'MarkerEdgeColor', [0.1 0.7 0.1], 'LineWidth', 1);
    end
end

% ========================================================================
% MEJOR ÓPTIMO (estrella ROJA)
% ========================================================================
plot(mejor_x(1), mejor_x(2), '*', 'Color', [1 0 0], 'MarkerSize', 50, 'LineWidth', 3);

xlabel('$u = x_1$', 'Interpreter', 'latex', 'FontSize', 14, 'FontWeight', 'bold');
ylabel('$v = x_5$', 'Interpreter', 'latex', 'FontSize', 14, 'FontWeight', 'bold');
title('Caso B - PASO 2: Penalty Method', 'FontSize', 15, 'FontWeight', 'bold', 'Interpreter', 'latex');
grid on;
set(gca, 'FontSize', 12, 'GridAlpha', 0.2);
xlim([4 14]);
ylim([18 23.5]);

savefig('PASO2_zoom_penalty.fig');
print('-dpng', 'PASO2_zoom_penalty.png', '-r300');
fprintf('\n✓ Gráfico guardado: PASO2_zoom_penalty.png\n');
fprintf('✓ Figura abierta en pantalla.\n');
