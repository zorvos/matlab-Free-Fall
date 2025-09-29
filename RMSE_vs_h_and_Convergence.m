%% Fractional Free Fall – RMSE vs h and Convergence
clear; clc; close all;

% -------------------------------
% 1. "Eksperimentalni" podaci
% -------------------------------
g_true = 9.81;             % gravitaciono ubrzanje
t_exp = linspace(0,0.1,20); % vreme [s]
y_exp = 0.5 * g_true * t_exp.^2;  % klasična parabola
y_exp_noise = y_exp + 1e-4*randn(size(y_exp)); % malo šuma

% -------------------------------
% 2. Frakcioni model
% -------------------------------
% Model: y(t; alpha) ~ (g/2) * t.^alpha
% Kada alpha -> 2, prelazi u klasični oblik.

alphas = [1.6 1.8 1.9 1.95 2.0]; % različite vrednosti α
h_values = logspace(-4,-2,20);   % diskretni koraci

RMSE = zeros(length(alphas),length(h_values));

for ai = 1:length(alphas)
    alpha = alphas(ai);
    for hi = 1:length(h_values)
        h = h_values(hi);

        % Diskretizacija vremena sa korakom h
        t_model = 0:h:max(t_exp);
        % Frakcioni "fit" (pojednostavljen model)
        y_model = 0.5 * g_true * t_model.^alpha/2;

        % Interpolacija modela na eksperimentalne tačke
        y_interp = interp1(t_model,y_model,t_exp,'linear','extrap');

        % RMSE
        RMSE(ai,hi) = sqrt(mean((y_exp_noise - y_interp).^2));
    end
end

% -------------------------------
% 3. Graf RMSE vs h
% -------------------------------
figure('Position',[100 100 1200 500]);

subplot(1,2,1);
hold on; grid on; box on;
colors = lines(length(alphas));
for ai = 1:length(alphas)
    semilogx(h_values, RMSE(ai,:),'-o','Color',colors(ai,:), ...
        'DisplayName',['\alpha = ' num2str(alphas(ai))]);
end
xlabel('h (diskretni korak) [s]');
ylabel('RMSE');
title('RMSE vs h za različite \alpha');
legend show;

% -------------------------------
% 4. Graf konvergencije (α → 2, h → 0)
% -------------------------------
subplot(1,2,2);
hold on; grid on; box on;
plot(t_exp, y_exp,'k--','LineWidth',2,'DisplayName','Klasična parabola');
for ai = 1:length(alphas)
    alpha = alphas(ai);
    h = 1e-3; % mali korak za dobar fit
    t_model = 0:h:max(t_exp);
    y_model = 0.5 * g_true * t_model.^alpha/2;
    plot(t_model, y_model,'-','Color',colors(ai,:), ...
        'DisplayName',['\alpha = ' num2str(alpha)]);
end
scatter(t_exp,y_exp_noise,30,'r','filled','DisplayName','Eksperimentalne tačke');
xlabel('t [s]');
ylabel('y [m]');
title('Konvergencija frakcionog modela ka klasičnoj paraboli');
legend show;

sgtitle('Fractional Free Fall: RMSE i Konvergencija');

