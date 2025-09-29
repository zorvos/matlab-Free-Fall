%% Fractional Free Fall – RMSE vs h i Konvergencija sa optimalnim h
clear; clc; close all;

% -------------------------------
% 1. Eksperimentalni podaci
% -------------------------------
g_exp = 9.804;             
t_exp = [0.20190, 0.37776, 0.40388, 0.49471, 0.51498, 0.60607];
y_exp = [0.2000, 0.7000, 0.8000, 1.2000, 1.3000, 1.8000];
sigma_t = [3.53e-5, 3.07e-5, 3.31e-5, 3.56e-5, 3.48e-5, 3.17e-5];

% -------------------------------
% 2. Parametri modela
% -------------------------------
alphas = [1.9956];  % optimalna alpha iz prethodnog fit-a
h_values = logspace(-5,-2,50); % h od 10^-5 do 10^-2 s
RMSE = zeros(length(alphas),length(h_values));
colors = lines(length(alphas));

% -------------------------------
% 3. RMSE računanje
% -------------------------------
for ai = 1:length(alphas)
    alpha = alphas(ai);
    for hi = 1:length(h_values)
        h = h_values(hi);
        t_model = 0:h:max(t_exp);
        y_model = 0.5 * g_exp * t_model.^alpha / 2;

        % Interpolacija na eksperimentalne tačke
        y_interp = interp1(t_model,y_model,t_exp,'linear','extrap');

        % RMSE
        RMSE(ai,hi) = sqrt(mean((y_exp - y_interp).^2));
    end
end

% -------------------------------
% 4. Kreiranje figure sa subplotovima
% -------------------------------
figure('Position',[100 100 1200 700]);

% --- Subplot 1: RMSE vs h ---
subplot(2,1,1); hold on; grid on; box on;
semilogx(h_values, RMSE,'-o','Color',colors(1,:),'LineWidth',2,'MarkerSize',5);
xlabel('h [s]'); ylabel('RMSE [m]');
title('RMSE vs h za \alpha = 1.9956');
% Obeležavanje optimalnog h
[~,idx_opt] = min(RMSE);
h_opt = h_values(idx_opt);
rmse_opt = RMSE(idx_opt);
plot(h_opt, rmse_opt,'r*','MarkerSize',12,'DisplayName',...
    sprintf('Optimalni h = %.2e s',h_opt));
legend('RMSE','Optimalni h');

% --- Subplot 2: Konvergencija frakcionog modela ---
subplot(2,1,2); hold on; grid on; box on;
plot(t_exp, 0.5*g_exp*t_exp.^2,'k--','LineWidth',2,'DisplayName','g_{exp} parabola');
h = h_opt; alpha = alphas(1);
t_model = 0:h:max(t_exp);
y_model = 0.5 * g_exp * t_model.^alpha / 2;
plot(t_model, y_model,'b-','LineWidth',2,'DisplayName',...
    sprintf('\\alpha = %.4f, h = %.2e s',alpha,h));
scatter(t_exp,y_exp,50,'r','filled','DisplayName','Eksperimentalne tačke');
xlabel('t [s]'); ylabel('y [m]');
title('Konvergencija frakcionog modela ka g_{exp} paraboli');
legend show;

sgtitle('Fractional Free Fall: RMSE vs h i Konvergencija fit-a');

% -------------------------------
% 5. Export figure u PDF
% -------------------------------
pdf_filename = 'FractionalFreeFall_RMSE_Convergence.pdf';
exportgraphics(gcf, pdf_filename,'ContentType','vector','BackgroundColor','w');
fprintf('PDF sa grafovima uspešno generisan: %s\n',pdf_filename);
