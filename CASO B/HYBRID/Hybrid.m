%% CASO B - PASO 4: Método Híbrido (PSO Penalizado + SQP) en 2D (10 runs)
clear all; close all; clc;

%% Opciones para SQP (refinamiento)
options_sqp = optimoptions('fmincon', ...
    'Algorithm', 'sqp', ...
    'Display', 'off', ...
    'MaxIterations', 1000, ...
    'MaxFunctionEvaluations', 10000, ...
    'StepTolerance', 1e-8, ...
    'ConstraintTolerance', 1e-8, ...
    'OptimalityTolerance', 1e-8);

%% Parámetros PSO
num_particles = 30;
max_iterations_pso = 100;
w = 0.7;
c1 = 1.5;
c2 = 1.5;
penalty_pso = 100;

%% Almacenamiento de resultados
num_runs = 10;
resultados = struct('x_opt', {}, 'f_opt', {}, 'iter_pso', {}, 'iter_sqp', {}, ...
    'fun_evals_pso', {}, 'fun_evals_sqp', {}, 'fun_evals_total', {}, 'trayectoria_pso', {}, 'trayectoria_sqp', {});
x0_todos = [];
mejor_f = inf;
mejor_x = [];

fprintf('Ejecutando Método Híbrido PSO+SQP en 2D (10 runs)...\n\n');
tic;

for run = 1:num_runs
    % Punto inicial
    x0 = -100 + 200*rand(2, 1);
    x0_todos = [x0_todos, x0];
    
    % ========================================================================
    % FASE 1: PSO Penalizado (Exploración Global)
    % ========================================================================
    
    % Inicializar enjambre
    particles = -100 + 200*rand(num_particles, 2);
    velocidades = -10 + 20*rand(num_particles, 2);
    
    % Evaluar función inicial
    f_particles = zeros(num_particles, 1);
    for i = 1:num_particles
        f_particles(i) = objective_penalized_pso_2D(particles(i, :), penalty_pso);
    end
    
    pbest_positions = particles;
    pbest_f = f_particles;
    [gbest_f, gbest_idx] = min(f_particles);
    gbest_position = particles(gbest_idx, :);
    
    fun_evals_pso = num_particles;
    trayectoria_pso = [];
    
    % Iteraciones PSO
    for iter = 1:max_iterations_pso
        for i = 1:num_particles
            r1 = rand(1, 2);
            r2 = rand(1, 2);
            velocidades(i, :) = w * velocidades(i, :) + ...
                c1 * r1 .* (pbest_positions(i, :) - particles(i, :)) + ...
                c2 * r2 .* (gbest_position - particles(i, :));
            
            particles(i, :) = particles(i, :) + velocidades(i, :);
            particles(i, :) = max(-100, min(100, particles(i, :)));
            
            f_new = objective_penalized_pso_2D(particles(i, :), penalty_pso);
            fun_evals_pso = fun_evals_pso + 1;
            
            trayectoria_pso = [trayectoria_pso, [particles(i, 1); particles(i, 2); f_new]];
            
            if f_new < pbest_f(i)
                pbest_f(i) = f_new;
                pbest_positions(i, :) = particles(i, :);
            end
            
            if pbest_f(i) < gbest_f
                gbest_f = pbest_f(i);
                gbest_position = pbest_positions(i, :);
            end
        end
    end
    
    x_pso_best = gbest_position;
    f_pso_best = objective_2D(x_pso_best);
    
    % ========================================================================
    % FASE 2: SQP (Refinamiento Local desde PSO)
    % ========================================================================
    
    % Usar mejor solución de PSO como punto inicial para SQP
    [x_sqp_best, f_sqp_best, exitflag_sqp, output_sqp] = fmincon(@objective_2D, x_pso_best, ...
        [], [], [], [], [-100, -100], [100, 100], @constraints_2D, options_sqp);
    
    fun_evals_sqp = output_sqp.funcCount;
    iter_sqp = output_sqp.iterations;
    
    % ========================================================================
    % RESULTADOS FINALES
    % ========================================================================
    
    resultados(run).x_opt = x_sqp_best;
    resultados(run).f_opt = f_sqp_best;
    resultados(run).iter_pso = max_iterations_pso;
    resultados(run).iter_sqp = iter_sqp;
    resultados(run).fun_evals_pso = fun_evals_pso;
    resultados(run).fun_evals_sqp = fun_evals_sqp;
    resultados(run).fun_evals_total = fun_evals_pso + fun_evals_sqp;
    resultados(run).trayectoria_pso = trayectoria_pso;
    
    if f_sqp_best < mejor_f
        mejor_f = f_sqp_best;
        mejor_x = x_sqp_best;
    end
    
    if mod(run, 5) == 0
        fprintf('Ejecución %d/%d completada. PSO: f=%.6e | SQP refinada: f=%.6e\n', ...
            run, num_runs, f_pso_best, f_sqp_best);
    end
