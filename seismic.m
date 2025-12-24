%% BRIDGE RESPONSE TO TWO-POINT BASE EXCITATION (SEISMIC EXCITATION)




%% Seismic input
% Loading vectors and infos 
data = load('data_files/seismic_displ.txt');   % (time [s], yO1 [m], yO2 [m])

t = data(:,1);
yO1 = data(:,2);
yO2 = data(:,3);

T = t(end)-t(1);
n = length(t);
dt = mean(diff(t)); %[s]
fs = 1/dt; %[s]
f_max = 30; %[Hz]

%fprintf('Seismic data info:\n - T = %.3f s\n - step = %.3f s\n - Fs = %.2f Hz\n', T, dt, fs);

% seismic data plot in time
% figure;
% subplot(2,1,1), plot(data(:,1),data(:,2), 'Linewidth',1.2), grid on, xlabel('[s]'), ylabel('[m]'), title('y_O_1')
% subplot(2,1,2), plot(data(:,1),data(:,3), 'Linewidth',1.2), grid on, xlabel('[s]'), ylabel('[m]'), title('y_O_2')

% fequency vector composition 
vect_f = fs/n * (0:n-1);
k_max = floor(f_max / fs * n);
freq_vec_30 = vect_f(1:k_max); 




%% Structural matrices
S = load("data_files/truss_bridge_mkr.mat");

% 123x123
M_FF = S.M(1:123,1:123);
C_FF = S.R(1:123,1:123);
K_FF = S.K(1:123,1:123);

%3x123
M_FC = S.M(1:123,124:126);
C_FC = S.R(1:123,124:126);
K_FC = S.K(1:123,124:126);

%123x3
M_CF = S.M(124:126,1:123);
C_CF = S.R(124:126,1:123);
K_CF = S.K(124:126,1:123);

%3x3 constrained motions
M_CC = S.M(124:126,124:126);
C_CC = S.R(124:126,124:126);
K_CC = S.K(124:126,124:126);




%% FFT of excitation 

% FFT of total signal
yO1_fft = fft(yO1);
yO2_fft = fft(yO2);

yO1_sp = abs(yO1_fft)/n;
yO2_sp = abs(yO2_fft)/n;
yO1_sp_30 = yO1_sp(1:k_max);
yO2_sp_30 = yO2_sp(1:k_max);

% Spectrum of full yO1 and yO2
% figure;
% subplot(2,1,1), plot(freq_vec_30,yO1_sp_30, "LineWidth",1.2), title("Spectrum of Input Displacement y_O_1"), xlabel("[Hz]"), ylabel("[m]"), grid on;
% subplot(2,1,2), plot(freq_vec_30,yO2_sp_30, "LineWidth",1.2), title("Spectrum of Input Displacement y_O_2"), xlabel("[Hz]"), ylabel("[m]"), grid on;

% not needed the following check
% FFT until the required renge of 30 Hz, then add zeros to last frequencies
% k_max = floor(f_max / fs * n);
% yO1_trunc = yO1_fft(1:k_max);
% yO2_trunc = yO2_fft(1:k_max);
% zero padded signal
% yO1_padded = [yO1_trunc; zeros(n - length(yO1_trunc),1)];
% yO2_padded = [yO2_trunc; zeros(n - length(yO2_trunc),1)];
% check if zero padding loses important content 
% error1 = abs(yO1_fft) - abs(yO1_padded);
% error2 = abs(yO2_fft) - abs(yO2_padded);
% figure;
% subplot(2,1,1), plot(vect_f,error2, "LineWidth",1.2), title("Error of y_{O1padded} wrt y_{O1fft}"), xlabel("[Hz]"), ylabel("[m]") 
% subplot(2,1,2), plot(vect_f,error2, "LineWidth",1.2), title("Error of y_{O2padded} wrt y_{O2fft}"), xlabel("[Hz]"), ylabel("[m]") 
% Padded spectrum plot
% figure;
% subplot(2,1,1), plot(vect_f,abs(yO1_padded), "LineWidth",1.2), title("Spectrum of Input Displacement y_O_1"), xlabel("[Hz]"), ylabel("|fft(y_O_1)|") %[m]
% subplot(2,1,2), plot(vect_f,angle(yO1_padded), "LineWidth",1.2), title("Phase of Input Displacement y_O_2"), xlabel("[Hz]"), ylabel("/_fft(y_O_1)") 
% figure;
% subplot(2,1,1), plot(vect_f,abs(yO2_padded), "LineWidth",1.2), title("Spectrum of Input Displacement y_O_1"), xlabel("[Hz]"), ylabel("|fft(y_O_2)|") %[m]
% subplot(2,1,2), plot(vect_f,angle(yO2_padded), "LineWidth",1.2), title("Phase of Input Displacement y_O_2"), xlabel("[Hz]"), ylabel("/_fft(y_O_2)")




%% Spectrum and Time History of vertical displacements and accelerations

i = sqrt(-1); 

% Vectors initialization
yA = zeros(n, 1);
yB = zeros(n, 1);
yAdd = zeros(n, 1);
yBdd = zeros(n, 1);

sp_yA = zeros(n, 1);
sp_yB = zeros(n, 1);
sp_yAdd = zeros(n, 1);
sp_yBdd = zeros(n, 1);

y27 = zeros(n, 1);
y3 = zeros(n, 1);

