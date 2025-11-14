% FMINCON - Optimización con restricciones de caja [-600, 600]^5
clear all; close all; clc;

% Definir la función objetivo
f = @(x) 1 + (1/4000)*sum(x.^2) - prod(cos(x./sqrt(1:5)'));

% Restricciones de caja
lb = -600*ones(5, 1);
ub = 600*ones(5, 1);

% Configurar opciones para SQP
options_sqp = optimoptions('fmincon', ...
    'Algorithm', 'sqp', ...
    'Display', 'off', ...
    'MaxIterations', 1000, ...
    'TolFun', 1e-8, ...
    'TolCon', 1e-8, ...
    'TolX', 1e-8);

% Número de ejecuciones
n_runs = 50;
results_fmincon = [];
best_x_fmincon = [];
best_f_fmincon = inf;
active_constraints = 0;

% Medir tiempo total
tic;
for i = 1:n_runs
    % Punto inicial aleatorio en [-600, 600]^5
    x0 = -600 + 1200*rand(5, 1);
    
    % Optimizar
    [x_opt, f_opt, exitflag, output] = ...
        fmincon(f, x0, [], [], [], [], lb, ub, [], options_sqp);
    
    % Guardar resultados
    results_fmincon = [results_fmincon; ...
        f_opt, output.iterations, output.funcCount];
    
    % Guardar mejor solución
    if f_opt < best_f_fmincon
        best_f_fmincon = f_opt;
        best_x_fmincon = x_opt;
    end
    
    % Verificar restricciones activas
    if any(abs(x_opt - lb) < 1e-3) || any(abs(x_opt - ub) < 1e-3)
        active_constraints = active_constraints + 1;
    end
end
total_time_fmincon = toc;

% Estadísticas
fprintf('\n===== FMINCON (SQP) STATISTICS =====\n');
fprintf('Minimum f: %.6e\n', min(results_fmincon(:,1)));
fprintf('Maximum f: %.6e\n', max(results_fmincon(:,1)));
fprintf('Mean f: %.6e\n', mean(results_fmincon(:,1)));
fprintf('Std Dev f: %.6e\n', std(results_fmincon(:,1)));
fprintf('Avg Iterations: %.2f\n', mean(results_fmincon(:,2)));
fprintf('Avg Function Evaluations: %.2f\n', mean(results_fmincon(:,3)));
fprintf('\nBest x*: [%.4f, %.4f, %.4f, %.4f, %.4f]\n', best_x_fmincon);
fprintf('Best f*: %.6e\n', best_f_fmincon);
fprintf('\n===== CONSTRAINT ANALYSIS =====\n');
fprintf('Active constraints in %.1f%% of runs\n', 100*active_constraints/n_runs);
fprintf('\nDistance to lower bound (-600): %.2f\n', min(best_x_fmincon - lb));
fprintf('Distance to upper bound (+600): %.2f\n', min(ub - best_x_fmincon));
fprintf('\nTotal Computation Time: %.4f seconds\n', total_time_fmincon);
fprintf('Avg Time per Run: %.4f seconds\n', total_time_fmincon/n_runs);
