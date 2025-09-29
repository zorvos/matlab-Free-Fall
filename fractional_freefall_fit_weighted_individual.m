%%% fractional_freefall_fit_stable_final.m
% Stabilno ponderisano fitovanje slobodnog pada sa frakcionalnim diskretnim modelom
% Ne koristi nikakve .mat fajlove
% Zorane Vosika - podaci iz Resonance 2016

clear; clc; close all;

%% Podaci: t_i (s), y_i (m)
t_data = [0.20190, 0.37776, 0.40388, 0.49471, 0.51498, 0.60607]';
y_data = [0.2000, 0.7000, 0.8000, 1.2000, 1.3000, 1.8000]';

% Individualne greške merenja σ_ti [s]
sigma_t = [3.53e-5, 3.07e-5, 3.31e-5, 3.56e-5, 3.48e-5, 3.17e-5]';

%% Početne pretpostavke za parametre: [g_alpha, alpha, h]
x0 = [9.8, 2.0, 1e-4]; % inicijalne vrednosti

%% Opcije lsqcurvefit
opts = optimoptions('lsqcurvefit', 'Display', 'iter', 'TolFun', 1e-12, 'MaxIter', 500);

%% Granice parametara
lb = [0, 0.1, 1e-8];  % donje granice [g_alpha, alpha, h]
ub = [20, 5, 1];      % gornje granice

%% Fit funkcija (ponderisana)
weighted_fun = @(x,t) (frac_freefall_model_stable(x,t) - y_data) ./ sigma_t;

%% Fitovanje
[xopt,resnorm,resid,exitflag,output,lambda,jac] = lsqcurvefit(weighted_fun,x0,t_data,zeros(size(y_data)),lb,ub,opts);

g_fit = xopt(1);
alpha_fit = xopt(2);
h_fit = xopt(3);

disp('Rezultati fitovanja:');
fprintf('g_alpha = %.6f m/s^2\n', g_fit);
fprintf('alpha = %.6f\n', alpha_fit);
fprintf('h = %.6e s\n', h_fit);

%% Weighted RMSE
rmse_weighted = sqrt(mean(resid.^2));
fprintf('Weighted RMSE = %.6e m\n', rmse_weighted);

%% Vizualizacija rezultata
t_fine = linspace(min(t_data), max(t_data), 200);
y_model = frac_freefall_model_stable(xopt, t_fine);

% Empirijski fit iz Resonance: y = A t^x
A = g_fit / 2;
x_exp = 1.999;
y_empirical = A * t_fine.^x_exp;

figure; hold on; grid on;
plot(t_data, y_data, 'ko', 'MarkerFaceColor', 'k', 'MarkerSize', 6);
plot(t_fine, y_model, 'b-', 'LineWidth', 2);
plot(t_fine, y_empirical, 'r--', 'LineWidth', 2);
xlabel('t [s]');
ylabel('y [m]');
legend('Podaci', 'Frakcionalni model fit', 'Empirijski fit Resonance', 'Location', 'NorthWest');
title('Slobodni pad: frakcionalni diskretni model vs empirijski fit');

%% Reziduala ponderisana σ_ti
figure;
stem(t_data, resid .* sigma_t, 'filled'); % vraćamo u m
xlabel('t [s]');
ylabel('Rezidua [m]');
title('Rezidua frakcionalnog fitovanja (ponderisana sa σ_ti)');

%% -------------------------------
% Funkcija za frakcionalni model (stabilna numerika)
function y = frac_freefall_model_stable(x,t)
    g_alpha = x(1);
    alpha = x(2);
    h = x(3);
    
    % t0 = 0
    t0 = 0;
    
    n = (t - t0) / h;
    
    % Numerički stabilno: t_h^(alpha) = h^alpha * exp(gammaln(n+1) - gammaln(n+1 - alpha))
    y = g_alpha .* h.^alpha .* exp(gammaln(n+1) - gammaln(n+1 - alpha)) ./ gamma(1 + alpha);
end
