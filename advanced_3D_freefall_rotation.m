%% advanced_3D_freefall_rotation.m
clear; clc; close all;

%% Eksperimentalni podaci
t_data = [0.20190, 0.37776, 0.40388, 0.49471, 0.51498, 0.60607]';
y_data = [0.2000, 0.7000, 0.8000, 1.2000, 1.3000, 1.8000]';

g_alpha = 9.804;        
alpha_start = 1.5;    
alpha_end = 2.0;      
h_start = 1e-2;       
h_end = 1e-5;         
n_steps = 100;          % broj koraka animacije

%% Mreža za t_fine
t_fine = linspace(min(t_data), max(t_data), 300);

%% H i alpha vrednosti kroz animaciju
h_vals = logspace(log10(h_start), log10(h_end), n_steps);
alpha_vals = linspace(alpha_start, alpha_end, n_steps);

%% Figure setup
figure('Color','w'); hold on; grid on;
xlabel('t [s]'); ylabel('h [s]'); zlabel('y [m]');
title('360° rotirajuća animacija frakcionalnog free-fall modela');
colormap(jet);

% Eksperimentalne tačke u 3D
scatter3(t_data, h_vals(1)*ones(size(t_data)), y_data, 80, 'r', 'filled', 'DisplayName','Eksperimentalne tačke');

% Klasična parabola površina (projekcija za sve h)
[Tmesh,Hmesh] = meshgrid(t_fine, h_vals);
Yclassical = g_alpha/2 * Tmesh.^2;
surf(Tmesh,Hmesh,Yclassical,'FaceAlpha',0.1,'EdgeColor','none','DisplayName','Klasična parabola');

% Linija za trenutni frakcionalni fit
fit_line = plot3(t_fine, h_vals(1)*ones(size(t_fine)), zeros(size(t_fine)), 'b-', 'LineWidth',2, 'DisplayName','Frakcionalni model');

% GIF setup
filename = '360_rotation_freefall_fit.gif';

for k = 1:n_steps
    h = h_vals(k);
    alpha = alpha_vals(k);
    
    % Frakcionalni fit
    y_model = frac_freefall_model(g_alpha, alpha, h, t_fine);
    
    % Update 3D linija
    set(fit_line,'YData', h*ones(size(t_fine)), 'ZData', y_model);
    
    % Tekstualna informacija
    t_info = text(0.02, h*1.1, max(y_data)*0.9, sprintf('\\alpha = %.4f, h = %.2e', alpha, h), ...
        'FontSize',12,'Color','b','Interpreter','tex');
    
    % Rotacija kamere
    view(45 + 360*k/n_steps,30);  % rotira oko Z
    
    drawnow;
    
    % Snimanje frame u GIF
    frame = getframe(gcf);
    im = frame2im(frame);
    [A,map] = rgb2ind(im,256);
    if k==1
        imwrite(A,map,filename,'gif','LoopCount',Inf,'DelayTime',0.05);
    else
        imwrite(A,map,filename,'gif','WriteMode','append','DelayTime',0.05);
    end
    
    % Briše prethodni tekst da ne bi duplicirao
    if k < n_steps
        delete(t_info);
    end
end

disp(['Napredni 360° GIF snimljen kao ', filename]);

%% -------------------------------
%% Funkcija frakcionalnog modela
function y = frac_freefall_model(g_alpha, alpha, h, t)
    n = t / h; % t0 = 0
    y = g_alpha .* h.^alpha .* exp(gammaln(n+1) - gammaln(n+1 - alpha)) ./ gamma(1 + alpha);
end
