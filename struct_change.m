%% Structural change analysis to reduce yBdd of 15%



%% Parameters definition

mass = 22694.5685; %[kg]
g = 9.81; %[m/s^2]

mass_05p = mass * 0.05; 
mass_025p = mass * 0.025;




%%

H_new = load('truss_bridge_change_frf.mat');   
H = load('truss_bridge_frf.mat');   


% select dof to analyze (vertical acceleration of point b)
dof = 24;

% Frequency response function  of selected dof
freq = H.fre;
n = length(freq) - 1;

frf = H.x(dof,:);   
frf_new = H_new.x(dof,:);   

figure
subplot(2,1,1), plot(freq, abs(frf), "LineWidth",1.2), xlabel('[s]'), ylabel('[m]'), title(''), grid on;
subplot(2,1,2), plot(freq, abs(frf_new), "LineWidth",1.2), xlabel('[s]'), ylabel('[m]'), title(''), grid on;




% Maximum amplitudes
[a_max, idx_orig] = max(abs(frf));
[a_new_max,  idx_mod]  = max(abs(frf_new));

% Corresponding frequencies
f_max = freq(idx_orig);
f_new_max  = freq(idx_mod);

reduction = (1 - a_new_max/a_max) * 100;



fprintf('Original FRF max amplitude: %.3e at f = %.2f Hz\n', a_max, f_max);
fprintf('Modified FRF max amplitude: %.3e at f = %.2f Hz\n', a_new_max, f_new_max);
fprintf('Reduction: %.2f %%\n', reduction);


