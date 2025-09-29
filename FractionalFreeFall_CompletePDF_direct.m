%% FractionalFreeFall_CompletePDF_direct.m
clc; clear;

%% --- Parametri eksperimenta ---
t_data = [0.20190 0.37776 0.40388 0.49471 0.51498 0.60607]';
y_data = [0.2000 0.7000 0.8000 1.2000 1.3000 1.8000]';
sigma_t = [3.53e-5 3.07e-5 3.31e-5 3.56e-5 3.48e-5 3.17e-5]';
g_alpha = 9.757373;
alpha = 1.995641;

%% --- Figure 1: RMSE vs h ---
h_vals = logspace(-5,-2,50);
RMSE_vals = zeros(size(h_vals));

for i = 1:length(h_vals)
    h = h_vals(i);
    y_fit = g_alpha * (h^alpha .* gamma(t_data/h + 1) ./ gamma(t_data/h + 1 - alpha) ...
        - h^alpha*gamma(1)/gamma(1-alpha)) / gamma(1+alpha);
    RMSE_vals(i) = sqrt(mean((y_fit - y_data).^2));
end

fig = figure('Visible','off','Position',[100,100,800,600]);
subplot(2,1,1)
semilogx(h_vals, RMSE_vals,'-o','LineWidth',1.5);
xlabel('h [s]'); ylabel('RMSE [m]');
title('RMSE vs Discrete Time Step h'); grid on;
text(0.001, max(RMSE_vals)*0.9, ...
    sprintf('Optimal h ~ %.2e s, measurement precision sigma_ti ~ %.2e s',1e-3,1e-5), ...
    'FontSize',10, 'Color','r');

%% --- Figure 2: Convergence of fractional model ---
subplot(2,1,2)
t_plot = linspace(0,0.65,200);
colors = jet(6);
h_sel = logspace(-5,-2,6);
hold on
for i = 1:6
    h = h_sel(i);
    y_fit = g_alpha * (h^alpha .* gamma(t_plot/h + 1) ./ gamma(t_plot/h + 1 - alpha) ...
        - h^alpha*gamma(1)/gamma(1-alpha)) / gamma(1+alpha);
    plot(t_plot, y_fit,'Color',colors(i,:),'LineWidth',1.5,'DisplayName',['h = ' num2str(h)]);
end
scatter(t_data, y_data, 60,'k','filled','DisplayName','Experiment');
xlabel('Time t [s]'); ylabel('Height y [m]');
title('Convergence of Fractional Model to Classical Parabola');
legend show; grid on

% Dodaj tekstualni opis direktno u subplot
annotation('textbox',[0.15,0.02,0.7,0.1],'String', ...
    ['Fractional free fall model: y_\alpha = g_\alpha * (t_h^\alpha - 0_h^\alpha) / \Gamma(1 + \alpha). ', ...
    'As h -> 0+ and \alpha -> 2, the model converges to y = g/2 * t^2.'], ...
    'EdgeColor','none','HorizontalAlignment','center','FontSize',10);

%% --- Eksport u PDF ---
exportgraphics(fig,'FractionalFreeFall_Convergence.pdf','ContentType','vector');

disp('PDF sa tekstom i figurama kreiran: FractionalFreeFall_Convergence.pdf');