end

tiempo_paso4 = toc;

fprintf('\n========== PASO 4: HÍBRIDO (PSO+SQP) EN 2D (10 runs) ==========\n\n');

f_values = [resultados(:).f_opt];
fun_evals_pso_all = [resultados(:).fun_evals_pso];
fun_evals_sqp_all = [resultados(:).fun_evals_sqp];
fun_evals_total = [resultados(:).fun_evals_total];
iter_pso_all = [resultados(:).iter_pso];
iter_sqp_all = [resultados(:).iter_sqp];

fprintf('Mejor f*:              %.15e\n', min(f_values));
fprintf('Mejor x*:              [%.8f, %.8f]\n', mejor_x(1), mejor_x(2));
fprintf('Media f:               %.15e\n', mean(f_values));
fprintf('Desv. estándar f:      %.15e\n', std(f_values));
fprintf('Rango f:               [%.6e, %.6e]\n', min(f_values), max(f_values));
fprintf('\n--- Desglose de evaluaciones ---\n');
fprintf('Evals PSO promedio:    %.2f\n', mean(fun_evals_pso_all));
fprintf('Evals SQP promedio:    %.2f\n', mean(fun_evals_sqp_all));
fprintf('Total evals promedio:  %.2f\n', mean(fun_evals_total));
fprintf('Total evals (50 runs): %d\n', sum(fun_evals_total));
fprintf('Tiempo total:          %.2f segundos\n\n', tiempo_paso4);

%% Restricciones activas
fprintf('--- Restricciones activas en x* = [%.8f, %.8f] ---\n', mejor_x(1), mejor_x(2));
restricc1 = (mejor_x(1) - 9)^2 + (mejor_x(2) - 17)^2 - 25;
restricc2 = 20.5 + 0.9*sin(0.8*(mejor_x(1) - 12) + 0.35*(mejor_x(2) - 14)) - mejor_x(2);
fprintf('g1 (disco):      %.8e\n', restricc1);
fprintf('g2 (sinusoide):  %.8e\n\n', restricc2);

%% Visualización
figure('Position', [100 100 1000 700]);

subplot(1, 2, 1);
histogram(f_values, 10, 'FaceColor', [0.8 0.4 0.8], 'EdgeColor', 'black', 'LineWidth', 1.5);
xlabel('Valor objetivo f*', 'FontSize', 11);
ylabel('Frecuencia', 'FontSize', 11);
title('PASO 4: Histograma convergencias (Híbrido PSO+SQP 2D)', 'FontSize', 12, 'FontWeight', 'bold');
grid on;

subplot(1, 2, 2);
plot(f_values, 'o-', 'LineWidth', 2, 'MarkerSize', 6, 'Color', [0.8 0.2 0.8]);
xlabel('Ejecución', 'FontSize', 11);
ylabel('f*', 'FontSize', 11);
title('PASO 4: Valores f* por ejecución', 'FontSize', 12, 'FontWeight', 'bold');
grid on;

savefig('PASO4_hibrido_2d.fig');
print('-dpng', 'PASO4_hibrido_2d.png', '-r150');
close;

fprintf('Gráficos guardados: PASO4_hibrido_2d.png\n');

%% Guardar resultados
save('PASO4_hibrido_2d_resultados.mat', 'resultados', 'mejor_x', 'mejor_f', 'f_values', ...
    'fun_evals_total', 'tiempo_paso4', 'x0_todos');
fprintf('Resultados guardados en: PASO4_hibrido_2d_resultados.mat\n\n');

% ========================================================================
% FUNCIONES LOCALES
% ========================================================================

function f = objective_2D(x)
    u = x(1);
    v = x(2);
    suma_cuad = 4*u^2 + v^2;
    prod_cos = cos(u) * cos(u/sqrt(2)) * cos(u/sqrt(3)) * cos(u/2) * cos(v/sqrt(5));
    f = 1 + (1/4000)*suma_cuad - prod_cos;
end

function [c, ceq] = constraints_2D(x)
    u = x(1);
    v = x(2);
    c(1) = (u - 9)^2 + (v - 17)^2 - 25;
    c(2) = 20.5 + 0.9*sin(0.8*(u - 12) + 0.35*(v - 14)) - v;
    ceq = [];
end

function f_pen = objective_penalized_pso_2D(x, penalty_param)
    u = x(1);
    v = x(2);
    
    if u < -100 || u > 100 || v < -100 || v > 100
        f_pen = 1e10;
        return;
    end
    
    f_obj = objective_2D(x);
    
    g1 = (u - 9)^2 + (v - 17)^2 - 25;
    g2 = 20.5 + 0.9*sin(0.8*(u - 12) + 0.35*(v - 14)) - v;
    
    penalty = penalty_param * (max(0, g1)^2 + max(0, g2)^2);
    f_pen = f_obj + penalty;
end

