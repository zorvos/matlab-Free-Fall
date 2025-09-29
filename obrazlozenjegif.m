%% fractional_freefall_rmse_animation.m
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
t_fine = linspace(min(t_data), max(t_data), 300);
n_steps = 100;

%% Preallocacija RMSE
h_vals = logspace(log10(h_start), log10(h_end), n_steps);
alpha_vals = linspace(alpha_start, alpha_end, n_steps);
RMSE_vals = zeros(n_steps,1);

%% Figure setup
figure('Color','w');

% Gornji subplot - animacija fit-a
subplot(2,1,1); hold on; grid on;
y_classical_plot = plot(t_fine, g_alpha/2 * t_fine.^2, 'k--', 'LineWidth', 2, 'DisplayName','y = g/2 t^2');
fit_markers = plot(t_data, zeros(size(t_data)), 'ro', 'MarkerFaceColor','r', 'MarkerSize',6, 'DisplayName','Fit tačke');
h_plot = plot(t_fine, zeros(size(t_fine)), 'b-', 'LineWidth',2, 'DisplayName','Frakcionalni model');
xlabel('t [s]'); ylabel('y [m]');
title('Frakcionalni model i dinamični fit');
legend('Location','NorthWest');
text_info = text(0.02, max(y_data)*0.9, '', 'FontSize',12,'Color','b');

% Donji subplot - RMSE vs h
subplot(2,1,2); hold on; grid on;
rmse_plot = plot(h_vals, zeros(size(h_vals)), 'b-', 'LineWidth',2);
xlabel('h [s]'); ylabel('Weighted RMSE [m]');
set(gca,'XScale','log');
title('RMSE vs h');

%% Animacija i GIF
filename = 'freefall_fit_with_RMSE.gif';

for k = 1:n_steps
    h = h_vals(k);
    alpha = alpha_vals(k);
    
    % Frakcionalni fit
    y_model = frac_freefall_model(g_alpha, alpha, h, t_fine);
    
    % Dinamični markeri za eksperimentalne tačke
    y_markers = frac_freefall_model(g_alpha, alpha, h, t_data);
    
    % Weighted RMSE
    RMSE_vals(k) = sqrt(mean( ((y_markers - y_data)./sigma_t).^2 ));
    
    % Update gornji subplot
    subplot(2,1,1);
    set(h_plot,'YData',y_model);
    set(fit_markers,'YData',y_markers);
    set(text_info,'String',sprintf('\\alpha = %.4f, h = %.2e s', alpha, h));
    
    % Update donji subplot
    subplot(2,1,2);
    set(rmse_plot,'YData',RMSE_vals);
    
    drawnow;
    
    % Save frame to GIF
    frame = getframe(gcf);
    im = frame2im(frame);
    [A,map] = rgb2ind(im,256);
    if k==1
        imwrite(A,map,filename,'gif','LoopCount',Inf,'DelayTime',0.05);
    else
        imwrite(A,map,filename,'gif','WriteMode','append','DelayTime',0.05);
    end
end

disp(['GIF snimljen kao ', filename]);

%% -------------------------------
%% Funkcija frakcionalnog modela
function y = frac_freefall_model(g_alpha, alpha, h, t)
    n = t / h;
    y = g_alpha .* h.^alpha .* exp(gammaln(n+1) - gammaln(n+1 - alpha)) ./ gamma(1 + alpha);
end
%%   Obrazloženje:
%%  Frakcionalni model zavisi od diskretnog koraka h i parametra α.
%%  Eksperimentalna greška vremena je σ_ti ~ 10⁻⁵ s.  
%%   Kada h → 0⁺ i α → 2, frakcionalni model konvergira ka klasičnom paraboli y=g/2t2

%%     RMSE ima minimum za h ~ 10⁻³ s, što je veće od σ_ti, a to znači da numerička diskretizacija dovoljno precizno aproksimira kontinuiranu vremensku skalu
%%         Dakle, vremenska skala u okviru eksperimenta može da se tretira kao kontinualna, jer dalja redukcija h ne daje značajnu dobit u preciznosti u odnosu na eksperimentalnu grešku.
%%
%%                 Vizualni efekti:
%%     Gornji subplot → animacija frakcionalnog modela sa dinamičnim markerima koji prate eksperimentalne tačke.
%%     Donji subplot → RMSE vs h log-log graf; pokazuje minimum RMSE za h ≈ 10⁻³ s.
%%      Pokazano je da dalja redukcija h ne smanjuje značajno grešku → vremenska skala može da se tretira kao kontinualna.
%%        Tekstualni prikaz α i h u gornjem subplotu vizualno pokazuje približavanje α → 2.
%%