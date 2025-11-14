%% CASO B - PASO 1: fmincon en 2D (50 ejecuciones)

clear all; close all; clc;

%% Opciones de fmincon CON OUTPUT
options = optimoptions('fmincon', ...
    'Algorithm', 'sqp', ...
    'Display', 'off', ...
    'MaxIterations', 1000, ...
    'MaxFunctionEvaluations', 10000, ...
    'StepTolerance', 1e-8, ...
    'ConstraintTolerance', 1e-8, ...
    'OptimalityTolerance', 1e-8, ...
    'OutputFcn', @outfun);  

%% Variables globales para capturar iteraciones
global iter_history iter_count;
iter_history = [];  
iter_count = 0;

%% Almacenamiento de resultados
num_runs = 50;
resultados = struct('x_opt', {}, 'f_opt', {}, 'iter', {}, 'fun_evals', {}, 'exitflag', {}, 'trayectoria', {});
x0_todos = []; 
mejor_f = inf;
mejor_x = [];

fprintf('Ejecutando 50 optimizaciones con fmincon en 2D...\n\n');
tic;

for run = 1:num_runs
    % Punto inicial aleatorio
    x0 = -100 + 200*rand(2, 1);
    x0_todos = [x0_todos, x0];  
    
    % Reiniciar historial de iteraciones para esta ejecución
    iter_history = [];
    iter_count = 0;
    
    % Ejecutar fmincon
    [x_opt, f_opt, exitflag, output] = fmincon(@objective_2D, x0, [], [], [], [], ...
        [-100, -100], [100, 100], @constraints_2D, options);
    
    % Almacenar
    resultados(run).x_opt = x_opt;
    resultados(run).f_opt = f_opt;
    resultados(run).iter = output.iterations;
    resultados(run).fun_evals = output.funcCount;
    resultados(run).exitflag = exitflag;
    resultados(run).trayectoria = iter_history;  
    
    if f_opt < mejor_f
        mejor_f = f_opt;
        mejor_x = x_opt;
    end
    
    if mod(run, 10) == 0
        fprintf('Ejecución %d/%d completada. Mejor f encontrado: %.6e | Iteraciones capturadas: %d\n', ...
            run, num_runs, mejor_f, size(iter_history, 2));
    end
end

tiempo_paso1 = toc;

fprintf('\n========== PASO 1: FMINCON EN 2D (50 runs) ==========\n\n');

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
fprintf('Tiempo total:          %.2f segundos\n\n', tiempo_paso1);

%% Restricciones activas
fprintf('--- Restricciones activas en x* = [%.8f, %.8f] ---\n', mejor_x(1), mejor_x(2));
restricc1 = (mejor_x(1) - 9)^2 + (mejor_x(2) - 17)^2 - 25;
restricc2 = 20.5 + 0.9*sin(0.8*(mejor_x(1) - 12) + 0.35*(mejor_x(2) - 14)) - mejor_x(2);
fprintf('g1 (disco):      %.8e (activa si ≈ 0)\n', restricc1);
fprintf('g2 (sinusoide):  %.8e (activa si ≈ 0)\n', restricc2);

%% Visualización rápida (histograma)
figure('Position', [100 100 1000 700]);

subplot(1, 2, 1);
histogram(f_values, 20, 'FaceColor', [0.3 0.5 0.9], 'EdgeColor', 'black', 'LineWidth', 1.5);
xlabel('Valor objetivo f*', 'FontSize', 11);
ylabel('Frecuencia', 'FontSize', 11);
title('PASO 1: Histograma convergencias (fmincon 2D)', 'FontSize', 12, 'FontWeight', 'bold');
grid on;

subplot(1, 2, 2);
plot(f_values, 'o-', 'LineWidth', 2, 'MarkerSize', 6, 'Color', [0.2 0.4 0.8]);
xlabel('Ejecución', 'FontSize', 11);
ylabel('f*', 'FontSize', 11);
title('PASO 1: Valores f* por ejecución', 'FontSize', 12, 'FontWeight', 'bold');
grid on;

savefig('PASO1_fmincon_2d.fig');
print('-dpng', 'PASO1_fmincon_2d.png', '-r150');
close;

fprintf('\nGráficos guardados: PASO1_fmincon_2d.png\n');

%% Guardar resultados (INCLUYE x0_todos Y trayectorias)
save('PASO1_fmincon_2d_resultados.mat', 'resultados', 'mejor_x', 'mejor_f', 'f_values', ...
    'iteraciones', 'evaluaciones', 'tiempo_paso1', 'x0_todos');
fprintf('Resultados guardados en: PASO1_fmincon_2d_resultados.mat\n\n');

% ========================================================================
% FUNCIONES LOCALES
% ========================================================================

function f = objective_2D(x)
    % Función objetivo en 2D reducido
    u = x(1);
    v = x(2);
    suma_cuad = 4*u^2 + v^2;
    prod_cos = cos(u) * cos(u/sqrt(2)) * cos(u/sqrt(3)) * cos(u/2) * cos(v/sqrt(5));
    f = 1 + (1/4000)*suma_cuad - prod_cos;
end

function [c, ceq] = constraints_2D(x)
    % Restricciones no lineales en 2D
    u = x(1);
    v = x(2);
    
    % Restricción 1: (u - 9)^2 + (v - 17)^2 <= 25 (disco)
    c(1) = (u - 9)^2 + (v - 17)^2 - 25;
    
    % Restricción 2: v >= 20.5 + 0.9*sin(0.8*(u - 12) + 0.35*(v - 14))
    c(2) = 20.5 + 0.9*sin(0.8*(u - 12) + 0.35*(v - 14)) - v;
    
    ceq = [];
end

function stop = outfun(x, optimValues, state)
    % Función de salida para capturar iteraciones
    global iter_history iter_count;
    stop = false;
    
    if strcmp(state, 'iter')
        iter_count = iter_count + 1;
        % Guardar posición actual y valor de función
        iter_history = [iter_history, [x(1); x(2); optimValues.fval]];
    end
end