for j = 1:n

    ome=2*pi*vect_f(j); 

    xO1 = 0;
    yO1 = yO1_fft(j);
    yO2 = yO2_fft(j);
    
    % for bode uncomment the following (and comment the lines above) and
    % change the plotting data for spectrum of yA.
    % xO1 = 0;
    % yO1 = 1;
    % yO2 = 1;

    xC = [xO1;yO1;yO2];
    Q0=-(-ome^2*M_FC+i*ome*C_FC+K_FC)*xC;  
    A=-ome^2*M_FF+i*ome*C_FF+K_FF; 
    vect_x0=A\Q0; 
    
    yA(j) = vect_x0(42);
    yB(j) = vect_x0(24);
    yAdd(j) = -ome^2*yA(j);
    yBdd(j) = -ome^2*yB(j);
    
    sp_yA(j) = abs(yA(j)) / n;
    sp_yB(j) = abs(yB(j)) / n;
    sp_yAdd(j) = abs(yAdd(j)) / n;
    sp_yBdd(j) = abs(yBdd(j)) / n;


    y27(j) = vect_x0(78);
    y3(j) = vect_x0(6);

end

% Spectrum of displacement and acceleration up to 30 Hz
sp_yA_30 = sp_yA(1:k_max);
sp_yB_30 = sp_yB(1:k_max);
sp_yAdd_30 = sp_yAdd(1:k_max);
sp_yBdd_30 = sp_yBdd(1:k_max);
 
% figure;
% subplot(2,1,1), plot(freq_vec_30,sp_yA_30, "LineWidth",1.2), xlabel('[Hz]'), ylabel('[m]'), title('Spectrum y_A'), grid on;
% subplot(2,1,2), plot(freq_vec_30,sp_yB_30, "LineWidth",1.2), xlabel('[Hz]'), ylabel('[m]'), title('Spectrum y_B'), grid on;
% figure;
% subplot(2,1,1), plot(freq_vec_30,sp_yAdd_30, "LineWidth",1.2), xlabel('[Hz]'), ylabel('[m/s^2]'), title('Spectrum y_A_d_d'), grid on;
% subplot(2,1,2), plot(freq_vec_30,sp_yBdd_30, "LineWidth",1.2), xlabel('[Hz]'), ylabel('[m/s^2]'), title('Spectrum y_B_d_d'), grid on;

% Time history of displacement and acceleration

yA_time = ifft(yA, 'symmetric');
yB_time = ifft(yB, 'symmetric');
yAdd_time = ifft(yAdd, 'symmetric');
yBdd_time = ifft(yBdd, 'symmetric');

% figure;
% subplot(2,1,1), plot(t, yA_time, "LineWidth",1.2), xlabel('[s]'), ylabel('[m]'), title('Time History y_A'), grid on;
% subplot(2,1,2), plot(t, yB_time, "LineWidth",1.2), xlabel('[s]'), ylabel('[m]'), title('Time History y_B'), grid on;
% figure;
% subplot(2,1,1), plot(t, yAdd_time, "LineWidth",1.2), xlabel('[s]'), ylabel('[m/s^2]'), title('Time History y_A_d_d'), grid on;
% subplot(2,1,2), plot(t, yBdd_time, "LineWidth",1.2), xlabel('[s]'), ylabel('[m/s^2]'), title('Time History y_B_d_d'), grid on;



%% Comparison of results time histories of yA, yB wrt to our seismic input
YO1 = ifft(yO1_fft, 'symmetric');
YO2 = ifft(yO2_fft, 'symmetric');

% figure;
% subplot(2,1,1), plot(t,yA_time, t,YO1, t,YO2, "LineWidth",1.2), xlabel('[s]'), ylabel('[m]'), title('Comparison of y_A wrt to Seismic data'), grid on, legend('y_A', 'y_{O1}', 'y_{O2}');
% subplot(2,1,2), plot(t,yB_time, t,YO1, t,YO2, "LineWidth",1.2), xlabel('[s]'), ylabel('[m]'), title('Comparison of y_B wrt to Seismic data'), grid on, legend('y_B', 'y_{O1}', 'y_{O2}');


%% Comparison of results spectra of yA, yB wrt to our seismic input
% figure;
% subplot(2,1,1), plot(freq_vec_30,sp_yA_30, freq_vec_30,yO1_sp_30, freq_vec_30,yO2_sp_30, "LineWidth",1.2), xlabel('[Hz]'), ylabel('[m]'), title('Comparison of y_A spectrum wrt to Seismic data'), grid on, legend('y_A', 'y_{O1}', 'y_{O2}');
% subplot(2,1,2), plot(freq_vec_30,sp_yB_30, freq_vec_30,yO1_sp_30, freq_vec_30,yO2_sp_30, "LineWidth",1.2), xlabel('[Hz]'), ylabel('[m]'), title('Comparison of y_B spectrum wrt to Seismic data'), grid on, legend('y_B', 'y_{O1}', 'y_{O2}');


%% the following is for comparing consistency of the procedure followed to
% compute time histories by checking the vertical displacements at nodal
% points closer to the excitation nodes

% y3_time = ifft(y3, 'symmetric');
% y27_time = ifft(y27, 'symmetric');
%
% figure;
% subplot(2,1,1), plot(t,y3_time, t,YO1, t,YO2, "LineWidth",1.2), xlabel('[s]'), ylabel('[m]'), title('Comparison of y_3 wrt to Seismic data'), grid on, legend('y_3', 'y_{O1}', 'y_{O2}');
% subplot(2,1,2), plot(t,y27_time, t,YO1, t,YO2, "LineWidth",1.2), xlabel('[s]'), ylabel('[m]'), title('Comparison of y_2_7 wrt to Seismic data'), grid on, legend('y_2_7', 'y_{O1}', 'y_{O2}');




