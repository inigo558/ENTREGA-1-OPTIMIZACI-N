%% ========================================
%% MULTISTART CON FMINCON (CONSTRAINED)
%% DIAGNÓSTICO DE MULTIMODALIDAD
%% ========================================
clear; clc; close all;

myObjective = @(x) 1 + sum(x.^2)/4000 - prod(cos(x./sqrt((1:5)')));

%% PARÁMETROS
lb = -600 * ones(5, 1);
ub = 600 * ones(5, 1);
n = 5;
num_starts = 2500;

%% ALMACENAMIENTO
all_f_values = [];
all_iterations = [];
all_evals = [];
best_x_multistart = [];
best_f_multistart = inf;
solutions_at_boundary = 0;

%% OPCIONES PARA fmincon
options = optimoptions('fmincon', ...
    'Algorithm', 'interior-point', ...
    'Display', 'off', ...
    'MaxIterations', 10000, ...
    'TolFun', 1e-6, ...
    'TolX', 1e-6);

%% LOOP: Multistart
tic;
for trial = 1:num_starts
    % Punto inicial aleatorio
    x0 = -600 + 1200 * rand(n, 1);
    
    % fmincon (constrained)
    [x_opt, f_opt, ~, output] = fmincon(myObjective, x0, [], [], [], [], lb, ub, [], options);
    
    % Guardar resultados
    all_f_values = [all_f_values; f_opt];
    all_iterations = [all_iterations; output.iterations];
    all_evals = [all_evals; output.funcCount];
    
    % Actualizar mejor solución
    if f_opt < best_f_multistart
        best_f_multistart = f_opt;
        best_x_multistart = x_opt;
    end
    
    % Verificar si está en frontera
    at_boundary = sum(abs(x_opt - lb) < 1e-3) + sum(abs(x_opt - ub) < 1e-3);
    if at_boundary > 0
        solutions_at_boundary = solutions_at_boundary + 1;
    end
end
total_time_multistart = toc;

%% RESULTADOS ESTADÍSTICOS
fprintf('\n===== MULTISTART (fmincon) - %d EJECUCIONES =====\n', num_starts);
fprintf('Mínimo f: %.6e\n', min(all_f_values));
fprintf('Máximo f: %.6e\n', max(all_f_values));
fprintf('Media f: %.6e\n', mean(all_f_values));
fprintf('Mediana f: %.6e\n', median(all_f_values));
fprintf('Desv. estándar f: %.6e\n', std(all_f_values));
fprintf('\nBest x*: [%.4f, %.4f, %.4f, %.4f, %.4f]\n', best_x_multistart);
fprintf('Best f*: %.6e\n', best_f_multistart);
fprintf('\nIteraciones promedio: %.2f\n', mean(all_iterations));
fprintf('Evaluaciones promedio: %.2f\n', mean(all_evals));
fprintf('Soluciones en frontera: %d/%d (%.1f%%)\n', solutions_at_boundary, num_starts, 100*solutions_at_boundary/num_starts);
fprintf('\nTiempo total: %.4f segundos\n', total_time_multistart);
fprintf('Tiempo promedio por run: %.6f segundos\n', total_time_multistart/num_starts);

%% GUARDAR PARA HISTOGRAMA
save('multistart_fmincon_results.mat', 'all_f_values', 'all_iterations', 'all_evals');

%% HISTOGRAMA
figure('Position', [100, 100, 900, 600]);
histogram(all_f_values, 30, 'FaceColor', [0.8, 0.3, 0.3], 'EdgeColor', 'k', 'LineWidth', 1.2);
xlabel('f(x) final', 'FontSize', 12);
ylabel('Frecuencia', 'FontSize', 12);
title('Multistart + fmincon: Histograma de valores finales', 'FontSize', 14);
grid on;
set(gca, 'FontSize', 11);
savefig('multistart_histograma.fig');
saveas(gcf, 'multistart_histograma.png');


fprintf('\n✓ Resultados guardados. Histograma generado.\n');
