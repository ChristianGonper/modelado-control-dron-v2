#import "../template/notation.typ": *
#import "../figures/fig_006.typ": fig-006
#import "../figures/fig_013.typ": fig-013

== Control neuronal por imitación <subsec:control-neuronal-imitacion>

#heading(level: 3, numbering: none, outlined: false)[Formulación híbrida de predicción de fuerza deseada]

La implementación neuronal adoptada aprende la decisión de traslación que en el
controlador clásico define el lazo externo. En cada ciclo de control recibe variables
construidas a partir de la observación y de la referencia, y predice una fuerza deseada
$#FdWhat in RR^3$ en el sistema ENU. Posteriormente, esta salida sigue
los mismos límites y componentes clásicos que en la implementación previa. En la @fig:control-neuronal-hibrido
se representa el flujo de funcionamiento.

La interfaz compartida permite comparar de forma directa la decisión aprendida y la decisión
clásica. Por otro lado, una arquitectura donde la red neuronal actuase directamente sobre los rotores
contaría con un alcance más amplio y mezclaría el aprendizaje de la capacidad de seguimiento con
la estabilización.

La arquitectura híbrida obliga a separar las contribuciones clásica y neuronal en los resultados.
Por este motivo, la evaluación no cuantifica únicamente el error de seguimiento sino las saturaciones
y límites de actitud. De esta manera, se tiene una aproximación sobre las acciones observadas en el
entrenamiento así como las limitaciones de la dependencia de la propia distribución de entrenamiento
@ross2011dagger.

#figure(
  kind: image,
  supplement: [Figura],
  fig-006(),
  caption: [Estructura del controlador neuronal híbrido. La red neuronal sustituye únicamente la decisión traslacional del lazo externo para generar $#FdW$, delegando el filtrado de seguridad, la conversión fuerza-actitud y la estabilización en el lazo clásico interno. Fuente: elaboración propia.],
) <fig:control-neuronal-hibrido>

#heading(level: 3, numbering: none, outlined: false)[Construcción y selección de datos de imitación]

El conjunto de datos neuronal se construye en una fase posterior al ajuste
de los PD clásicos. Primero, el flujo clásico fija los escenarios, trayectorias,
perturbaciones, semillas y particiones entrenamiento--validación--prueba, así
como los controladores de referencia por familia. Después, se toma cada escenario y
se construye un conjunto de variantes del lazo externo, modificando exclusivamente las ganancias
$#Kpp$ y $#Kdp$ y conservando el resto de parámetros.

