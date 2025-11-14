%% ========================================
%% VISUALIZAR HISTOGRAMA fmincon
%% ========================================
clear; clc; close all;

load('multistart_fmincon_results.mat', 'all_f_values_con');

fprintf('fmincon: %d ejecuciones cargadas\n', length(all_f_values_con));

figure('Position',[100,100,1200,450]);

% Histograma
subplot(1,2,1);
histogram(all_f_values_con, 30, 'FaceColor',[0.8 0.2 0.2], 'EdgeColor','none');
xlabel('f(x) final'); 
ylabel('Frecuencia');
title('Multistart + fmincon: Histograma de valores finales');
grid on;

hold off;

fprintf('\nEstadísticas:\n');
fprintf('Q1 (25%%): %.6e\n', q1);
fprintf('Mediana: %.6e\n', med);
fprintf('Q3 (75%%): %.6e\n', q3);
fprintf('Rango intercuartílico: %.6e\n', q3 - q1);

fprintf('\n✓ Visualización completada.\n');