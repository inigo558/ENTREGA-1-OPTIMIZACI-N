%% ========================================
%% NELDER-MEAD CON fminsearch
%% CON TRAYECTORIA
%% ========================================
clear; clc; close all;

rng(42);

myObjective = @(x) 1 + sum(x.^2)/4000 - prod(cos(x./sqrt((1:5)')));

x0 = [-256.8462; 242.7632; -121.8835; 40.7421; -320.9286];

% ALMACENAR TRAYECTORIA
global trajectory_nm;
trajectory_nm = [];

% OutputFcn para guardar cada iteración
outputFcn = @(x, optimValues, state) saveTrajectory_nm(x, optimValues, state);

options = optimset( ...
    'OutputFcn', outputFcn, ...
    'Display', 'iter', ...
    'MaxIter', 10000, ...
    'MaxFunEvals', 50000, ...
    'TolFun', 1e-6, ...
    'TolX', 1e-6);

[x_opt, f_opt, exitflag, output] = fminsearch(myObjective, x0, options);

%% MOSTRAR TRAYECTORIA GUARDADA
fprintf('\n========== TRAYECTORIA COMPLETA (fminsearch/Nelder-Mead) ==========\n');
fprintf('Iteraciones: %d\n', size(trajectory_nm, 1));
fprintf('Primera fila (inicial): [%.4f, %.4f, %.4f, %.4f, %.4f]\n', trajectory_nm(1, :));
fprintf('Última fila (final): [%.4f, %.4f, %.4f, %.4f, %.4f]\n', trajectory_nm(end, :));
fprintf('Valor función final: f(x*) = %.6e\n', f_opt);

%% GUARDAR EN ARCHIVO
save('trajectory_nelder_mead.mat', 'trajectory_nm');
fprintf('\n✓ Trayectoria guardada en trajectory_nelder_mead.mat\n');

%% ========== FUNCIÓN AUXILIAR ==========
function stop = saveTrajectory_nm(x, optimValues, state)
    global trajectory_nm;
    if strcmp(state, 'iter') || strcmp(state, 'init')
        trajectory_nm = [trajectory_nm; x'];
    end
    stop = false;
end
