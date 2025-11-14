%% ========================================
%% MÉTODO HÍBRIDO: PSO + fminunc (Refinamiento)
%% ========================================
clear; clc; close all;

%% FUNCIÓN OBJETIVO 
myObjective = @(x) 1 + sum(x.^2, 2)/4000 - prod(cos(x./sqrt(1:5)), 2);

%% Para fminunc 
myObjective_fminunc = @(x) 1 + sum(x.^2)/4000 - prod(cos(x./sqrt(1:5)'));

%% PARÁMETROS
lb = -600 * ones(1, 5);    % Fila para particleswarm
ub = 600 * ones(1, 5);     % Fila para particleswarm
n = 5;

fprintf('\n========== MÉTODO HÍBRIDO: PSO + fminunc ==========\n');

%% PARÁMETROS PSO
MaxIter_PSO = 1500;
MaxStallIter_PSO = 800;
SwarmSize = 500;
TolFun_PSO = 1e-8;

fprintf('Fase 1 - PSO (Exploración Global):\n');
fprintf('  MaxIteraciones: %d\n', MaxIter_PSO);
fprintf('  SwarmSize: %d\n', SwarmSize);
fprintf('  TolFun: %.0e\n', TolFun_PSO);

%% OPCIONES PSO
options_pso = optimoptions('particleswarm', ...
    'SwarmSize', SwarmSize, ...
    'MaxIterations', MaxIter_PSO, ...
    'MaxStallIterations', MaxStallIter_PSO, ...
    'Display', 'off', ...
    'TolFun', TolFun_PSO, ...
    'InertiaRange', [0.1, 0.9], ...
    'SelfAdjustmentWeight', 1.49, ...
    'SocialAdjustmentWeight', 1.49);

%% FASE 1: EJECUTAR PSO
fprintf('\nFase 1: Ejecutando PSO...\n');
tic;
[x_pso, f_pso, ~, output_pso] = particleswarm(myObjective, n, lb, ub, options_pso);
time_pso = toc;

fprintf('PSO - Óptimo encontrado: f = %.10e\n', f_pso);
fprintf('PSO - Iteraciones: %d\n', output_pso.iterations);
fprintf('PSO - Tiempo: %.4f s\n', time_pso);

%% FASE 2: REFINAMIENTO CON fminunc
fprintf('\nFase 2: Refinamiento con fminunc desde solución PSO...\n');

% Convertir a columna para fminunc
x_pso_col = x_pso';

options_fminunc = optimoptions('fminunc', ...
    'Algorithm', 'quasi-newton', ...
    'Display', 'off', ...
    'MaxIterations', 1000, ...
    'TolFun', 1e-12, ...
    'TolX', 1e-12);

tic;
[x_hybrid, f_hybrid, ~, output_fminunc] = fminunc(myObjective_fminunc, x_pso_col, options_fminunc);
time_fminunc = toc;

fprintf('fminunc - Óptimo refinado: f = %.15e\n', f_hybrid);
fprintf('fminunc - Iteraciones: %d\n', output_fminunc.iterations);
fprintf('fminunc - Evaluaciones: %d\n', output_fminunc.funcCount);
fprintf('fminunc - Tiempo: %.4f s\n', time_fminunc);

%% RESULTADOS FINALES
fprintf('\n========== RESULTADO FINAL HÍBRIDO ==========\n');
fprintf('Óptimo encontrado: [%.6f, %.6f, %.6f, %.6f, %.6f]\n', x_hybrid);
fprintf('Valor función: f(x*) = %.15e\n', f_hybrid);
fprintf('Mejora PSO → Híbrido: %.15e → %.15e (Factor: %.2f)\n', f_pso, f_hybrid, f_pso/f_hybrid);
fprintf('Iteraciones totales: PSO=%d + fminunc=%d\n', output_pso.iterations, output_fminunc.iterations);
fprintf('Evaluaciones totales: PSO=%d + fminunc=%d\n', output_pso.funccount, output_fminunc.funcCount);
fprintf('Tiempo total: %.4f s (PSO: %.4f s + fminunc: %.4f s)\n', time_pso+time_fminunc, time_pso, time_fminunc);

%% GUARDAR DATOS
save('hybrid_result.mat', 'x_pso', 'f_pso', 'x_hybrid', 'f_hybrid', ...
    'output_pso', 'output_fminunc', 'time_pso', 'time_fminunc');

fprintf('\n✓ Método Híbrido completado. Datos guardados.\n');
