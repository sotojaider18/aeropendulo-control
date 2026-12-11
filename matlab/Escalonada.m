% 1. Definimos los datos (Igual que hicimos antes)
T_cambio = 180;
T_total = 1000; % Asegúrate que esto cubra todo el tiempo de tu simulación
dt = 0.01;
t = 0:dt:T_total;

% Generamos los valores
indices = floor(t / T_cambio) + 1;
valores = [30, 60, 90, 120, 150];
indices(indices > length(valores)) = length(valores);
k_senal = valores(indices);

% 2. CREAMOS EL OBJETO TIMESERIES (Esto es lo clave)
% 'sim_k' será el nombre de la variable que buscaremos en Simulink
sim_k = timeseries(k_senal, t);