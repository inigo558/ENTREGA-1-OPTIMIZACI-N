%% ============= CASO B - LOGARITHMIC BARRIER METHOD =============
clear all; close all; clc;

n = 5;

%% ============= LOGARITHMIC BARRIER METHOD =============
fprintf('\n========== LOGARITHMIC BARRIER METHOD ==========\n');

mu_init = 10;
rho = 0.1;
mu_final = 1e-6;
max_iterations = 50;

% Punto inicial factible
x0 = [9; 9; 9; 9; 21];

fprintf('Punto inicial: [%.4f, %.4f, %.4f, %.4f, %.4f]\n\n', x0);

barrier_values = [];
x_history = [];
iterations_total = 0;
evaluations_total = 0;

% Opciones para fminunc
options = optimoptions('fminunc', 'Display', 'off', 'TolFun', 1e-6, ...
    'TolX', 1e-6, 'MaxIterations', 100, 'Algorithm', 'quasi-newton');

mu = mu_init;
x_current = x0;
iteration_barrier = 0;

while mu > mu_final && iteration_barrier < max_iterations
    iteration_barrier = iteration_barrier + 1;
    
    % Función de barrera
    barrier_only = @(x) objective_casoB(x) - mu * sum(log(-constraints_g_ineq(x)));
    
    % Minimizar con fminunc
    [x_opt, f_barrier, exitflag, output] = fminunc(barrier_only, x_current, options);
    
    % Proyectar a restricciones lineales (x1=x2=x3=x4) Y BOUNDS
    x_opt = project_to_feasible(x_opt);
    
    iterations_total = iterations_total + output.iterations;
    evaluations_total = evaluations_total + output.funcCount;
    
    f_current = objective_casoB(x_opt);
    barrier_values = [barrier_values; f_current];
    x_history = [x_history; x_opt'];
    
    fprintf('Iter %2d: mu = %.2e, f(x) = %.8e\n', iteration_barrier, mu, f_current);
    
    x_current = x_opt;
    mu = rho * mu;
end

x_opt_barrier = x_current;
f_opt_barrier = objective_casoB(x_opt_barrier);

fprintf('\nOptimal point: x = [%.6f, %.6f, %.6f, %.6f, %.6f]\n', x_opt_barrier);
fprintf('Optimal value: f(x*) = %.8e\n', f_opt_barrier);
fprintf('Total iterations: %d\n', iterations_total);
fprintf('Total evaluations: %d\n', evaluations_total);

check_active_constraints(x_opt_barrier);

%% RESULTS TABLE
fprintf('\n============= RESULTS SUMMARY =============\n');
fprintf('Min f: %.8e\n', f_opt_barrier);
fprintf('Max f: %.8e\n', max(barrier_values));
fprintf('Mean f: %.8e\n', mean(barrier_values));
fprintf('Std Dev: %.8e\n', std(barrier_values));
fprintf('Iterations: %d\n', iterations_total);
fprintf('Evaluations: %d\n', evaluations_total);
fprintf('============================================\n\n');

%% ============= FUNCIONES AUXILIARES =============

function f = objective_casoB(x)
    n = length(x);
    f = 1 + (1/4000)*sum(x.^2) - prod(cos(x./sqrt(1:n)'));
end

function g = constraints_g_ineq(x)
    % Todas las restricciones de desigualdad (g <= 0)
    g = [
        % Restricciones no lineales
        (x(4)-9)^2 + (x(5)-17)^2 - 25;
        20.5 + 0.9*sin(0.8*(x(1)-12) + 0.35*(x(5)-14)) - x(5);
        % Bounds: -100 <= xi <= 100
        x(1) - 100;   -100 - x(1);
        x(2) - 100;   -100 - x(2);
        x(3) - 100;   -100 - x(3);
        x(4) - 100;   -100 - x(4);
        x(5) - 100;   -100 - x(5)
    ];
end

function [c, ceq] = constraints_casoB(x)
    % Desigualdades no lineales
    c = [
        (x(4)-9)^2 + (x(5)-17)^2 - 25;
        20.5 + 0.9*sin(0.8*(x(1)-12) + 0.35*(x(5)-14)) - x(5);
        x(1) - 100;   -100 - x(1);
        x(2) - 100;   -100 - x(2);
        x(3) - 100;   -100 - x(3);
        x(4) - 100;   -100 - x(4);
        x(5) - 100;   -100 - x(5)
    ];
    % Igualdades lineales
    ceq = [x(1) - x(2); x(2) - x(3); x(3) - x(4)];
end

function x_proj = project_to_feasible(x)
    % Proyectar x a la restricción x1=x2=x3=x4 Y RESPETAR BOUNDS [-100, 100]
    avg = (x(1) + x(2) + x(3) + x(4)) / 4;
    avg = max(-100, min(100, avg));  % Clamp a [-100, 100]
    x_proj = [avg; avg; avg; avg; max(-100, min(100, x(5)))];
end

function check_active_constraints(x, tol)
    if nargin < 2
        tol = 1e-4;
    end
    [c, ceq] = constraints_casoB(x);
    fprintf('\n----- RESTRICCIONES ACTIVAS -----\n');
    fprintf('Desigualdad 1 [(x4-9)^2+(x5-17)^2<=25]: %s (valor: %.6e)\n', ...
        cond(abs(c(1)) < tol), c(1));
    fprintf('Desigualdad 2 [x5>=20.5+0.9*sin(...)]: %s (valor: %.6e)\n', ...
        cond(abs(c(2)) < tol), c(2));
    fprintf('Bound x1: %s (valor: %.6e)\n', cond(abs(c(3)) < tol || abs(c(4)) < tol), min(abs(c(3)), abs(c(4))));
    fprintf('Igualdad 1 [x1=x2]: %s (valor: %.6e)\n', cond(abs(ceq(1)) < tol), ceq(1));
    fprintf('Igualdad 2 [x2=x3]: %s (valor: %.6e)\n', cond(abs(ceq(2)) < tol), ceq(2));
    fprintf('Igualdad 3 [x3=x4]: %s (valor: %.6e)\n', cond(abs(ceq(3)) < tol), ceq(3));
    fprintf('---------------------------------\n\n');
end

function str = cond(val)
    if val
        str = 'ACTIVA ';
    else
        str = 'INACTIVA';
    end
end