Las variantes implementadas escalan las ganancias mediante cinco perfiles: conservador,
base, agresivo y dos perfiles más amortiguados. En términos relativos, estos perfiles
aplican respectivamente los factores $(0.7, 0.9)$, $(1.0, 1.0)$, $(1.3, 1.2)$, $(1.6, 2.0)$ y $(1.4, 1.8)$ sobre
$(#Kpp, #Kdp)$. Cada variante se ejecuta en el mismo escenario y
se evalúa con las métricas de la simulación, considerando únicamente aquellos que
superan los filtros.

Entre los candidatos de cada escenario se identifica primero el menor
RMSE de posición. Se admiten después los candidatos situados hasta un 5 % por
encima de ese valor y, dentro de ese subconjunto, se escoge el de menor esfuerzo
de control y, si persiste el empate, se escoge el perfil más conservador. Esta segunda
ronda de ajuste permite generar objetivos de imitación sin modificar el lazo interno
de la referencia clásica cuyos parámetros se habían fijado previamente.

Este procedimiento debe interpretarse como una clonación de comportamiento. La red
observa las acciones de los PD externos y aprende a aproximar sus
fuerzas, no optimiza directamente el error de trayectoria ni posee una función
de recompensa por seguimiento. En consecuencia, también puede heredar sesgos o
errores de los PD en regiones concretas de la trayectoria. A su vez, si el
conjunto de entrenamiento contiene errores grandes o estados transitorios suficientemente
representados la red puede aprender respuestas en esa cobertura más agresiva alejada de la
referencia. La distinción de la naturaleza de lo que aprende la red a ejecutar justifica la
evaluación doble de la fidelidad supervisada y el comportamiento en el bucle cerrado.

#heading(level: 3, numbering: none, outlined: false)[Tensores, variables de entrada, objetivos y secuencias] <subsubsec:tensores-entradas-objetivos>

Los datos de entrada representan cada instante mediante nueve variables:
$
  bold(x)_k = [bold(e)_(p,k)^top \; bold(e)_(v,k)^top \; bold(a)_(r,k)^top]^top.
$ <eq:variables-neuronales>
Los errores de posición $bold(e)_(p,k)$ y velocidad $bold(e)_(v,k)$ se calculan
con la observación entregada al controlador, y la tercera parte del vector es
la aceleración de referencia en ENU. El objetivo supervisado es la fuerza deseada
de tres componentes que calcularía el PD externo con esas mismas variables, equivalente a la
ecuación @eq:pd-fuerza-deseada. Por tanto, existe una correspondencia directa, con el matiz
de cómo se trata la aceleración de referencia, entre el PD y la red neuronal.

Podrían añadirse variables de actitud, actuación, guiñada o estado observado
completo. Sin embargo, el objetivo de esta comparación es imitar el lazo externo
y no proporcionar a la red información que el lazo no necesita para calcular la
fuerza. Esta elección reduce la dimensionalidad y mantiene la interpretación como
sustitución del PD externo.

La MLP procesa tensores de forma $[B, 9]$, donde $B$ es el tamaño del lote de
entrenamiento. GRU y LSTM reciben tensores $[B, L, 9]$, con $L = 20$, y producen la
fuerza correspondiente al último instante de la ventana. Como el periodo de
control es #qty[0.02][s], la ventana recurrente cubre #qty[0.40][s] de muestra.
En entrenamiento, las ventanas se construyen dentro de cada simulación mediante
una ventana deslizante y se mantienen acotadas al conjunto de entrenamiento y sin
atravesar a otras simulaciones. Cada vez que se añade una nueva muestra, se elimina la
última en la cola, manteniendo el tamaño en 20. En inferencia, al comienzo de una simulación,
dado que todavía no existen muestras previas, se rellena la cola con la primera entrada hasta
rellenar la longitud.

La inferencia recurrente usada en este trabajo no es _stateful_ en el
sentido estricto. GRU y LSTM no conservan entre ciclos el estado oculto
calculado en la llamada anterior para usarlo directamente como estado inicial
de la siguiente. En cada ciclo se reconstruye una ventana con las últimas veinte
entradas normalizadas y se procesa completa, obteniendo la fuerza aplicada en el
último instante de esa ventana. Así, dos ejecuciones con la misma cola de entradas
producen la misma salida, sin depender de un estado interno acumulado fuera de
la ventana. En la @fig:ventana-deslizante se ilustra este funcionamiento.

La ventana temporal permite estudiar si la historia reciente aporta información
útil frente a retardos y dinámica de actuadores. El valor $L = 20$ fija una ventana corta y
común para las 2 arquitecturas. Como comprobación, se ejecutó un estudio de
sensibilidad con $L = 10$ y $L = 40$ para ambas redes y las diferencias observadas no
fueron suficientes para justificar un cambio en la configuración.

#heading(level: 3, numbering: none, outlined: false)[Arquitecturas y parámetros de MLP, GRU y LSTM]

La MLP emplea dos capas ocultas de 64 unidades con activación ReLU y una capa
lineal final de tres salidas. Con nueve entradas, el número de parámetros se
obtiene sumando pesos y sesgos de cada capa:
$(9 dot 64 + 64) + (64 dot 64 + 64) + (64 dot 3 + 3) = 4995$. GRU y LSTM usan una única
capa recurrente de 64 unidades y una proyección lineal final a tres componentes.
Con las fórmulas de PyTorch para una capa recurrente, sus tamaños son
14 595 y 19 395 parámetros entrenables, respectivamente. Y como se indicó, la salida
proviene del último instante de la ventana.

La MLP actúa como la referencia sin memoria explícita, de manera que dos entradas idénticas
producen la misma fuerza; mientras que GRU y LSTM permiten comprobar si la historia reciente
mejora la predicción. La anchura de 64 unidades, las dos capas ocultas de la MLP y la única
capa recurrente se mantienen fijas durante toda la evaluación. La decisión de los parámetros
se contrastó con una variante de 128 unidades; no obstante, la
mejora supervisada no produjo una ventaja sistemática, por lo que se decidió no
modificar los parámetros.

#figure(
  kind: image,
  supplement: [Figura],
  fig-013(),
  caption: [Gestión de la ventana temporal deslizante en redes recurrentes e inicialización mediante repetición de muestra en el arranque ($k = 0$). La cola FIFO genera un lote de dimensiones $[1, 20, 9]$ en cada inferencia. Fuente: elaboración propia.],
) <fig:ventana-deslizante>

