%% fractional_freefall_h_vs_rmse_and_convergence.m
%% Figure 1 Weighted RMSE vs h
%%
clear; clc; close all;

%% Podaci: t_i (s), y_i (m)
t_data = [0.20190, 0.37776, 0.40388, 0.49471, 0.51498, 0.60607]';
y_data = [0.2000, 0.7000, 0.8000, 1.2000, 1.3000, 1.8000]'; %%%%%%

sigma_t = [3.53e-5, 3.07e-5, 3.31e-5, 3.56e-5, 3.48e-5, 3.17e-5]';

g_alpha = 9.804; % približno
alpha_fixed = 1.995; % blizu fitovanog α

%% 1️⃣ h vs Weighted RMSE
h_vals = logspace(-6, -2, 50);
rmse_vals = zeros(size(h_vals));

for k = 1:length(h_vals)
    h = h_vals(k);
    y_model = frac_freefall_model(g_alpha, alpha_fixed, h, t_data);
    rmse_vals(k) = sqrt(mean(((y_model - y_data)./sigma_t).^2)); %%%%%%%%%%%
end

figure;
semilogx(h_vals, rmse_vals, 'b-o', 'LineWidth', 2, 'MarkerSize', 6); grid on;
xlabel('h [s] (log scale)');
ylabel('Weighted RMSE [m]');
title('Weighted RMSE vs h'); %%%%%%%%%%%%%
hold on;
[min_rmse, idx_min] = min(rmse_vals);
plot(h_vals(idx_min), min_rmse, 'ro', 'MarkerFaceColor','r', 'MarkerSize',8);
text(h_vals(idx_min)*1.1, min_rmse, sprintf('min RMSE\nh=%.3e s',h_vals(idx_min)));
hold off;

%% 2️⃣ Konvergencija frakcionalnog modela ka klasičnoj formi
t_fine = linspace(min(t_data), max(t_data), 200);
h_small = [1e-3, 1e-4, 1e-5]; % h → 0⁺

figure; hold on; grid on;
colors = ['r','g','b'];
for i = 1:length(h_small)
    y_model = frac_freefall_model(g_alpha, alpha_fixed, h_small(i), t_fine);
    plot(t_fine, y_model, colors(i), 'LineWidth', 2, 'DisplayName', sprintf('h=%.0e s', h_small(i)));
end

% Klasična formula
y_classical = g_alpha/2 * t_fine.^2;
plot(t_fine, y_classical, 'k--', 'LineWidth', 2, 'DisplayName','y=g/2 t^2');

% Originalni podaci
plot(t_data, y_data, 'ko', 'MarkerFaceColor','k','MarkerSize',6,'DisplayName','Podaci');

xlabel('t [s]');
ylabel('y [m]');
title('Konvergencija frakcionalnog modela ka klasičnoj formi (α≈2)');
legend('Location','NorthWest');

%% -------------------------------
% Funkcija frakcionalnog modela
function y = frac_freefall_model(g_alpha, alpha, h, t)
    n = t / h; % t0 = 0
    y = g_alpha .* h.^alpha .* exp(gammaln(n+1) - gammaln(n+1 - alpha)) ./ gamma(1 + alpha);
end

%%
%%            Vazno:
%%Figure 1 Weighted RMSE vs h !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
%%!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
%%