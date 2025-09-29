% Fractional Free Fall Convergence Explanation

% Tekstualni sadržaj
% Fractional Free Fall Model: Convergence Explanation
% 

% 

% 1. Model
% 

% --------------
% 

% The fractional free fall model is defined as:
% 

% 

% y_alpha = g_alpha * (t_h^alpha - 0_h^alpha) / Gamma(1 + alpha)
% 

% 

% where:
% 

%     t_h^alpha := h^alpha * Gamma(t/h + 1) / Gamma(t/h + 1 - alpha)
% 

%     0_h^alpha := h^alpha * Gamma(1) / Gamma(1 - alpha)
% 

% Parameters:
% 

%     h       - discrete time step (hZ time scale)
% 

%     alpha   - fractional order
% 

%     g_alpha - fractional gravity equivalent
% 

% 

% 2. Continuum Limit
% 

% -------------------
% 

% As h -> 0+, the fractional difference operator over the discrete time scale hZ
% 

% converges to the classical continuous derivative:
% 

% 

%     lim_{h -> 0+} (Gamma(t/h + 1) / Gamma(t/h + 1 - alpha)) * h^alpha = t^alpha
% 

% 

% Hence, the model reduces to:
% 

%     y_alpha -> g_alpha * t^alpha / Gamma(1 + alpha)
% 

% 

% For alpha = 2:
% 

%     y_2 = g * t^2 / 2
% 

% which is the classical free fall parabola.
% 

% 

% 3. Visual Convergence
% 

% ---------------------
% 

% - Large h: coarse discrete steps, model deviates from experiment, RMSE high.
% 

% - Reducing h: discrete model better approximates continuum, line approaches parabola.
% 

% - Alpha -> 2: fractional effects disappear, model becomes classical.
% 

% 

% Dynamic markers in plots can show experimental points following the fit
% 

% in real time, with line color indicating RMSE magnitude.
% 

% 

% 4. Continuous Time Scale Justification
% 

% ---------------------------------------
% 

% - Experimental time precision: sigma_ti ~ 10^-5 s
% 

% - Optimal discrete step: h ~ 10^-3 s
% 

% 

% This shows that the numerical discretization is sufficient to approximate
% 

% a continuum. As h -> 0 and alpha -> 2, the fractional model converges to
% 

% the classical continuous model, confirming that physical time is
% 

% effectively continuous.
% 

% 

% 5. Conclusion
% 

% -------------
% 

% The fractional discrete model provides a bridge between
% 

% discrete computation and continuous dynamics. The convergence
% 

% illustrates the underlying continuity of mechanical time and
% 

% validates the use of generalized time scale calculus (TSC)
% 

% for analyzing discrete-to-continuum transitions.
% 

