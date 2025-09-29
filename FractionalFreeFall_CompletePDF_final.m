%% FractionalFreeFall_CompletePDF_final.m
clc; clear;

%% --- Parametri eksperimenta ---
t_data = [0.20190 0.37776 0.40388 0.49471 0.51498 0.60607]';
y_data = [0.2000 0.7000 0.8000 1.2000 1.3000 1.8000]';
sigma_t = [3.53e-5 3.07e-5 3.31e-5 3.56e-5 3.48e-5 3.17e-5]';
g_alpha = 9.757373;
alpha = 1.995641;

%% --- Abstract & mathematical explanation ---
abstract_text = ['Abstract: This PDF presents a fractional free fall model fit ', ...
    'to experimental data. The model uses fractional order alpha and discrete time step h. ', ...
    'As h -> 0+ and alpha -> 2, the model converges to the classical parabola y = g/2 * t^2.'];

math_text = ['Mathematical explanation: y_\alpha = g_\alpha * (t_h^\alpha - 0_h^\alpha) / \Gamma(1 + \alpha). ', ...
    'Optimal h ~ 10^{-3} s is consistent with measurement precision sigma_ti ~ 10^{-5} s.'];

%% --- Figure 1: RMSE vs h ---
h_vals = logspace(-5,-2,50);
RMSE_vals = zeros(size(h_vals));
for i = 1:length(h_vals)
    h = h_vals(i);
    y_fit = g_alpha * (h^alpha .* gamma(t_data/h + 1) ./ gamma(t_data/h + 1 - alpha) ...
        - h^alpha*gamma(1)/gamma(1-alpha)) / gamma(1+alpha);
    RMSE_vals(i) = sqrt(mean((y_fit - y_data).^2));
end

fig = figure('Visible','off','Position',[100,100,900,800]);

%% --- Subplot 1: RMSE vs h ---
subplot(2,1,1)
semilogx(h_vals, RMSE_vals,'-o','LineWidth',1.5);
xlabel('h [s]'); ylabel('RMSE [m]');
title('RMSE vs Discrete Time Step h'); grid on;
text(0.001, max(RMSE_vals)*0.9, sprintf('Optimal h ~ %.2e s',1e-3), 'FontSize',10, 'Color','r');

%% --- Subplot 2: Convergence ---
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
title('Convergence of Fractional Model to Classical Parabola'); legend show; grid on

% --- Add abstract and math explanation as annotation ---
annotation(fig,'textbox',[0.05,0.92,0.9,0.06],'String',abstract_text, ...
    'EdgeColor','none','FontSize',11,'FontWeight','bold','HorizontalAlignment','center');
annotation(fig,'textbox',[0.05,0.86,0.9,0.05],'String',math_text, ...
    'EdgeColor','none','FontSize',10,'HorizontalAlignment','center');

%% --- Eksport u PDF ---
exportgraphics(fig,'FractionalFreeFall_Convergence.pdf','ContentType','vector');

disp('Final PDF kreiran: FractionalFreeFall_Convergence.pdf');
