%% ultra_smooth_fractional_freefall_fit_gif.m
clear; clc; close all;

%% Eksperimentalni podaci
t_data = [0.20190, 0.37776, 0.40388, 0.49471, 0.51498, 0.60607]';
y_data = [0.2000, 0.7000, 0.8000, 1.2000, 1.3000, 1.8000]';

g_alpha = 9.8;        % približno
alpha_start = 1.5;    
alpha_end = 2.0;      
h_start = 1e-2;       
h_end = 1e-5;         

t_fine = linspace(min(t_data), max(t_data), 300);  % gušća mreža
n_steps = 100;         

%% Priprema figure
figure('Color','w'); hold on; grid on;
y_classical_plot = plot(t_fine, g_alpha/2 * t_fine.^2, 'k--', 'LineWidth', 2, 'DisplayName','y = g/2 t^2');
fit_markers = plot(t_data, zeros(size(t_data)), 'ro', 'MarkerFaceColor','r', 'MarkerSize',6, 'DisplayName','Fit tačke');

xlabel('t [s]');
ylabel('y [m]');
title('Frakcionalni model sa glatkom animacijom fit-a');
legend('Location','NorthWest');

h_plot = plot(t_fine, zeros(size(t_fine)), 'b-', 'LineWidth',2, 'DisplayName','Frakcionalni model');
text_info = text(0.02, max(y_data)*0.9, '', 'FontSize',12, 'Color','b');

%% Animacija i GIF
filename = 'ultra_smooth_freefall_fit.gif';
h_vals = logspace(log10(h_start), log10(h_end), n_steps);
alpha_vals = linspace(alpha_start, alpha_end, n_steps);

for k = 1:n_steps
    h = h_vals(k);
    alpha = alpha_vals(k);
    
    % Frakcionalni fit za t_fine
    y_model = frac_freefall_model(g_alpha, alpha, h, t_fine);
    set(h_plot, 'YData', y_model);
    
    % Dinamični fit markeri za tačke eksperimenta
    y_markers = frac_freefall_model(g_alpha, alpha, h, t_data);
    set(fit_markers, 'YData', y_markers);
    
    % Tekstualne informacije
    set(text_info, 'String', sprintf('\\alpha = %.4f, h = %.2e s', alpha, h));
    
    drawnow;
    
    % Snimanje frame u GIF
    frame = getframe(gcf);
    im = frame2im(frame);
    [A,map] = rgb2ind(im,256);
    if k == 1
        imwrite(A,map,filename,'gif','LoopCount',Inf,'DelayTime',0.03);
    else
        imwrite(A,map,filename,'gif','WriteMode','append','DelayTime',0.03);
    end
end

disp(['GIF snimljen kao ', filename]);

%% -------------------------------
%% Funkcija frakcionalnog modela
function y = frac_freefall_model(g_alpha, alpha, h, t)
    n = t / h; % t0 = 0
    y = g_alpha .* h.^alpha .* exp(gammaln(n+1) - gammaln(n+1 - alpha)) ./ gamma(1 + alpha);
end
