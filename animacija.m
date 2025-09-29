%% fractional_freefall_convergence_animation.m
clear; clc; close all;

%% Podaci
t_data = [0.20190, 0.37776, 0.40388, 0.49471, 0.51498, 0.60607]';
y_data = [0.2000, 0.7000, 0.8000, 1.2000, 1.3000, 1.8000]';

g_alpha = 9.804;        % približno
alpha_start = 1.5;    % početna vrednost α
alpha_end = 2.0;      % konačna vrednost α
h_start = 1e-2;       % početni h
h_end = 1e-5;         % konačni h

t_fine = linspace(min(t_data), max(t_data), 200);

%% Broj koraka animacije
n_steps = 50;

%% Kreiraj figure
figure; hold on; grid on;
plot(t_fine, g_alpha/2 * t_fine.^2, 'k--', 'LineWidth', 2, 'DisplayName','y = g/2 t^2'); 
plot(t_data, y_data, 'ko','MarkerFaceColor','k','MarkerSize',6,'DisplayName','Podaci');

xlabel('t [s]');
ylabel('y [m]');
title('Konvergencija frakcionalnog modela ka klasičnoj paraboli');
legend('Location','NorthWest');

h_vals = logspace(log10(h_start), log10(h_end), n_steps);
alpha_vals = linspace(alpha_start, alpha_end, n_steps);

h_plot = plot(t_fine, zeros(size(t_fine)), 'b-', 'LineWidth',2, 'DisplayName','Frakcionalni model');

%% Animacija
for k = 1:n_steps
    h = h_vals(k);
    alpha = alpha_vals(k);
    
    y_model = frac_freefall_model(g_alpha, alpha, h, t_fine);
    
    set(h_plot, 'YData', y_model);
    drawnow;
    
    % Pauza da se vidi animacija
    pause(0.05);
end

%% Funkcija frakcionalnog modela
function y = frac_freefall_model(g_alpha, alpha, h, t)
    n = t / h; % t0 = 0
    y = g_alpha .* h.^alpha .* exp(gammaln(n+1) - gammaln(n+1 - alpha)) ./ gamma(1 + alpha);
end
