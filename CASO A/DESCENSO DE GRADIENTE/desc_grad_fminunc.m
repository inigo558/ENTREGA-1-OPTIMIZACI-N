%% ========================================
%% DESCENSO POR GRADIENTE CON TRAYECTORIA
%% ========================================
myObjective = @(x) 1 + sum(x.^2)/4000 - prod(cos(x./sqrt((1:5)')));

x0 = [-256.8462; 242.7632; -121.8835; 40.7421; -320.9286];

% ALMACENAR TRAYECTORIA
global trajectory;
trajectory = [];

% OutputFcn para guardar cada iteración
outputFcn = @(x, optimValues, state) saveTrajectory(x, optimValues, state);

options = optimoptions('fminunc', ...
    'OutputFcn', outputFcn, ...
    'Display', 'iter', ...
    'MaxIterations', 10000, ...
    'TolFun', 1e-6, ...
    'TolX', 1e-6);

[x_opt, f_opt, exitflag, output] = fminunc(myObjective, x0, options);

%% MOSTRAR TRAYECTORIA GUARDADA
fprintf('\n========== TRAYECTORIA COMPLETA ==========\n');
fprintf('Iteraciones: %d\n', size(trajectory, 1));
fprintf('Primera fila (inicial): [%.4f, %.4f, %.4f, %.4f, %.4f]\n', trajectory(1, :));
fprintf('Última fila (final): [%.4f, %.4f, %.4f, %.4f, %.4f]\n', trajectory(end, :));

%% GUARDAR EN ARCHIVO
save('trajectory_data.mat', 'trajectory');
fprintf('\n✓ Trayectoria guardada en trajectory_data.mat\n');

%% ========== FUNCIÓN AUXILIAR ==========
function stop = saveTrajectory(x, optimValues, state)
    global trajectory;
    if strcmp(state, 'iter')
        trajectory = [trajectory; x'];
    end
    stop = false;
end
