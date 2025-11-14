%% CASO B - PASO 2: Penalty Method en 2D (50 ejecuciones)
% Método de penalización con múltiples parámetros
clear all; close all; clc;

%% Opciones para fminunc (método sin restricciones)
options = optimoptions('fminunc', ...
    'Algorithm', 'quasi-newton', ...
    'Display', 'off', ...
    'MaxIterations', 2000, ...
    'MaxFunctionEvaluations', 20000, ...
    'StepTolerance', 1e-8, ...
    'OptimalityTolerance', 1e-8, ...
    'OutputFcn', @outfun);

%% Variables globales para capturar iteraciones
global iter_history iter_count;
iter_history = [];
iter_count = 0;

%% Almacenamiento de resultados
num_runs = 50;
penalty_params = [1, 10, 100, 1000];
resultados = struct('x_opt', {}, 'f_opt', {}, 'f_penalizado', {}, ...
    'iter', {}, 'fun_evals', {}, 'exitflag', {}, 'trayectoria', {});
x0_todos = [];
mejor_f = inf;
mejor_x = [];

fprintf('Ejecutando Penalty Method en 2D (50 runs)...\n\n');
tic;

for run = 1:num_runs
    % Punto inicial aleatorio
    x0 = -100 + 200*rand(2, 1);
    x0_todos = [x0_todos, x0];
    
    x_current = x0;
    total_iters = 0;
    total_fun_evals = 0;
    
    % Resolver con penalización progresiva
    for p_idx = 1:length(penalty_params)
        penalty_param = penalty_params(p_idx);
        
        % Reiniciar historial
        iter_history = [];
        iter_count = 0;
        
        % Ejecutar minimización sin restricciones con penalización
        [x_new, f_pen, exitflag, output] = fminunc(...
            @(x) objective_penalized_2D(x, penalty_param), x_current, options);
        
        % Proyectar a caja [-100, 100]
        x_new = max(-100, min(100, x_new));
        
        % Acumular iteraciones
        total_iters = total_iters + output.iterations;
        total_fun_evals = total_fun_evals + output.funcCount;
        
        % Actualizar punto para siguiente iteración
        x_current = x_new;
    end
    
    % Evaluar en función real (sin penalización)
    f_real = objective_2D(x_current);
    
    % Evaluar con última penalización
    f_pen_final = objective_penalized_2D(x_current, penalty_params(end));
    
    % Almacenar
    resultados(run).x_opt = x_current;
    resultados(run).f_opt = f_real;
    resultados(run).f_penalizado = f_pen_final;
    resultados(run).iter = total_iters;
    resultados(run).fun_evals = total_fun_evals;
    resultados(run).exitflag = exitflag;
    resultados(run).trayectoria = iter_history;
    
    if f_real < mejor_f
        mejor_f = f_real;
        mejor_x = x_current;
    end
    
    if mod(run, 10) == 0
        fprintf('Ejecución %d/%d completada. Mejor f: %.6e\n', run, num_runs, mejor_f);
    end
end

tiempo_paso2 = toc;

fprintf('\n========== PASO 2: PENALTY METHOD EN 2D (50 runs) ==========\n\n');

f_values = [resultados(:).f_opt];
f_penalizados = [resultados(:).f_penalizado];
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
fprintf('Tiempo total:          %.2f segundos\n\n', tiempo_paso2);

%% Restricciones activas
fprintf('--- Restricciones activas en x* = [%.8f, %.8f] ---\n', mejor_x(1), mejor_x(2));
restricc1 = (mejor_x(1) - 9)^2 + (mejor_x(2) - 17)^2 - 25;
restricc2 = 20.5 + 0.9*sin(0.8*(mejor_x(1) - 12) + 0.35*(mejor_x(2) - 14)) - mejor_x(2);
fprintf('g1 (disco):      %.8e\n', restricc1);
fprintf('g2 (sinusoide):  %.8e\n\n', restricc2);

%% Visualización rápida
figure('Position', [100 100 1000 700]);

subplot(1, 2, 1);
histogram(f_values, 20, 'FaceColor', [0.2 0.7 0.3], 'EdgeColor', 'black', 'LineWidth', 1.5);
xlabel('Valor objetivo f*', 'FontSize', 11);
ylabel('Frecuencia', 'FontSize', 11);
title('PASO 2: Histograma convergencias (Penalty Method 2D)', 'FontSize', 12, 'FontWeight', 'bold');
grid on;

subplot(1, 2, 2);
plot(f_values, 'o-', 'LineWidth', 2, 'MarkerSize', 6, 'Color', [0.2 0.7 0.3]);
xlabel('Ejecución', 'FontSize', 11);
ylabel('f*', 'FontSize', 11);
title('PASO 2: Valores f* por ejecución', 'FontSize', 12, 'FontWeight', 'bold');
grid on;

savefig('PASO2_penalty_2d.fig');
print('-dpng', 'PASO2_penalty_2d.png', '-r150');
close;

fprintf('Gráficos guardados: PASO2_penalty_2d.png\n');

%% Guardar resultados
save('PASO2_penalty_2d_resultados.mat', 'resultados', 'mejor_x', 'mejor_f', 'f_values', ...
    'iteraciones', 'evaluaciones', 'tiempo_paso2', 'x0_todos', 'penalty_params');
fprintf('Resultados guardados en: PASO2_penalty_2d_resultados.mat\n\n');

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

function f_pen = objective_penalized_2D(x, penalty_param)
    % Función objetivo con penalización
    u = x(1);
    v = x(2);
    
    % Verificar caja
    if u < -100 || u > 100 || v < -100 || v > 100
        f_pen = 1e10;
        return;
    end
    
    % Función objetivo sin restricciones
    f_obj = objective_2D(x);
    
    % Restricciones
    g1 = (u - 9)^2 + (v - 17)^2 - 25;
    g2 = 20.5 + 0.9*sin(0.8*(u - 12) + 0.35*(v - 14)) - v;
    
    % Penalización: penalidad por violación (solo si g > 0)
    penalty = penalty_param * (max(0, g1)^2 + max(0, g2)^2);
    f_pen = f_obj + penalty;
end

function stop = outfun(x, optimValues, state)
    global iter_history iter_count;
    stop = false;
    
    if strcmp(state, 'iter')
        iter_count = iter_count + 1;
        iter_history = [iter_history, [x(1); x(2); optimValues.fval]];
    end
end
