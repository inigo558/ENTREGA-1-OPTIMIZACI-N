%% Validación: ¿La solución final ES factible?
clear all; clc;

load('PASO1_fmincon_2d_resultados.mat', 'resultados', 'mejor_x', 'mejor_f');

u = mejor_x(1);
v = mejor_x(2);

fprintf('========== VALIDACIÓN DE FACTIBILIDAD ==========\n\n');
fprintf('Solución óptima: u = %.8f, v = %.8f\n', u, v);
fprintf('Valor función: f = %.15e\n\n', mejor_f);

%% Verificar restricción 1: Disco
g1 = (u - 9)^2 + (v - 17)^2 - 25;
fprintf('Restricción 1 (Disco): g1 = (u-9)² + (v-17)² - 25\n');
fprintf('  Valor: g1 = %.8e\n', g1);
if g1 <= 1e-6
    fprintf('  ✓ ACTIVA (dentro del disco)\n\n');
else
    fprintf('  ✗ VIOLADA (fuera del disco)\n\n');
end

%% Verificar restricción 2: Sinusoide
g2 = 20.5 + 0.9*sin(0.8*(u - 12) + 0.35*(v - 14)) - v;
fprintf('Restricción 2 (Sinusoide): g2 = 20.5 + 0.9·sin(...) - v ≤ 0\n');
fprintf('  Valor: g2 = %.8e\n', g2);
if g2 <= 1e-6
    fprintf('  ✓ ACTIVA (por encima de sinusoide)\n\n');
else
    fprintf('  ✗ VIOLADA (por debajo de sinusoide)\n\n');
end

%% Verificar caja
fprintf('Restricción 3 (Caja): -100 ≤ u, v ≤ 100\n');
fprintf('  u = %.2f ∈ [-100, 100]: %s\n', u, iif(u >= -100 && u <= 100, '✓', '✗'));
fprintf('  v = %.2f ∈ [-100, 100]: %s\n\n', v, iif(v >= -100 && v <= 100, '✓', '✗'));

%% Resumen
fprintf('========== RESULTADO ==========\n');
if (g1 <= 1e-6) && (g2 <= 1e-6) && (u >= -100 && u <= 100 && v >= -100 && v <= 100)
    fprintf('✓✓✓ LA SOLUCIÓN ES FACTIBLE ✓✓✓\n');
    fprintf('(Las iteraciones fuera son normales en el proceso)\n');
else
    fprintf('✗✗✗ PROBLEMA: Solución NO factible ✗✗✗\n');
end

function result = iif(condition, true_val, false_val)
    if condition
        result = true_val;
    else
        result = false_val;
    end
end


