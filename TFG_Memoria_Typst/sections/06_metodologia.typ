#import "../template/notation.typ": *
#import "../figures/fig_007.typ": fig-007
#import "../figures/fig_008.typ": fig-008

== Conjuntos de datos y métricas de evaluación <subsec:datos-metricas>

#heading(level: 3, numbering: none, outlined: false)[Criterios de comparación]

El objetivo no es demostrar una superioridad de una arquitectura en todos los
casos, sino determinar en qué condiciones un controlador neuronal puede sustituir
a varios PD especializados del lazo externo, qué se pierde al transferir un PD
fuera de su familia y qué papel desempeña la memoria temporal en redes GRU y
LSTM.

La primera referencia es el PD especializado de cada familia. Su función es
marcar el rendimiento esperable cuando el controlador clásico se ajusta para el
tipo de trayectoria evaluado. La segunda referencia es la transferencia cruzada:
aplicar esos mismos PD, con los parámetros ya fijados, a familias distintas sin
reajuste. De esta manera se pueden separar la calidad del controlador en sus condiciones
especializadas y la pérdida en el resto de situaciones.

Sobre esa base se evalúan las redes neuronales entrenadas por imitación. Primero
se mide la fidelidad supervisada con la fuerza deseada de los PD, si bien este valor
no sustituye a la ejecución en lazo cerrado. La evaluación de MLP, GRU y LSTM no presupone
que la recurrencia deba mejorar necesariamente el seguimiento. La memoria temporal puede ser
útil ante retardos o dependencia de estados anteriores, pero también puede introducir una
sensibilidad distinta cuando la trayectoria se aleja de la distribución de entrenamiento.

Los resultados se juzgan con error de seguimiento, actuación, saturación y uso de
limitaciones de manera independiente. Asimismo, se separa entre condiciones conocidas,
transferencia clásica y escenarios OOD para identificar en qué parte del procedimiento
aparece cada diferencia y su origen.

#heading(level: 3, numbering: none, outlined: false)[Diseño del conjunto de datos clásico] <subsubsec:diseno-dataset-clasico>

El conjunto contiene 150 episodios: 18 de `hold`, 48 de círculo, 48 de
Lissajous y 36 de `waypoint`. Sus divisiones por familia son
12/3/3, 34/7/7, 34/7/7 y 25/5/6 para entrenamiento, validación y prueba. En
total resultan 105 episodios de entrenamiento, 22 de validación y 23 de prueba.
La asignación de escenarios a cada conjunto se genera de forma determinista usando la semilla 1042.

Las familias se eligen para cubrir equilibrio en situación estacionaria, seguimiento
periódico en un plano, movimiento periódico en múltiples ejes y ejecuciones finitas con
aceleración, frenado y establecimiento. Cada una combina geometrías de distinta
exigencia con perfiles de drag, viento, ruido y actuadores. `hold` usa 18
combinaciones y menos perfiles porque no introduce la
diversidad geométrica del resto de familias y así evita una sobrerrepresentación
de muestras en el entrenamiento.

#heading(level: 3, numbering: none, outlined: false)[Métricas y criterios de éxito] <subsubsec:metricas-criterios>

Para las muestras $e_k = norm(bold(p)_(r,k) - bold(p)_k)_2$, se calculan para cada escenario
$
  e_"RMSE" = sqrt(1/N sum_(k=1)^N e_k^2), quad
  e_"MAE" = 1/N sum_(k=1)^N e_k, quad
  e_max = max e_k.
$
RMSE penaliza errores grandes, MAE describe el error medio y el máximo
detecta extremos puntuales.

La actuación se describe separadamente mediante empuje colectivo en N, momentos
en N·m y velocidad de rotor en rad/s. La saturación y degradación son
porcentajes de muestras y también se añaden los porcentajes de recorte de
norma e inclinación de la fuerza predicha por las redes neuronales.

Una trayectoria se considera exitosa si la terminación es de carácter temporal,
o finalización de trayectoria o de composición. Las referencias infinitas deben
alcanzar el límite temporal mientras `waypoint` debe completar su ruta.

== Flujo experimental y reproducibilidad <subsec:flujo-reproducibilidad>

#heading(level: 3, numbering: none, outlined: false)[Diseño global del procedimiento]

El procedimiento experimental sigue diez fases. Primero se ejecutan
comprobaciones iniciales del simulador y de escenarios representativos. Después
se genera el conjunto clásico inicial, se diagnostican los PD por familia y, si
es necesario, se busca un PD especializado para cada familia. Con esos controladores
con parámetros fijados se regeneran los escenarios clásicos y se ejecutan las simulaciones
tanto nominales como de transferencia cruzada.

A partir de esa base se generan los datos de imitación. Las fases siguientes entrenan
MLP, GRU y LSTM, evalúan su fidelidad supervisada, ejecutan la comparación cerrada sobre
el conjunto de prueba, evalúan el rendimiento ante la serie de escenarios OOD y, finalmente,
se preparan los resultados en tablas comparativas. Los comandos extensos de estas
fases se remiten al #link(<anejo:comandos>)[Anejo 1]. La @fig:procedimiento-experimental
sintetiza esta secuencia y separa conjuntos de pasos diferenciados.

El conjunto de entrenamiento interviene en el ajuste de controladores, la
normalización y la optimización de pesos, validación se usa para seleccionar el
_checkpoint_ de las redes, y prueba y OOD se emplean para la comprobación final del
rendimiento.

