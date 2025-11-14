%% ========================================
%% DESCENSO POR GRADIENTE CON fmincon
%% CONSTRAINED - CON TRAYECTORIA
%% ========================================
myObjective = @(x) 1 + sum(x.^2)/4000 - prod(cos(x./sqrt((1:5)')));

x0 = [-256.8462; 242.7632; -121.8835; 40.7421; -320.9286];

% RESTRICCIONES DE CAJA
lb = -600 * ones(5, 1);
ub = 600 * ones(5, 1);

% ALMACENAR TRAYECTORIA
global trajectory_fmincon;
trajectory_fmincon = [];

% OutputFcn para guardar cada iteración
outputFcn = @(x, optimValues, state) saveTrajectory_fmincon(x, optimValues, state);

options = optimoptions('fmincon', ...
    'Algorithm', 'interior-point', ...
    'OutputFcn', outputFcn, ...
    'Display', 'iter', ...
    'MaxIterations', 10000, ...
    'TolFun', 1e-6, ...
    'TolX', 1e-6);

[x_opt, f_opt, exitflag, output] = fmincon(myObjective, x0, [], [], [], [], lb, ub, [], options);

%% MOSTRAR TRAYECTORIA GUARDADA
fprintf('\n========== TRAYECTORIA COMPLETA (fmincon) ==========\n');
fprintf('Iteraciones: %d\n', size(trajectory_fmincon, 1));
fprintf('Primera fila (inicial): [%.4f, %.4f, %.4f, %.4f, %.4f]\n', trajectory_fmincon(1, :));
fprintf('Última fila (final): [%.4f, %.4f, %.4f, %.4f, %.4f]\n', trajectory_fmincon(end, :));

%% GUARDAR EN ARCHIVO
save('trajectory_fmincon.mat', 'trajectory_fmincon');
fprintf('\n✓ Trayectoria guardada en trajectory_fmincon.mat\n');

%% ========== FUNCIÓN AUXILIAR ==========
function stop = saveTrajectory_fmincon(x, optimValues, state)
    global trajectory_fmincon;
    if strcmp(state, 'iter') || strcmp(state, 'init')
        trajectory_fmincon = [trajectory_fmincon; x'];
    end
    stop = false;
end

