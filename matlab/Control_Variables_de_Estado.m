%% =====================================================
%% CÁLCULO DE PARÁMETROS DEL OBSERVADOR DISCRETO
%% Para Aeropéndulo a 30°
%% =====================================================
clc; clear; close all;

%% 1. FUNCIÓN DE TRANSFERENCIA IDENTIFICADA
num=[-9.019 0.8785];   
den=[1  2.791 0.1116];
sys_tf = tf(num, den);

fprintf('=== FUNCIÓN DE TRANSFERENCIA IDENTIFICADA ===\n');
sys_tf

%% 2. CONVERSIÓN A ESPACIO DE ESTADOS
[A, B, C, D] = tf2ss(num, den);

fprintf('\n=== MODELO EN ESPACIO DE ESTADOS ===\n');
fprintf('A =\n'); disp(A);
fprintf('B =\n'); disp(B);
fprintf('C =\n'); disp(C);
fprintf('D = %g\n\n', D);

%% 3. VERIFICAR CONTROLABILIDAD
Co = ctrb(A, B);
rank_Co = rank(Co);
fprintf('=== CONTROLABILIDAD ===\n');
fprintf('Rango de Co: %d / %d\n', rank_Co, size(A,1));
if rank_Co == size(A,1)
    fprintf('✓ Sistema CONTROLABLE\n\n');
else
    error('✗ Sistema NO controlable');
end

%% 4. DISEÑO DEL CONTROLADOR
p = [-0.1; 
     -0.2]


%K = acker(A,B,p)
K = place(A,B,p) %tambien podria usar este comando pero admite solo

%% 4.b LAZO CERRADO CON REFERENCIA Y CORRECCIÓN DE ESS
% Referencia (ej. 30 grados, o la unidad que estés usando)
ref = 30;

% Sistema en lazo cerrado sin pre-filtro (u = -Kx)
Sys_CL = ss(A - B*K, B, C, 0);

figure;
step(ref * Sys_CL);
grid on;
title('Realimentación de estados SIN corrección de Ess');
ylabel('Salida (y)');

% Calcular kr para eliminar error en estado estacionario
kr = -1/(C*inv(A - B*K)*B);   
fprintf('k_r = %.6f\n\n', kr);

% Sistema en lazo cerrado con pre-filtro (u = -Kx + k_r r)
Sys_CL_kr = ss(A - B*K, B*kr, C, 0);

figure;
step(ref * Sys_CL_kr);
grid on;
title('Realimentación de estados CON corrección de Ess');
ylabel('Salida (y)');

%% 5. VERIFICAR OBSERVABILIDAD
Mo = obsv(A, C)
rank_Mo = rank(Mo);
fprintf('=== OBSERVABILIDAD ===\n');
fprintf('Rango de Mo: %d / %d\n', rank_Mo, size(A,1));
if rank_Mo == size(A,1)
    fprintf('✓ Sistema OBSERVABLE\n\n');
else
    error('✗ Sistema NO observable');
end

%% 6. DISEÑO DEL OBSERVADOR
% Polos del observador: 5× más rápidos que el controlador
po=p*5;

fprintf('=== DISEÑO DEL OBSERVADOR ===\n');

disp(po);
%%
% Ganancias del observador
L = place(A',C',po)'

%% 7. SISTEMA DEL OBSERVADOR CONTINUO
% ẋ̂ = (A-LC)x̂ + Bu + Ly
A_obs = A - L*C;
B_obs = [B  L];      % entradas: [u; y]
C_obs = eye(2);      % salidas: x_hat
D_obs = zeros(2,2);

sys_obs_continuo = ss(A_obs, B_obs, C_obs, D_obs);

fprintf('=== SISTEMA OBSERVADOR CONTINUO ===\n');
fprintf('A_obs = A - L*C =\n'); disp(A_obs);
fprintf('B_obs = [B  L] =\n'); disp(B_obs);
fprintf('C_obs = eye(2) =\n'); disp(C_obs);
fprintf('D_obs = zeros(2,2) =\n'); disp(D_obs);

%% 8. DISCRETIZAR EL OBSERVADOR
Ts = 0.01;  % Período de muestreo: 10 ms = 100 Hz

fprintf('\n=== DISCRETIZACIÓN ===\n');
fprintf('Período de muestreo: Ts = %.3f s (%.0f Hz)\n\n', Ts, 1/Ts);

sys_obs_discreto = c2d(sys_obs_continuo, Ts);

Fe = sys_obs_discreto.A;
Be = sys_obs_discreto.B;
Ce = sys_obs_discreto.C;
De = sys_obs_discreto.D;

%% 9. ANÁLISIS DE ROBUSTEZ (MÁRGENES DE ESTABILIDAD)
% Para ver los márgenes, necesitamos la Función de Transferencia del
% CONTROLADOR DINÁMICO (K + Estimador) que va de 'y' a 'u'.

% Ecuaciones del controlador (Regulador por Estados):
% dx_est = (A - B*K - L*C)*x_est + L*y
% u      = -K*x_est

fprintf('\n=== ANÁLISIS DE ROBUSTEZ ===\n');

% 1. Construir el sistema del Controlador
A_ctrl = A - B*K - L*C;
B_ctrl = L;
C_ctrl = -K;
D_ctrl = 0;

Sys_Controller = ss(A_ctrl, B_ctrl, C_ctrl, D_ctrl);

% 2. Construir el sistema de la Planta (ya lo tienes, pero aseguramos)
Sys_Plant = ss(A, B, C, D);

% 3. Obtener la Función de Transferencia de Lazo Abierto (Loop Transfer)
% L(s) = Controlador(s) * Planta(s)
L_open_loop = Sys_Controller * Sys_Plant;

% 4. Graficar Bode y calcular márgenes
figure;
margin(L_open_loop);
grid on;
title('Diagrama de Bode y Márgenes de Estabilidad (Controlador + Estimador)');

% 5. Mostrar valores en consola
[Gm, Pm, Wcg, Wcp] = margin(L_open_loop);
fprintf('Margen de Fase (PM):     %.2f grados (a %.2f rad/s)\n', Pm, Wcp);
fprintf('Margen de Ganancia (GM): %.2f dB     (a %.2f rad/s)\n', 20*log10(Gm), Wcg);

% Interpretación rápida
if Pm < 30
    fprintf('⚠️ ALERTA: Margen de Fase bajo (<30°). El sistema podría oscilar o ser inestable ante retardos.\n');
elseif Pm >= 45
    fprintf('✅ ROBUSTEZ: Margen de Fase saludable (>45°).\n');
else
    fprintf('ℹ️ ESTADO: Margen aceptable, pero vigilar retardos.\n');
end

%% Simulación de validación
sys_cl_total = feedback(Sys_Plant * Sys_Controller, 1);
figure;
step(sys_cl_total);
title('Si esta gráfica converge, ES ESTABLE (Ignora a Bode)');