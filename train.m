%% BRIDGE RESPONSE TO MOVING LOADS ANALYSIS



%% Structural matrices
% load 'truss_bridge_mkr.mat' into the workspace before running

%123x123
M_FF = M(1:123,1:123);
C_FF = R(1:123,1:123);
K_FF = K(1:123,1:123);

%3x123
M_FC = M(1:123,124:126);
C_FC = R(1:123,124:126);
K_FC = K(1:123,124:126);

%123x3
M_CF = M(124:126,1:123);
C_CF = R(124:126,1:123);
K_CF = K(124:126,1:123);

%3x3 constrained motions
M_CC = M(124:126,124:126);
C_CC = R(124:126,124:126);
K_CC = K(124:126,124:126);




%% Natural frequencies and modes of vibration
% load 'truss_bridge_fre.mat' into the workspace before running

%123x1
freq = freq();

%123x123
phi = phi();




%% Parameters for moving load analysis

d = 26;         % [m] distance between loads

k_max = 5;      % n of frequencies to test



%% Critical speeds for natural frequencies up to 30 Hz

n_modes = length(freq);

v_crit = zeros(n_modes, k_max);

for i = 1:n_modes
    v_crit(i) = (freq(i) * d) / (2*pi);   % [m/s]
end

v_crit_kmh = v_crit * 3.6; %[km/h]




%% Plot Critical Speed vs. Natural frequencies

% Critical Speeds vs Mode Number
figure;
hold on
subplot(2,1,1)
plot(1:k_max, v_crit_kmh(1:k_max), 'bo-', 'LineWidth', 2, 'MarkerSize', 8)
grid on
xlabel('Mode Number')
ylabel('Critical Speed [km/h]')
title('Critical Speeds')
for i = 1:k_max
    text(i, v_crit_kmh(i), sprintf('  %.2f', v_crit_kmh(i)), 'HorizontalAlignment', 'left')
end

% Natural Frequencies
subplot(2,1,2)
stem(1:k_max, freq(1:k_max), 'r', 'LineWidth', 2, 'MarkerSize', 8)
grid on
xlabel('Mode Number')
ylabel('Natural Frequency [Hz]')
title('Natural Frequencies of Bridge < 30[Hz]')
for i = 1:k_max
    text(i, freq(i), sprintf('  %.3f', freq(i)), 'HorizontalAlignment', 'left')
end
xlim([1 k_max])




%% Summary Table
fprintf('\n=== RESONANCE ANALYSIS SUMMARY ===\n\n')
fprintf('Analysis for modes below 30[Hz]\n\n')
fprintf('Mode | Frequency [Hz] | Critical Speed [km/h] | Typical Risk\n')
fprintf('-----|----------------|-----------------------|-------------\n')

for i = 1:k_max
    % Determine which speed category
    v = v_crit_kmh(i);
    if v >= 30 && v <= 80
        risk = 'URBAN';
    elseif v > 80 && v <= 160
        risk = 'REGIONAL';
    elseif v > 160 && v <= 320
        risk = 'HIGH-SPEED';
    else
        risk = 'OUT OF RANGE';
    end
    
    fprintf(' %2d  |     %.3f      |        %.2f         | %s\n', ...
        i, freq(i), v_crit_kmh(i), risk)
end





