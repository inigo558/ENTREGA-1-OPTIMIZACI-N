% FMINUNC - Optimización sin restricciones (BFGS)
clear all; close all; clc;

% Definir la función objetivo
f = @(x) 1 + (1/4000)*sum(x.^2) - prod(cos(x./sqrt(1:5)'));

% Configurar opciones
options = optimoptions('fminunc', ...
    'Algorithm', 'quasi-newton', ...
    'GradObj', 'off', ...
    'Display', 'off', ...
    'MaxIterations', 1000, ...
    'TolFun', 1e-8, ...
    'TolX', 1e-8);

% Número de ejecuciones
n_runs = 50;
results_fminunc = [];
best_x_fminunc = [];
best_f_fminunc = inf;

% Medir tiempo total
tic;
for i = 1:n_runs
    % Punto inicial aleatorio en [-600, 600]^5
    x0 = -600 + 1200*rand(5, 1);
    
    % Optimizar
    [x_opt, f_opt, exitflag, output] = fminunc(f, x0, options);
    
    % Guardar resultados
    results_fminunc = [results_fminunc; ...
        f_opt, output.iterations, output.funcCount];
    
    % Guardar mejor solución
    if f_opt < best_f_fminunc
        best_f_fminunc = f_opt;
        best_x_fminunc = x_opt;
    end
end
total_time_fminunc = toc;

% Estadísticas
fprintf('\n===== FMINUNC STATISTICS =====\n');
fprintf('Minimum f: %.6e\n', min(results_fminunc(:,1)));
fprintf('Maximum f: %.6e\n', max(results_fminunc(:,1)));
fprintf('Mean f: %.6e\n', mean(results_fminunc(:,1)));
fprintf('Std Dev f: %.6e\n', std(results_fminunc(:,1)));
fprintf('Avg Iterations: %.2f\n', mean(results_fminunc(:,2)));
fprintf('Avg Function Evaluations: %.2f\n', mean(results_fminunc(:,3)));
fprintf('\nBest x*: [%.4f, %.4f, %.4f, %.4f, %.4f]\n', best_x_fminunc);
fprintf('Best f*: %.6e\n', best_f_fminunc);
fprintf('\nTotal Computation Time: %.4f seconds\n', total_time_fminunc);
fprintf('Avg Time per Run: %.4f seconds\n', total_time_fminunc/n_runs);
