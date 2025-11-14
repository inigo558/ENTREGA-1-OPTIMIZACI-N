%% ========================================
%% FMINUNC vs FMINCON - 50 EJECUCIONES
%% ========================================
clear; clc; close all;

%% FUNCIÓN OBJETIVO
f = @(x) 1 + (1/4000)*sum(x.^2) - prod(cos(x./sqrt(1:5)'));

%% PARÁMETROS
lb = -600*ones(5, 1);
ub = 600*ones(5, 1);
n_runs = 50;

fprintf('\n========== FMINUNC vs FMINCON (50 ejecuciones) ==========\n');

%% OPCIONES FMINUNC
options_fminunc = optimoptions('fminunc', ...
    'Algorithm', 'quasi-newton', ...
    'Display', 'off', ...
    'MaxIterations', 1000, ...
    'TolFun', 1e-8, ...
    'TolX', 1e-8);

%% OPCIONES FMINCON (SQP)
options_fmincon = optimoptions('fmincon', ...
    'Algorithm', 'sqp', ...
    'Display', 'off', ...
    'MaxIterations', 1000, ...
    'TolFun', 1e-8, ...
    'TolCon', 1e-8, ...
    'TolX', 1e-8);

%% ALMACENAR RESULTADOS
results_fminunc = [];
results_fmincon = [];
best_x_fminunc = [];
best_f_fminunc = inf;
best_x_fmincon = [];
best_f_fmincon = inf;
active_constraints = 0;

tic;
for i = 1:n_runs
    % Punto inicial aleatorio
    x0 = -600 + 1200*rand(5, 1);
    
    % FMINUNC
    [x_opt_u, f_opt_u, ~, output_u] = fminunc(f, x0, options_fminunc);
    results_fminunc = [results_fminunc; f_opt_u, output_u.iterations, output_u.funcCount];
    
    if f_opt_u < best_f_fminunc
        best_f_fminunc = f_opt_u;
        best_x_fminunc = x_opt_u;
    end
    
    % FMINCON (SQP)
    [x_opt_c, f_opt_c, ~, output_c] = fmincon(f, x0, [], [], [], [], lb, ub, [], options_fmincon);
    results_fmincon = [results_fmincon; f_opt_c, output_c.iterations, output_c.funcCount];
    
    if f_opt_c < best_f_fmincon
        best_f_fmincon = f_opt_c;
        best_x_fmincon = x_opt_c;
    end
    
    % Verificar restricciones activas
    if any(abs(x_opt_c - lb) < 1e-3) || any(abs(x_opt_c - ub) < 1e-3)
        active_constraints = active_constraints + 1;
    end
end
time_total = toc;

%% IMPRIMIR RESULTADOS FMINUNC
fprintf('\n===== FMINUNC (50 ejecuciones) =====\n');
fprintf('Mínimo f: %.6e\n', min(results_fminunc(:,1)));
fprintf('Máximo f: %.6e\n', max(results_fminunc(:,1)));
fprintf('Media f: %.6e\n', mean(results_fminunc(:,1)));
fprintf('Desv. estándar: %.6e\n', std(results_fminunc(:,1)));
fprintf('Iteraciones promedio: %.2f\n', mean(results_fminunc(:,2)));
fprintf('Evaluaciones promedio: %.2f\n', mean(results_fminunc(:,3)));
fprintf('Mejor x*: [%.6f, %.6f, %.6f, %.6f, %.6f]\n', best_x_fminunc);
fprintf('Mejor f*: %.6e\n', best_f_fminunc);

%% IMPRIMIR RESULTADOS FMINCON
fprintf('\n===== FMINCON (SQP, 50 ejecuciones) =====\n');
fprintf('Mínimo f: %.6e\n', min(results_fmincon(:,1)));
fprintf('Máximo f: %.6e\n', max(results_fmincon(:,1)));
fprintf('Media f: %.6e\n', mean(results_fmincon(:,1)));
fprintf('Desv. estándar: %.6e\n', std(results_fmincon(:,1)));
fprintf('Iteraciones promedio: %.2f\n', mean(results_fmincon(:,2)));
fprintf('Evaluaciones promedio: %.2f\n', mean(results_fmincon(:,3)));
fprintf('Mejor x*: [%.6f, %.6f, %.6f, %.6f, %.6f]\n', best_x_fmincon);
fprintf('Mejor f*: %.6e\n', best_f_fmincon);

%% ANÁLISIS DE RESTRICCIONES
fprintf('\n===== RESTRICCIONES ACTIVAS =====\n');
fprintf('Activas en %.1f%% de ejecuciones\n', 100*active_constraints/n_runs);
fprintf('Distancia a frontera inferior (-600): %.2f\n', min(best_x_fmincon - lb));
fprintf('Distancia a frontera superior (+600): %.2f\n', min(ub - best_x_fmincon));

fprintf('\nTiempo total: %.4f segundos\n', time_total);

fprintf('\n✓ Análisis completado.\n');
