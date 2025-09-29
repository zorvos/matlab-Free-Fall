% Fractional Free Fall Model: Convergence Explanation

% The fractional free fall model:
% y_alpha = g_alpha * (t_h^alpha - 0_h^alpha)/Gamma(1+alpha)
% Parameters: h = discrete time step, alpha = fractional order, g_alpha = gravity
% Figure 1: RMSE vs h
% Figure 2: Convergence of fractional model to classical parabola
h_vals = logspace(-5,-2,50);
t_data = [0.2019     0.37776     0.40388     0.49471     0.51498     0.60607]; y_data = [0.2         0.7         0.8         1.2         1.3         1.8]; g_alpha = 9.757373; alpha = 1.995641;
RMSE_vals = zeros(size(h_vals));
for i = 1:length(h_vals)
    h = h_vals(i);
    y_fit = g_alpha * (h^alpha .* gamma(t_data/h + 1) ./ gamma(t_data/h + 1 - alpha) - h^alpha*gamma(1)/gamma(1-alpha))/gamma(1+alpha);
    RMSE_vals(i) = sqrt(mean((y_fit - y_data).^2));
end
figure;
semilogx(h_vals, RMSE_vals, '-o', 'LineWidth',1.5);
xlabel('h [s]'); ylabel('RMSE [m]'); title('RMSE vs h'); grid on;
t_plot = linspace(0,0.65,200);
figure; hold on;
colors = jet(6);
h_sel = logspace(-5,-2,6);
for i = 1:6
    h = h_sel(i);
    y_fit = g_alpha * (h^alpha .* gamma(t_plot/h + 1) ./ gamma(t_plot/h + 1 - alpha) - h^alpha*gamma(1)/gamma(1-alpha))/gamma(1+alpha);
    plot(t_plot, y_fit, 'Color', colors(i,:), 'LineWidth',1.5, 'DisplayName',['h = ' num2str(h)]);
end
scatter(t_data, y_data, 60, 'k', 'filled', 'DisplayName','Experiment');
xlabel('Time t [s]'); ylabel('Height y [m]'); title('Convergence to Classical Parabola'); legend show; grid on; hold off;
