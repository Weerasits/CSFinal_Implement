% ════════════════════════════════════════════════════════════
% Solution: Question 3 - การสร้าง
% Process: Rotary Dryer
% Controller: Lag | Method: Root Locus
% Student ID: [ุ67015133]
% ════════════════════════════════════════════════════════════

clear; clc; close all;

% ═══ Plant Transfer Function ═══
G = tf(1.17, [28.62 1], 'InputDelay', 14.94);
fprintf('Plant: G(s) = 1.17*exp(-14.94*s)/(28.62*s + 1)\n');
fprintf('Type: FOPDT\n\n');

% Parameters:
fprintf('  K = 1.17 percent moisture per degC\n');
fprintf('  tau = 28.62 min\n');
fprintf('  theta = 14.94 min\n');
fprintf('\n');

% ═══ Controller Design ═══
% TODO: Design your Lag controller here

% Lag Compensator: Kc*(T*s + 1)/(beta*T*s + 1), beta > 1
Kc = 1.59;     % Overall gain [TO BE TUNED]
beta = 10;    % Lag ratio [TO BE TUNED]
T = 7.143;      % Time constant [TO BE TUNED]
C = Kc * tf([T 1], [beta*T 1]);

% ═══ System Analysis ═══
L = C * G;
T = feedback(L, 1);

% Stability Margins
[Gm, Pm, Wcg, Wcp] = margin(L);
fprintf('═══ Stability Margins ═══\n');
fprintf('Gain Margin:  %.2f dB\n', 20*log10(Gm));
fprintf('Phase Margin: %.2f deg\n\n', Pm);

% Time-domain Performance
info = stepinfo(T);
fprintf('═══ Time-Domain Performance ═══\n');
fprintf('Rise Time:     %.3f\n', info.RiseTime);
fprintf('Settling Time: %.3f\n', info.SettlingTime);
fprintf('Overshoot:     %.2f%%\n\n', info.Overshoot);

% ═══ Plots ═══
figure('Position', [100 100 1400 900]);

% Root Locus
subplot(2,3,1)
try
    if G.InputDelay > 0 || G.OutputDelay > 0
        % Approximate delay with Pade
        G_approx = pade(G, 2);  % 2nd order Pade approximation
        rlocus(G_approx*C)
        title('Root Locus (with Pade approximation)')
    else
        rlocus(G*C)
        title('Root Locus')
    end
catch
    rlocus(G*C)
    title('Root Locus')
end
grid on

% Step Response
subplot(2,3,2)
step(T)
title('Closed-Loop Step Response')
grid on

% Pole-Zero Map
subplot(2,3,3)
try
    % Check if system has delay
    if T.InputDelay > 0 || T.OutputDelay > 0
        % Use Pade approximation for systems with delay
        T_approx = pade(T, 2);  % 2nd order Pade approximation
        pzmap(T_approx)
        title('Pole-Zero Map (Pade Approx.)')
    else
        pzmap(T)
        title('Pole-Zero Map')
    end
catch ME
    % If pzmap fails, show text message
    text(0.5, 0.5, {'Pole-Zero Map', 'Cannot display for', 'system with delay', '', 'Use: T_approx = pade(T,2)', 'Then: pzmap(T_approx)'}, ...
         'HorizontalAlignment', 'center', 'FontSize', 10)
    axis off
end
grid on

% Sensitivity Function
subplot(2,3,4)
S = feedback(1, L);  % Sensitivity
T_comp = feedback(L, 1);  % Complementary sensitivity
bodemag(S, T_comp)
legend('Sensitivity S', 'Complementary T', 'Location', 'best')
title('Sensitivity Analysis')
grid on

% Disturbance Rejection
subplot(2,3,5)
Gd = feedback(G, C);  % Disturbance to output
step(Gd)
title('Load Disturbance Response')
ylabel('Output deviation')
grid on

% Control Effort
subplot(2,3,6)
Gu = feedback(C, G);  % Reference to control signal
step(Gu)
title('Control Signal (u)')
ylabel('Controller output (%)')  
grid on

% ═══ Additional Analysis ═══
% If you need to see pole-zero map for system with delay:
% T_approx = pade(T, 3);  % Use 3rd order for better accuracy
% figure;
% pzmap(T_approx)
% grid on
% title('Pole-Zero Map with Pade Approximation')

% ═══ End of Solution ═══
fprintf('\n✓ Analysis complete!\n');