#heading(level: 3, numbering: none, outlined: false)[Normalización, entrenamiento y selección del modelo]

Antes del entrenamiento se calcula la media y la desviación típica de entradas y
objetivos usando únicamente el conjunto de entrenamiento. Esta normalización evita que
variables con magnitudes absolutas mayores dominen la pérdida por mayor escala y se
expresa cada componente como desviación respecto a los estadísticos calculados en
entrenamiento. Estos mismos se aplican después a validación,
prueba e inferencia, y la salida de la red se desnormaliza antes de entregarla al
controlador.

El aprendizaje minimiza el error cuadrático medio (MSE) entre la fuerza
normalizada predicha por la red y la fuerza normalizada calculada por el PD especializado. La optimización se realiza con Adam @kingma2015adam y una tasa de
aprendizaje $10^(-3)$. Se configura un límite de 100 épocas, lotes de 64 muestras y
semilla 42 para reproducibilidad del entrenamiento. La robustez frente a la semilla
se comprobó con 2 valores adicionales y la variabilidad resultante no supuso un cambio
significativo en la interpretación de resultados. Este orden aleatorio se aplica solo
durante el entrenamiento, para reducir la dependencia del gradiente respecto a la secuencia
de lectura de los episodios.

Tras cada época se calcula la pérdida de validación y se guarda el _checkpoint_
con menor valor. El entrenamiento se detiene si el resultado de la validación no
obtiene una mejora tras diez épocas consecutivas y se conserva el mejor modelo,
reduciendo así el número de ejecuciones y limitando el sobreajuste.

Una pérdida supervisada baja indica que la red replica con precisión las fuerzas
emitidas por los controladores especializados en las muestras observadas.
No obstante, no implica necesariamente que minimice el error de posición en bucle
cerrado ya que pequeñas desviaciones de fuerza se pueden acumular y hacer a la red
visitar estados poco representados en el entrenamiento. Por ello, la evaluación
supervisada únicamente comprueba la fidelidad al controlador clásico.

#heading(level: 3, numbering: none, outlined: false)[Inferencia en bucle cerrado]

Durante la inferencia se construyen en cada ciclo las mismas variables de
entrada, se normalizan con los estadísticos aprendidos en entrenamiento y se
entregan a la red. La fuerza predicha se desnormaliza y se interpreta de nuevo
como $#FdWhat$. En MLP esta operación depende solo del instante
actual mientras que en GRU y LSTM se mantiene una cola de las últimas 20 entradas
normalizadas, procediendo según se indica en #link(<subsubsec:tensores-entradas-objetivos>)[tensores de entradas y objetivos].

Antes de convertir la fuerza a una actitud deseada, al igual que en la implementación
clásica, se limita la norma de la fuerza a $2.5 m g$, se restringe la inclinación mediante el ángulo máximo y se evitan solicitudes de empuje negativo imponiendo una componente
ascendente mínima. A continuación, el lazo interno clásico calcula momentos y se aplican las
saturaciones en los rotores.

La telemetría registra cuántas veces se activa el recorte de empuje y cuántas el
recorte de inclinación y se calculan porcentajes respecto al número de pasos de control
ejecutados en la simulación. Estas métricas se interpretan junto con el resto de parámetros
de salida, ya que una trayectoria puede
completarse por una intervención frecuente de las protecciones, indicando un funcionamiento
subóptimo de la red.

#heading(level: 3, numbering: none, outlined: false)[Alternativas implementadas fuera de la comparación]

Durante el desarrollo se implementaron alternativas que no forman parte de la
comparación principal del trabajo. Una de ellas aprende una programación de ganancias
instantánea en tiempo real: la red predice multiplicadores para las ganancias externas
$#Kpp$ y $#Kdp$, limitados a un intervalo prefijado, y el PD en
cascada calcula después la fuerza, la actitud y los mandos.

También se implementó una variante de predicción de fuerza con observación
ampliada. En lugar de usar solo las nueve variables necesarias para reproducir
el PD externo, se incorporan 31 variables que incluyen estado observado,
referencia, errores y una representación continua de la guiñada. Puede servir
para estudiar si el contexto adicional mejora la predicción, pero la red deja de comportarse como una sustitución estricta del lazo externo PD.
