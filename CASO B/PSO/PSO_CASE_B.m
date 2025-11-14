%% CASO B - PASO 3: PSO Penalizado en 2D (VERSION OPTIMIZADA)
clear all; close all; clc;

%% Parámetros PSO REDUCIDOS para velocidad
num_particles = 30;      
max_iterations = 100;     
num_runs = 10;           
w = 0.7;
c1 = 1.5;
c2 = 1.5;
penalty_pso = 100;

%% Almacenamiento de resultados
resultados = struct('x_opt', {}, 'f_opt', {}, 'iter', {}, 'fun_evals', {}, 'trayectoria', {});
x0_todos = [];
mejor_f = inf;
mejor_x = [];

fprintf('Ejecutando PSO Penalizado en 2D (10 runs - VERSIÓN OPTIMIZADA)...\n\n');
tic;

for run = 1:num_runs
    % Punto inicial
    x0 = -100 + 200*rand(2, 1);
    x0_todos = [x0_todos, x0];
    
    % Inicializar enjambre
    particles = -100 + 200*rand(num_particles, 2);
    velocidades = -10 + 20*rand(num_particles, 2);
    
    % Evaluar función inicial
    f_particles = zeros(num_particles, 1);
    for i = 1:num_particles
        f_particles(i) = objective_penalized_pso_2D(particles(i, :), penalty_pso);
    end
    
    pbest_positions = particles;
    pbest_f = f_particles;
    [gbest_f, gbest_idx] = min(f_particles);
    gbest_position = particles(gbest_idx, :);
    
    fun_evals = num_particles;
    trayectoria = [];
    
    % Iteraciones PSO
    for iter = 1:max_iterations
        for i = 1:num_particles
            % Velocidad
            r1 = rand(1, 2);
            r2 = rand(1, 2);
            velocidades(i, :) = w * velocidades(i, :) + ...
                c1 * r1 .* (pbest_positions(i, :) - particles(i, :)) + ...
                c2 * r2 .* (gbest_position - particles(i, :));
            
            % Posición
            particles(i, :) = particles(i, :) + velocidades(i, :);
            particles(i, :) = max(-100, min(100, particles(i, :)));
            
            % Evaluar
            f_new = objective_penalized_pso_2D(particles(i, :), penalty_pso);
            fun_evals = fun_evals + 1;
            
            trayectoria = [trayectoria, [particles(i, 1); particles(i, 2); f_new]];
            
            % Actualizar pbest
            if f_new < pbest_f(i)
                pbest_f(i) = f_new;
                pbest_positions(i, :) = particles(i, :);
            end
            
            % Actualizar gbest
            if pbest_f(i) < gbest_f
                gbest_f = pbest_f(i);
                gbest_position = pbest_positions(i, :);
            end
        end
    end
    
    % Evaluar en función real
    f_real = objective_2D(gbest_position);
    
    resultados(run).x_opt = gbest_position;
    resultados(run).f_opt = f_real;
    resultados(run).iter = max_iterations;
    resultados(run).fun_evals = fun_evals;
    resultados(run).trayectoria = trayectoria;
    
    if f_real < mejor_f
        mejor_f = f_real;
        mejor_x = gbest_position;
    end
    
    if mod(run, 5) == 0
        fprintf('Ejecución %d/%d completada. Mejor f: %.6e\n', run, num_runs, mejor_f);
    end
end

tiempo_paso3 = toc;

fprintf('\n========== PASO 3: PSO PENALIZADO EN 2D (10 runs - OPTIMIZADO) ==========\n\n');

f_values = [resultados(:).f_opt];
iteraciones = [resultados(:).iter];
evaluaciones = [resultados(:).fun_evals];

fprintf('Mejor f*:              %.15e\n', min(f_values));
fprintf('Mejor x*:              [%.8f, %.8f]\n', mejor_x(1), mejor_x(2));
fprintf('Media f:               %.15e\n', mean(f_values));
fprintf('Desv. estándar f:      %.15e\n', std(f_values));
fprintf('Rango f:               [%.6e, %.6e]\n', min(f_values), max(f_values));
fprintf('Iteraciones promedio:  %.2f\n', mean(iteraciones));
fprintf('Evaluaciones promedio: %.2f\n', mean(evaluaciones));
fprintf('Total iteraciones:     %d\n', sum(iteraciones));
fprintf('Total evaluaciones:    %d\n', sum(evaluaciones));
fprintf('Tiempo total:          %.2f segundos\n\n', tiempo_paso3);

%% Restricciones activas
fprintf('--- Restricciones activas en x* = [%.8f, %.8f] ---\n', mejor_x(1), mejor_x(2));
restricc1 = (mejor_x(1) - 9)^2 + (mejor_x(2) - 17)^2 - 25;
restricc2 = 20.5 + 0.9*sin(0.8*(mejor_x(1) - 12) + 0.35*(mejor_x(2) - 14)) - mejor_x(2);
fprintf('g1 (disco):      %.8e\n', restricc1);
fprintf('g2 (sinusoide):  %.8e\n\n', restricc2);

%% Visualización
figure('Position', [100 100 1000 700]);

subplot(1, 2, 1);
histogram(f_values, 10, 'FaceColor', [1 0.7 0.3], 'EdgeColor', 'black', 'LineWidth', 1.5);
xlabel('Valor objetivo f*', 'FontSize', 11);
ylabel('Frecuencia', 'FontSize', 11);
title('PASO 3: Histograma convergencias (PSO Penalizado 2D)', 'FontSize', 12, 'FontWeight', 'bold');
grid on;

subplot(1, 2, 2);
plot(f_values, 'o-', 'LineWidth', 2, 'MarkerSize', 6, 'Color', [1 0.5 0.2]);
xlabel('Ejecución', 'FontSize', 11);
ylabel('f*', 'FontSize', 11);
title('PASO 3: Valores f* por ejecución', 'FontSize', 12, 'FontWeight', 'bold');
grid on;

savefig('PASO3_pso_penalizado_2d.fig');
print('-dpng', 'PASO3_pso_penalizado_2d.png', '-r150');


fprintf('Gráficos guardados: PASO3_pso_penalizado_2d.png\n');

%% Guardar resultados
save('PASO3_pso_penalizado_2d_resultados.mat', 'resultados', 'mejor_x', 'mejor_f', 'f_values', ...
    'iteraciones', 'evaluaciones', 'tiempo_paso3', 'x0_todos');
fprintf('Resultados guardados en: PASO3_pso_penalizado_2d_resultados.mat\n\n');

% ========================================================================
% FUNCIONES LOCALES
% ========================================================================

function f = objective_2D(x)
    u = x(1);
    v = x(2);
    suma_cuad = 4*u^2 + v^2;
    prod_cos = cos(u) * cos(u/sqrt(2)) * cos(u/sqrt(3)) * cos(u/2) * cos(v/sqrt(5));
    f = 1 + (1/4000)*suma_cuad - prod_cos;
end

function f_pen = objective_penalized_pso_2D(x, penalty_param)
    u = x(1);
    v = x(2);
    
    if u < -100 || u > 100 || v < -100 || v > 100
        f_pen = 1e10;
        return;
    end
    
    f_obj = objective_2D(x);
    
    g1 = (u - 9)^2 + (v - 17)^2 - 25;
    g2 = 20.5 + 0.9*sin(0.8*(u - 12) + 0.35*(v - 14)) - v;
    
    penalty = penalty_param * (max(0, g1)^2 + max(0, g2)^2);
    f_pen = f_obj + penalty;
end


