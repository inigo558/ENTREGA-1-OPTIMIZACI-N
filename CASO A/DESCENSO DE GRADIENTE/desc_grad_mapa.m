%% ========================================
%% DESCENSO POR GRADIENTE CON VISUALIZACIÓN
%% ========================================
clear; clc; close all;

%% 1. FUNCIÓN OBJETIVO
myObjective = @(x) 1 + sum(x.^2)/4000 - prod(cos(x./sqrt((1:5)')));

%% 2. PUNTO INICIAL ÚNICO (para ver el progreso bien)
x0 = [-256.8462, 242.7632, -121.8835, 40.7421, -320.9286]';

fprintf('\n========== DESCENSO POR GRADIENTE CON VISUALIZACIÓN ==========\n');
fprintf('Punto inicial x0: %.4f %.4f %.4f %.4f %.4f\n', x0);

%% 3. OPCIONES CON VISUALIZACIÓN
options = optimoptions('fminunc', ...
    'Algorithm', 'quasi-newton', ...
    'GradObj', 'off', ...
    'Display', 'iter', ...
    'MaxIterations', 10000, ...
    'TolFun', 1e-6, ...
    'TolX', 1e-6, ...
    'PlotFcns', {@optimplotfval, @optimplotx, @optimplotstepsize, @optimplotfirstorderopt}); % ← AQUÍ: visualización

%% 4. EJECUTAR OPTIMIZACIÓN
[x_opt, f_opt, exitflag, output] = fminunc(myObjective, x0, options);

fprintf('\n========== RESULTADO ==========\n');
fprintf('Óptimo encontrado: x* = \n');
disp(x_opt');
fprintf('Valor función: f(x*) = %.6e\n', f_opt);
fprintf('Iteraciones: %d\n', output.iterations);
fprintf('Evaluaciones de función: %d\n', output.funcCount);
fprintf('================================\n');
