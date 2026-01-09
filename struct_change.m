%% Structural change analysis to reduce yBdd of at least 15%



%% Parameters definition

mass = 22694.5685; %[kg]
g = 9.81; %[m/s^2]

% Verify constraints for concentrated masses
% mass_05p = mass * 0.05; % maximum allowed increase
% mass_025p = mass * 0.025; % if two masses
% mass_0125p = mass * 0.0125; % if 4 masses

tot_mass_max = mass*1.05; % max allowed mass of the bridge

% Verify constraints if added two diagonal beams around point B
new_mass = 23826.7631;
if (new_mass < tot_mass_max) 
    fprintf('\nNew bridge mass respects constraint. \n');
    fprintf('Remaining mass possible to add: %.6f kg\n', (tot_mass_max-new_mass));
end




%% Loading variables from the original structure frf.mat
P = load('data_files/truss_bridge_frf.mat'); 
dof = 24;

% fequency vector composition 
vect_f = P.fre(1:3000);
n = length(vect_f);




%% Structural matrices of the original structure
H = load("data_files/truss_bridge_mkr.mat");

% 123x123
M_FF = H.M(1:123,1:123);
C_FF = H.R(1:123,1:123);
K_FF = H.K(1:123,1:123);




%% FRF of yBdd of the original structure

i = sqrt(-1); 

% Vectors initialization
yB = zeros(n, 1);
yBdd = zeros(n, 1);
mode_yBdd = zeros(n, 1);

in = zeros(123, 1);

for j = 1:n

    ome=2*pi*vect_f(j); 
    
    in(dof) = 1;

    A=-ome^2*M_FF+i*ome*C_FF+K_FF; 
    vect_x0=A\in; 

    yB(j) = vect_x0(dof);

    yBdd(j) = -ome^2*yB(j);
    mode_yBdd(j) = abs(yBdd(j));

end

% figure;
% plot(vect_f,mode_yBdd, "LineWidth",1.2), xlabel('[Hz]'), ylabel('[(m/s²) / N]'), title('FRF yB_d_d of Original Structure'), grid on;





%% Structural matrices of the changed structure
%H_c = load("truss_bridge_change_mkr.mat"); % version 1 - reduction of yBdd of 14.97%
H_c = load("data_files/truss_bridge_change_v2_mkr.mat"); % version 2 - reduction of yBdd of 21.5%

% 123x123 % version 1
% 129x129 % version 2
free_dof = 132;
M_FF_c = H_c.M(1:free_dof,1:free_dof);
C_FF_c = H_c.R(1:free_dof,1:free_dof);
K_FF_c = H_c.K(1:free_dof,1:free_dof);




%% FRF of yBdd of the changed structure

% Vectors initialization
yB_c = zeros(n, 1);
yBdd_c = zeros(n, 1);
mode_yBdd_c = zeros(n, 1);

in_c = zeros(free_dof, 1); 

for j = 1:n

    ome=2*pi*vect_f(j); 
    
    in_c(dof) = 1;

    A=-ome^2*M_FF_c+i*ome*C_FF_c+K_FF_c; 
    vect_x0=A\in_c; 

    yB_c(j) = vect_x0(dof);

    yBdd_c(j) = -ome^2*yB_c(j);
    mode_yBdd_c(j) = abs(yBdd_c(j));

end

% figure;
% plot(vect_f,mode_yBdd_c, "LineWidth",1.2), xlabel('[Hz]'), ylabel('[(m/s²) / N]'), title('FRF yB_d_d of the Changed Structure'), grid on;




%% Analyze max amplitude and changes

% Maximum amplitudes
[a_max, idx] = max(mode_yBdd);
[a_max_c, idx_c]  = max(mode_yBdd_c);

% Corresponding frequencies
f_max = vect_f(idx);
f_max_c  = vect_f(idx_c);

% Reduction
reduction = (1 - a_max_c/a_max) * 100;


fprintf('\nOriginal FRF max amplitude: %.4e at f = %.2f Hz\n', a_max, f_max);
fprintf('Modified FRF max amplitude: %.4e at f = %.2f Hz\n', a_max_c, f_max_c);
fprintf('Reduction: %.5f %% \n\n', reduction);

% figure;
% plot(vect_f,mode_yBdd,  vect_f,mode_yBdd_c, "LineWidth",1.2), xlabel('[Hz]'), ylabel('[(m/s²) / N]'), title('FRF yB_d_d Comparison'), grid on, legend('yB_d_d', 'yB_{dd}modified');




