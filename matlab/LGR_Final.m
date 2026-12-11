%% 1. Definición de la Planta y el Controlador
clear; clc; close all;

s = tf('s');

% Constantes del controlador dadas por el usuario
Kp =   0.25
Ki = 0.000001;

% Definición de la Planta G(s) basada en la imagen
% Nota: En la imagen se usan comas para decimales, en MATLAB usamos puntos.
% G(s) = (-9.019s + 0.8785) / (s^2 + 2.791s + 0.1116)
num_G = [-11.75 0.2961];;
den_G = [1 3.568 8.481e-5];
G = tf(num_G, den_G);
%% 2. Configuración para el LGR (Root Locus)
% Un PI tiene la forma: Kp * (s + Ki/Kp) / s
% Para el LGR, definimos la "forma" del controlador (sus ceros y polos)
% y dejamos la ganancia Kp como variable libre para la gráfica.

Zero_C = Ki / Kp;       % Ubicación del cero del controlador
C_shape = (s + Zero_C)/s; % Parte dinámica del controlador (sin la ganancia Kp)

% Sistema en lazo abierto para el LGR
L_open = C_shape * G;

%% 3. Cálculo de los Polos Deseados (Lazo Cerrado Real)
% Controlador completo con las ganancias especificas
C_real = Kp + Ki/s;

% Función de transferencia de Lazo Cerrado: T = (C*G) / (1 + C*G)
Sys_CL = feedback(C_real * G, 1);

% Obtener los polos exactos
polos_deseados = pole(Sys_CL);

%% 4. Graficar y Mostrar Resultados
figure('Name', 'LGR con Controlador PI');

% Dibujar el LGR variando la ganancia
rlocus(L_open); 
hold on;

% Graficar los polos específicos para Kp = 0.105
plot(real(polos_deseados), imag(polos_deseados), 'r*', 'MarkerSize', 12, 'LineWidth', 2);
legend('LGR (Trayectoria)', 'Polos con Kp=0.105, Ki=0.0075');
title(['Lugar Geométrico de las Raíces. Polos en: ' num2str(polos_deseados(1), '%.3f') ' y ' num2str(polos_deseados(2), '%.3f')]);
grid on;

% Mostrar resultados en consola
disp('-----------------------------------------');
disp('Función de Transferencia de la Planta G(s):');
G
disp('-----------------------------------------');
disp('Controlador PI C(s):');
C_real
disp('-----------------------------------------');
disp('POLOS DE LAZO CERRADO (Polos deseados):');
disp(polos_deseados);
disp('-----------------------------------------');

% Verificación de Estabilidad
if all(real(polos_deseados) < 0)
    disp('ESTADO: El sistema es ESTABLE con estas constantes.');
else
    disp('ESTADO: El sistema es INESTABLE con estas constantes.');
end

figure('Name', 'Margenes de Estabilidad');
bode(L_open)
grid on