#heading(level: 3, numbering: none, outlined: false)[Configuración y comparación del entrenamiento]

Las tres arquitecturas comparten _dataset_, nueve entradas, tres objetivos, 64 unidades
ocultas, normalización de entrenamiento, MSE, Adam, tasa $10^(-3)$, lote 64, máximo de
100 épocas, paciencia 10 y semilla 42. Comparten también el criterio de guardar
el menor MSE de validación.

La comparación se realiza sobre el conjunto común de parámetros para evaluar únicamente
el efecto de sustitución de la arquitectura. Adicionalmente, se realizó un estudio
de sensibilidad a los parámetros de configuración para comprobar la robustez de la misma.

#heading(level: 3, numbering: none, outlined: false)[Evaluación en familias conocidas y transferencia clásica]

La evaluación ID utiliza los 23 episodios de prueba: 3
`hold`, 7 círculos, 7 Lissajous y 6 `waypoint`. En cada escenario
se ejecutan el PD nativo y las tres redes bajo idéntica configuración física. Así,
se realiza una primera comparativa contra el PD especializado de cada familia, que es
la referencia de mayor exigencia.

#figure(
  kind: image,
  supplement: [Figura],
  fig-007(),
  caption: [Flujo general del procedimiento experimental estructurado en 10 fases reproducibles. Se ilustran la generación progresiva de los datasets de entrenamiento, el flujo de optimización clásico, el entrenamiento neuronal y las etapas de validación y evaluación OOD. Fuente: elaboración propia.],
) <fig:procedimiento-experimental>

La transferencia clásica aplica los cuatro PD con parámetros fijados a cada uno de
los 23 escenarios. Esto produce $23 times 4 = 92$ ejecuciones y una matriz controlador--familia.
Las diferencias se atribuyen únicamente al cambio de controlador dado que se mantienen
el resto de parámetros fijos, incluida la semilla.

#heading(level: 3, numbering: none, outlined: false)[Evaluación fuera de la distribución de entrenamiento] <subsubsec:evaluacion-ood>

La evaluación OOD agrupa escenarios cuyos episodios no intervienen en ninguna otra
fase de la implementación. Su función es comprobar qué ocurre cuando los controladores
se someten a condiciones nunca vistas en la sintonización o entrenamiento de las redes.
La serie OOD se organiza por nivel de novedad. En todos los casos se ejecutan
las redes y los PD transferidos bajo las mismas condiciones y son los PD disponibles
los que se emplean como referencia para la comparativa.

La @fig:niveles-evaluacion resume las trayectorias empleadas en cada nivel
de evaluación. Se comienza con la variación sobre familias conocidas, después se evalúa
la transferencia cruzada y finalmente se presentan escenarios OOD para estudiar la
recombinación de capacidades ante geometrías nuevas. Con esta separación, los resultados
en OOD se pueden interpretar según el grado de novedad introducido.

#figure(
  kind: image,
  supplement: [Figura],
  fig-008(),
  caption: [Clasificación de los niveles de evaluación y generalización experimental. Se estructuran cuatro niveles con novedad y exigencia incremental: interpolación ID nominal, transferencia clásica, recombinación de capacidades conocidas y geometrías OOD. Fuente: elaboración propia.],
) <fig:niveles-evaluacion>

#heading(level: 3, numbering: none, outlined: false)[Variaciones y composiciones de familias conocidas] <subsubsec:variaciones-composiciones-ood>

El primer grupo OOD conserva rutas presentes en el entrenamiento, pero
modifica su exigencia o las combina. Incluye Lissajous
tridimensionales, más rápidas o con ruido elevado, composiciones secuenciales de
`hold`, `circle`, `waypoint` y tramos de mayor agresividad,
así como trayectorias helicoidales aproximadas mediante waypoints.

Esta separación permite evaluar dos preguntas distintas. Las variaciones de una
familia conocida miden si el controlador tolera cambios de parámetros de una estructura
ya presente. Las composiciones evalúan si un único procedimiento puede atravesar tramos
heterogéneos sin cambiar un controlador de forma explícita. Un PD especializado
puede funcionar bien en la parte para la que fue ajustado y degradarse al cambiar de
geometría, mientras que las redes MLP, GRU y LSTM se evalúan como controladores
únicos aplicados a toda la trayectoria.

#heading(level: 3, numbering: none, outlined: false)[Trayectorias completamente nuevas] <subsubsec:trayectorias-nuevas-ood>

El segundo grupo OOD introduce una novedad geométrica más intensa. Las
lemniscatas no pertenecen a las cuatro familias de entrenamiento y obligan a
seguir una curva cerrada, con cambios de curvatura y componentes verticales.
La implementación usa una lemniscata de Gerono en el
plano horizontal,
$
  x(t) = c_x + a sin(omega t), quad
  y(t) = c_y + b sin(2 omega t),
$
con una oscilación vertical opcional
$z(t) = c_z + A_z sin(omega_z t)$. En la serie OOD se emplean variantes
tridimensionales, de diversas velocidades y con perturbaciones combinadas.
Esta categoría es una prueba de mayor exigencia ya que cambia la estructura completa
de la referencia y exige modificaciones en la curvatura. Al mantenerla separada de las
otras trayectorias OOD se puede estudiar de manera independiente su comportamiento.
