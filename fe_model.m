%% FINITE ELEMENT MODEL


%% Input data definition

rho = 7800; %[km/m^3]
E = 2.06*10^11; %[N/m^2]
alpha = 0.15; %[s]
beta = 9.0*10^-5; %[s^-1]

% Top&Bottom chords
A_tb = 115.5; %[cm^2]
J_tb = 48200; %[cm^4]

% Diagonal chords
A_d = 112.5; %[cm^2]
J_d = 18260; %[cm^4]

% Vertical chords
A_v = 76.84; %[cm^2]
J_v = 7763; %[cm^4]




%% Physical Values computation for 'truss_bridge.inp' file and Finite Element length

% Circular frequency of the time dependent forces
s = 1.5;
f_max = 30; %[Hz]
omega = s*f_max; %[Hz]
omega_rad = omega*(2*pi); %[rad/s^2]

% Linear mass = rho*A [kg/m]
m_tb = A_tb*10^-4*rho; 
m_d = A_d*10^-4*rho; 
m_v = A_v*10^-4*rho; 

% Axial stiffness = E*A [N]
ka_tb = E*A_tb*10^-4; 
ka_d = E*A_d*10^-4; 
ka_v = E*A_v*10^-4; 

% Bending stiffness = E*J [N*m^2]
kb_tb = E*J_tb*10^-8;
kb_d = E*J_d*10^-8;
kb_v = E*J_v*10^-8;


% Finite element length = sqrt((pow2(pi)/omega_rad)*sqrt((E*J*10^-8)/(rho*A*10^-4))) [m]
L_tb = sqrt( (pi^2/omega_rad) * sqrt(kb_tb/m_tb) );
L_d = sqrt( (pi^2/omega_rad) * sqrt(kb_d/m_d) );
L_v = sqrt( (pi^2/omega_rad) * sqrt(kb_v/m_v) );





