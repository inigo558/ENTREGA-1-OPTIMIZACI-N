
%% ========================================
%% PSO - VERSIÓN MEJORADA CON COMPARACIÓN
%% ========================================
clear; clc; close all;

%% FUNCIÓN OBJETIVO
myObjective = @(x) 1 + sum(x.^2)/4000 - prod(cos(x./sqrt(1:5)));

%% PARÁMETROS
lb = -600 * ones(1, 5);
ub = 600 * ones(1, 5);
n = 5;

fprintf('\n========== PSO (PARTICLE SWARM OPTIMIZATION) - VERSIÓN MEJORADA ==========\n');

%%  PARÁMETROS AJUSTABLES 
MaxIter = 1500;              
MaxStallIter = 800;          
SwarmSize = 500;             
TolFun = 1e-12;              

fprintf('Configuración:\n');
fprintf('  MaxIteraciones: %d\n', MaxIter);
fprintf('  MaxStallIterations: %d\n', MaxStallIter);
fprintf('  SwarmSize: %d\n', SwarmSize);
fprintf('  TolFun: %.0e\n', TolFun);

%% OPCIONES PSO
options = optimoptions('particleswarm', ...
    'SwarmSize', SwarmSize, ...
    'MaxIterations', MaxIter, ...
    'MaxStallIterations', MaxStallIter, ...
    'Display', 'off', ...
    'TolFun', TolFun, ...
    'InertiaRange', [0.1, 0.9], ...
    'SelfAdjustmentWeight', 1.49, ...
    'SocialAdjustmentWeight', 1.49);

%% EJECUTAR PSO (PRIMERA VEZ)
fprintf('\n--- Ejecución 1: PSO sin tracking ---\n');
[x_opt_pso, f_opt_pso, exitflag, output] = particleswarm(myObjective, n, lb, ub, options);

fprintf('Resultado 1: f(x*) = %.15e\n', f_opt_pso);

%% GUARDAR RESULTADO
save('pso_result.mat', 'x_opt_pso', 'f_opt_pso', 'output');

%% RECONSTRUIR TRAYECTORIA CON SALIDA PERSONALIZADA (SEGUNDA VEZ)
fprintf('\n--- Ejecución 2: PSO con tracking de trayectoria ---\n');

global best_particle_history best_value_history;
best_particle_history = [];
best_value_history = [];

options_tracking = optimoptions('particleswarm', ...
    'SwarmSize', SwarmSize, ...
    'MaxIterations', MaxIter, ...
    'MaxStallIterations', MaxStallIter, ...
    'Display', 'off', ...
    'TolFun', TolFun, ...
    'InertiaRange', [0.1, 0.9], ...
    'SelfAdjustmentWeight', 1.49, ...
    'SocialAdjustmentWeight', 1.49, ...
    'OutputFcn', @outfun_pso);

[x_opt_pso2, f_opt_pso2, ~, output2] = particleswarm(myObjective, n, lb, ub, options_tracking);

fprintf('Resultado 2: f(x*) = %.15e\n', f_opt_pso2);

%% COMPARAR Y QUEDARSE CON LA MEJOR
fprintf('\n========== COMPARACIÓN ==========\n');
fprintf('Ejecución 1: f = %.15e\n', f_opt_pso);
fprintf('Ejecución 2: f = %.15e\n', f_opt_pso2);

if f_opt_pso2 < f_opt_pso
    best_f_pso_final = f_opt_pso2;
    best_x_pso_final = x_opt_pso2;
    iter_final = size(best_particle_history, 1);
    fprintf('Mejor: Ejecución 2 ✓\n');
else
    best_f_pso_final = f_opt_pso;
    best_x_pso_final = x_opt_pso;
    iter_final = output.iterations;
    fprintf('Mejor: Ejecución 1 ✓\n');
    % Copiar trayectoria de la mejor ejecución para visualización posterior
    best_particle_history = [];
    best_value_history = [];
end

%% IMPRIMIR RESULTADO FINAL
fprintf('\n========== MEJOR SOLUCIÓN PSO ==========\n');
fprintf('Óptimo encontrado: [%.6f, %.6f, %.6f, %.6f, %.6f]\n', best_x_pso_final);
fprintf('Valor función: f(x*) = %.15e\n', best_f_pso_final);
fprintf('Iteraciones: %d\n', iter_final);
fprintf('Evaluaciones de función: %d\n', output2.funccount);

%% GUARDAR MEJOR SOLUCIÓN Y TRAYECTORIA
save('pso_best_trajectory.mat', 'best_particle_history', 'best_value_history', ...
    'best_x_pso_final', 'best_f_pso_final');

fprintf('\n✓ PSO completado. Mejor solución guardada.\n');

%% ========== FUNCIÓN AUXILIAR ==========
function stop = outfun_pso(optimValues, state)
    global best_particle_history best_value_history;
    
    if strcmp(state, 'iter')
        best_particle_history = [best_particle_history; optimValues.bestx];
        best_value_history = [best_value_history; optimValues.bestfval];
    end
    
    stop = false;
end
