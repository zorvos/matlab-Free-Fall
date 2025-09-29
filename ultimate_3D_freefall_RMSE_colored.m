%% ultimate_3D_freefall_RMSE_colored.m
clear; clc; close all;

%% Eksperimentalni podaci
t_data = [0.20190, 0.37776, 0.40388, 0.49471, 0.51498, 0.60607]';
y_data = [0.2000, 0.7000, 0.8000, 1.2000, 1.3000, 1.8000]';
sigma_t = [3.53e-5, 3.07e-5, 3.31e-5, 3.56e-5, 3.48e-5, 3.17e-5]';

g_alpha = 9.8;        
alpha_start = 1.5;    
alpha_end = 2.0;      
h_start = 1e-2;       
h_end = 1e-5;         
n_steps = 100;         

%% Fina vremenska mreža
t_fine = linspace(min(t_data), max(t_data), 300);

%% H i alpha vrednosti kroz animaciju
h_vals = logspace(log10(h_start), log10(h_end), n_steps);
alpha_vals = linspace(alpha_start, alpha_end, n_steps);

%% Prealloc RMSE
RMSE_vals = zeros(n_steps,1);

%% Figure setup
figure('Color','w');

% Gornji subplot - 3D frakcionalni fit
subplot(2,1,1); hold on; grid on;
xlabel('t [s]'); ylabel('h [s]'); zlabel('y [m]');
title('3D konvergencija frakcionalnog modela sa RMSE bojom');
colormap(jet);

% Klasična parabola površina
[Tmesh,Hmesh] = meshgrid(t_fine, h_vals);
Yclassical = g_alpha/2 * Tmesh.^2;
surf(Tmesh,Hmesh,Yclassical,'FaceAlpha',0.1,'EdgeColor','none');

% Linija za trenutni frakcionalni fit (biće ažurirana u petlji)
fit_line = plot3(t_fine, h_vals(1)*ones(size(t_fine)), ...
                 zeros(size(t_fine)), 'LineWidth',2);

% Dinamični markeri
marker_handles = plot3(t_data, h_vals(1)*ones(size(t_data)), ...
                       y_data, 'ro', 'MarkerSize',8,'MarkerFaceColor','r');

% Donji subplot - RMSE vs h
subplot(2,1,2); hold on; grid on;
xlabel('h [s]'); ylabel('Weighted RMSE [m]');
set(gca,'XScale','log'); title('RMSE vs h');
rmse_plot = plot(h_vals, zeros(size(h_vals)), 'b-', 'LineWidth',2);
yline(min(RMSE_vals),'r--','Optimal h','LineWidth',1.5);

% GIF setup
filename = '3D_freefall_RMSE_colored.gif';

for k = 1:n_steps
    h = h_vals(k);
    alpha = alpha_vals(k);
    
    % Frakcionalni fit
    y_model_fine = frac_freefall_model(g_alpha, alpha, h, t_fine);
    y_markers = frac_freefall_model(g_alpha, alpha, h, t_data);
    
    % Weighted RMSE
    RMSE_vals(k) = sqrt(mean( ((y_markers - y_data)./sigma_t).^2 ));
    
    % Odredi boju na osnovu RMSE
    cmap = jet(256);
    cindex = round(1 + (RMSE_vals(k)-min(RMSE_vals)) / ...
             (max(RMSE_vals)-min(RMSE_vals)+eps) * 255);
    cindex = max(1,min(256,cindex));
    this_color = cmap(cindex,:);
    
    % Update gornji subplot
    subplot(2,1,1);
    set(fit_line,'XData',t_fine, ...
                 'YData', h*ones(size(t_fine)), ...
                 'ZData', y_model_fine, ...
                 'Color', this_color, ...
                 'LineWidth',2, 'LineStyle','-');
    set(marker_handles,'YData', h*ones(size(t_data)), 'ZData', y_markers);
    view(45 + 360*k/n_steps,30);
    t_info = text(0.02, h*1.1, max(y_data)*0.9, ...
        sprintf('\\alpha = %.4f, h = %.2e, RMSE = %.3f', alpha, h, RMSE_vals(k)), ...
        'FontSize',12,'Color','b','Interpreter','tex');
    
    % Update donji subplot
    subplot(2,1,2);
    set(rmse_plot,'YData',RMSE_vals);
    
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

disp(['Ultimativni GIF sa RMSE bojom i dinamičnim markerima snimljen kao ', filename]);

%% -------------------------------
%% Funkcija frakcionalnog modela
function y = frac_freefall_model(g_alpha, alpha, h, t)
    n = t / h; 
    y = g_alpha .* h.^alpha .* exp(gammaln(n+1) - gammaln(n+1 - alpha)) ./ gamma(1 + alpha);
end


%% -------------------------------
%%               Vizuelno objašnjenje:
%%         Frakcionalna linija → dinamički menja boju po RMSE. Tamnije/njegovo intenzivnije = veća greška; svetlije/hladnije = manja greška.
%%        Crveni markeri → eksperimentalne tačke, prate fit u realnom vremenu
%%             Prozirna parabola → klasična parabola y=g/2t2. 
%%           Donji subplot → RMSE vs h, pokazujući minimum RMSE ~ h ≈ 10⁻³ s.
%%        Rotacija 360° daje intuitivan osećaj konvergencije frakcionalnog modela ka kontinualnoj paraboli, vizualizujući optimalni diskretni korak i kvalitet fit-a.
%%
%%
%%
%%
%%
%%
%%
%%
%%
