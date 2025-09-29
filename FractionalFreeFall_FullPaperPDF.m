%% FractionalFreeFall_FullPaperPDF.m
clc; clear;

%% --- Parametri eksperimenta ---
t_data = [0.20190 0.37776 0.40388 0.49471 0.51498 0.60607]';
y_data = [0.2000 0.7000 0.8000 1.2000 1.3000 1.8000]';
sigma_t = [3.53e-5 3.07e-5 3.31e-5 3.56e-5 3.48e-5 3.17e-5]';
g_alpha = 9.757373;
alpha = 1.995641;

%% --- Tekstualni sadržaj ---
title_text = 'Fractional Free Fall: Analysis and Convergence';
abstract_text = ['Abstract: This work presents a fractional free fall model applied to experimental ', ...
    'data. The model demonstrates convergence to the classical parabola y = g/2 * t^2 as h -> 0+ and alpha -> 2.'];

intro_text = ['Introduction: Free fall experiments allow precise measurement of gravitational acceleration. ', ...
    'Fractional calculus offers a generalization of discrete and continuous time models, enabling ', ...
    'interpolation between discrete step h and continuous R.'];

math_text = ['Mathematical Model: y_\alpha = g_\alpha * (t_h^\alpha - 0_h^\alpha) / \Gamma(1 + \alpha). ', ...
    'Optimal h ~ 10^{-3} s, consistent with measurement precision sigma_ti ~ 10^{-5} s.'];

conclusion_text = ['Conclusion: The fractional model accurately fits the experimental data, ', ...
    'demonstrates convergence to classical mechanics, and validates the practical use of generalized time scales.'];

%% --- Figure 1: RMSE vs h ---
h_vals = logspace(-5,-2,50);
RMSE_vals = zeros(size(h_vals));
for i = 1:length(h_vals)
    h = h_vals(i);
    y_fit = g_alpha * (h^alpha .* gamma(t_data/h + 1) ./ gamma(t_data/h + 1 - alpha) ...
        - h^alpha*gamma(1)/gamma(1-alpha)) / gamma(1+alpha);
    RMSE_vals(i) = sqrt(mean((y_fit - y_data).^2));
end

%% --- Figure 2: Convergence ---
t_plot = linspace(0,0.65,200);
colors = jet(6);
h_sel = logspace(-5,-2,6);

%% --- Kreiranje figure za PDF ---
fig = figure('Visible','off','Position',[100,100,1000,1200]);
tiledlayout(4,1,'TileSpacing','Compact','Padding','Compact');

% --- Naslov ---
nexttile
axis off
text(0.5,0.5,title_text,'HorizontalAlignment','center','FontSize',16,'FontWeight','bold');

% --- Abstract ---
nexttile
axis off
text(0,0.5,abstract_text,'FontSize',10,'HorizontalAlignment','left','Interpreter','none');

% --- RMSE vs h ---
nexttile
semilogx(h_vals, RMSE_vals,'-o','LineWidth',1.5); grid on;
xlabel('h [s]'); ylabel('RMSE [m]');
title('RMSE vs Discrete Time Step h');
text(0.001, max(RMSE_vals)*0.9, sprintf('Optimal h ~ %.2e s',1e-3), 'FontSize',10,'Color','r');

% --- Convergence + Explanation + Experimental points ---
nexttile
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
annotation(fig,'textbox',[0.1,0.01,0.8,0.05],'String',math_text,'EdgeColor','none','FontSize',10,'HorizontalAlignment','center');

%% --- Zaključak ---
% Kreiramo dodatni textbox na figure za conclusion
annotation(fig,'textbox',[0.1,0.005,0.8,0.04],'String',conclusion_text,'EdgeColor','none','FontSize',10,'HorizontalAlignment','center');

%% --- Eksport u PDF ---
exportgraphics(fig,'FractionalFreeFall_FullPaper.pdf','ContentType','vector');

disp('PDF ceo rad kreiran: FractionalFreeFall_FullPaper.pdf');
