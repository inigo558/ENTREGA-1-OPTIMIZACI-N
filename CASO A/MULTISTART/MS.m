%% ========================================
%% MULTISTART CON NELDER-MEAD
%% GUARDANDO LA MEJOR TRAYECTORIA
%% ========================================
clear; clc; close all;

rng(42);

myObjective = @(x) 1 + sum(x.^2)/4000 - prod(cos(x./sqrt((1:5)')));

%% PARÁMETROS
domain_lower = -600;
domain_upper = 600;
n = 5;
num_starts = 50;

%% ALMACENAMIENTO
all_f_values = [];
all_trajectories = {};
best_f = inf;
best_trajectory = [];
best_idx = 0;

fprintf('\n========== MULTISTART NELDER-MEAD (50 lanzamientos) ==========\n');

%% OPCIONES PARA fminsearch (sin OutputFcn para este loop rápido)
options = optimset( ...
    'Display', 'off', ...
    'MaxIter', 10000, ...
    'MaxFunEvals', 50000, ...
    'TolFun', 1e-6, ...
    'TolX', 1e-6);

%% LOOP: 50 EJECUCIONES
for trial = 1:num_starts
    % Punto inicial aleatorio
    x0 = domain_lower + (domain_upper - domain_lower) * rand(n, 1);
    
    % Nelder-Mead
    [x_opt, f_opt, ~, output] = fminsearch(myObjective, x0, options);
    
    % Guardar resultado
    all_f_values = [all_f_values; f_opt];
    
    % Actualizar mejor solución
    if f_opt < best_f
        best_f = f_opt;
        best_idx = trial;
    end
    
    if mod(trial, 10) == 0
        fprintf('Ejecución %d/%d: f = %.6e\n', trial, num_starts, f_opt);
    end
end

fprintf('\n========== RESULTADOS ESTADÍSTICOS ==========\n');
fprintf('Mínimo f: %.6e\n', min(all_f_values));
fprintf('Máximo f: %.6e\n', max(all_f_values));
fprintf('Media f: %.6e\n', mean(all_f_values));
fprintf('Mediana f: %.6e\n', median(all_f_values));
fprintf('Desv. estándar: %.6e\n', std(all_f_values));
fprintf('Mejor en ejecución: %d\n', best_idx);

%% AHORA: RE-EJECUTAR LA MEJOR EJECUCIÓN GUARDANDO TRAYECTORIA
fprintf('\n========== RE-EJECUTANDO MEJOR EJECUCIÓN CON TRAYECTORIA ==========\n');

global trajectory_multistart_best;
trajectory_multistart_best = [];

outputFcn = @(x, optimValues, state) saveTrajectory_ms(x, optimValues, state);

options_traj = optimset( ...
    'OutputFcn', outputFcn, ...
    'Display', 'iter', ...
    'MaxIter', 10000, ...
    'MaxFunEvals', 50000, ...
    'TolFun', 1e-6, ...
    'TolX', 1e-6);

% Ejecutar de nuevo la mejor ejecución (desde mismo punto que dio best_f)
x0_best = domain_lower + (domain_upper - domain_lower) * rand(n, 1);

% Para reproducibilidad, usamos mismo seed si es posible
% (alternativa: guardar x0 de mejor ejecución en el loop anterior)
for trial = 1:best_idx
    x0_best = domain_lower + (domain_upper - domain_lower) * rand(n, 1);
end

[x_opt_best, f_opt_best, ~, output_best] = fminsearch(myObjective, x0_best, options_traj);

fprintf('\n========== MEJOR EJECUCIÓN ==========\n');
fprintf('Óptimo: [%.4f, %.4f, %.4f, %.4f, %.4f]\n', x_opt_best);
fprintf('f(x*) = %.6e\n', f_opt_best);
fprintf('Iteraciones: %d\n', size(trajectory_multistart_best, 1));

%% GUARDAR
save('multistart_results.mat', 'all_f_values');
save('trajectory_multistart_best.mat', 'trajectory_multistart_best');

fprintf('\n✓ Resultados guardados.\n');


% Tras ejecutar los 50 lanzamientos y tener all_f_values
figure('Position',[100,100,1200,450]);

% Histograma
subplot(1,2,1);
histogram(all_f_values, 30, 'FaceColor',[0.2 0.4 0.8], 'EdgeColor','none');
xlabel('f(x) final'); ylabel('Frecuencia');
title('Multistart: Histograma de valores finales');
grid on;

% Boxplot
subplot(1,2,2);
boxplot(all_f_values, 'Notch','on','Whisker',1.5);
ylabel('f(x) final');
title(sprintf('Boxplot: min=%.3g, Q1=%.3g, med=%.3g, Q3=%.3g, max=%.3g', ...
    min(all_f_values), quantile(all_f_values,0.25), median(all_f_values), ...
    quantile(all_f_values,0.75), max(all_f_values)));
grid on;

% Tasa de éxito (umbral configurable)
threshold = 1e-3;
success_rate = mean(all_f_values < threshold);
fprintf('Tasa de éxito (f < %.1e): %.2f%%\n', threshold, 100*success_rate);


%% ========== FUNCIÓN AUXILIAR ==========
function stop = saveTrajectory_ms(x, optimValues, state)
    global trajectory_multistart_best;
    if strcmp(state, 'iter') || strcmp(state, 'init')
        trajectory_multistart_best = [trajectory_multistart_best; x'];
    end
    stop = false;
end

