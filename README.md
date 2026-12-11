# Control de posición angular de un aeropéndulo

Dos hélices aplican empuje a un brazo que gira alrededor de un eje. Un potenciómetro mide el ángulo del brazo. En el laboratorio de Control I de la Universidad Distrital Francisco José de Caldas estudiamos el seguimiento angular con controladores PI ajustados por lugar de las raíces y exploramos la realimentación de estados. El reto fue seguir referencias entre 30° y 150° en un sistema cuya dinámica cambia con la inclinación.

[Ver el informe experimental](docs/informe-final.pdf) · [Consultar los resultados en CSV](resultados/desempeno.csv)

<img src="docs/montaje.jpg" alt="Montaje del aeropéndulo de dos actuadores en el laboratorio" width="245">

## Realimentación de estados

En el segundo parcial ensayamos la realimentación de estados sin observador. Identificamos un polo positivo en el sistema estudiado y con esa implementación no conseguimos estabilizar el brazo. Después probamos un diseño con observador que tampoco conseguimos hacer funcionar en el prototipo. El script de cálculo del observador documenta esa etapa del diseño.

## Ensayos de posición

| Referencia | Tiempo de establecimiento | Sobrepico |
|---:|---:|---:|
| 30° | 54,34 s | 42,02 % |
| 60° | 79,30 s | 56,66 % |
| 90° | 32,00 s | 90,30 % |
| 120° | 22,94 s | 63,65 % |
| 150° | 81,35 s | 29,27 % |

Datos del cuadro I del informe final, para la prueba escalonada con conmutación. A 90° se registró el mayor sobrepico. A 150° se obtuvo el menor sobrepico y el mayor tiempo de establecimiento. Esta diferencia motivó el análisis por punto de operación.

![Señales registradas durante el ensayo con referencia escalonada](resultados/referencia-escalonada.jpg)

## Archivos para explorar el proyecto

| Carpeta | Contenido |
|---|---|
| [matlab](matlab) | Diseño PI por lugar de las raíces, análisis en frecuencia, cálculo del observador y generación de la referencia escalonada. |
| [datos](datos) | Primera serie completa de calibración del potenciómetro, exportada de la hoja de laboratorio. Ángulo en grados y tensión en voltios. |
| [resultados](resultados) | Captura del osciloscopio de Simulink y tabla de desempeño del informe. |
| [docs](docs) | Fotografía del prototipo e informe final del grupo. |

## Exploración en MATLAB

Para los scripts se utilizan MATLAB y funciones de Control System Toolbox. Para explorar los archivos en el equipo, abre MATLAB en la raíz del repositorio.

1. Ejecuta `run('matlab/LGR_Final.m')` para graficar el lugar de las raíces del PI. Los valores efectivos son los de las variables del script. La leyenda original conserva ganancias de un ajuste anterior.
2. Abre [Control_Variables_de_Estado.m](matlab/Control_Variables_de_Estado.m) para consultar el diseño del observador alrededor de 30°. Los scripts que comienzan con `clear` reinician el espacio de trabajo, por lo que conviene estudiarlos por separado.
3. Ejecuta `run('matlab/Escalonada.m')` para generar `sim_k`, una referencia que recorre cinco ángulos en pasos de 180 s.

## Autoría

Proyecto académico de Diego Fernando Posada Aponte, Jaider Alejandro Soto Ovalle y David Esteban Bautista Alemán. Las mediciones corresponden al prototipo del grupo.
