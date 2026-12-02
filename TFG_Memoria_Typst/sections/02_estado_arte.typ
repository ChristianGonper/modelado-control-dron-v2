#import "../template/notation.typ": *
#import "../figures/fig_014.typ": fig-014

== Simulación y modelado de cuadricópteros

El cuadricóptero es un vehículo aéreo de seis grados de libertad cuya posición
y actitud evolucionan de forma acoplada, y cuya actuación proviene de un número
limitado de rotores. Esta combinación convierte el seguimiento de trayectorias
en un problema especialmente notable dentro de los sistemas no tripulados, dado
que el vehículo debe modificar su orientación para lograr la traslación requerida,
a la vez que mantiene la estabilidad y respeta los límites de actuación. Por este
motivo, la literatura de pequeños UAV tiende a describir el problema mediante modelos
de cuerpo rígido, sistemas de referencia bien definidos y arquitecturas de control en
cascada @beard2012small @mellinger2011minimum @lee2010geometric.

En un modelo de cuerpo rígido 6DOF, el estado del vehículo combina posición,
velocidad, actitud y velocidad angular. La traslación se logra al sumar
gravedad, fuerzas aerodinámicas y la fuerza generada por los rotores,
transformada del sistema de referencia cuerpo al sistema local. La rotación
se describe mediante las ecuaciones de Euler, donde los momentos aplicados
por los rotores modifican la velocidad angular en función de la matriz
de inercia. Este tipo de formulación permite estudiar la interacción entre
seguimiento de posición, inclinación, limitación de actuadores y estabilidad,
si bien no reproduce todos los fenómenos aerodinámicos de un vuelo.

El término _6DOF_ indica que el vehículo dispone de tres grados de libertad
en traslación y tres en rotación. Sin embargo, no puede imponer de forma independiente
aceleraciones en cada eje y actitud arbitraria al mismo tiempo. En un cuadricóptero
tradicional, los rotores generan empuje a lo largo del eje vertical del vehículo. La
fuerza lateral aparece al inclinar el cuadricóptero y, con ello, orientar una parte
del empuje hacia la dirección horizontal deseada. Esta es la razón física por la
que se dice que el seguimiento de posición y el control de actitud están acoplados.

Los sistemas de referencia son una parte esencial de esta formulación. En
aeronaves y vehículos aéreos se distinguen un sistema de referencia asociado al
entorno y otro asociado al vehículo. El primero permite expresar la posición, velocidad y
referencia de trayectorias de forma absoluta; mientras que el segundo facilita la
determinación de los momentos y fuerzas generados por los rotores. La transformación
entre ambos se realiza mediante una matriz de rotación asociada a la actitud. En este
contexto, los cuaterniones son una alternativa habitual a los ángulos de Euler ya que
representan la orientación sin introducir singularidades cinemáticas en actitudes
concretas @kuipers1999quaternions. Los ángulos de Euler siguen siendo
útiles para visualización y para fijar límites de operación, pero no el método más
robusto para el cálculo y propagación de la actitud durante la integración numérica.

La generación de fuerzas en un cuadricóptero se modela mediante una relación
cuadrática entre la velocidad angular del rotor y el empuje. Cada rotor contribuye
además al momento total mediante su posición respecto del centro de masas y el
par de reacción asociado a su sentido de giro @beard2012small @pounds2010modelling.
El mixer de los actuadores permite resolver el problema inverso, dado un empuje total
y tres momentos, calcula los empujes individuales que deberían producir los rotores.
Cuando la solución exige empujes negativos o que superan el máximo disponible,
aparecen saturaciones en los mandos. En este caso, el controlador podría haber calculado
una orden coherente, si bien no realizable. Por ello, la comparación de controladores no se
limita al error de posición sino que también se registra cuando una actuación no
se ha podido llevar a cabo.

#figure(
  image("../assets/diagramas/FIG-015.pdf", width: 100%),
  caption: [Mecanismos de actuación y movimiento en un cuadricóptero. Para cada maniobra se muestra la vista superior del vehículo en planta (izquierda) con la dirección de giro de cada rotor e indicaciones de desequilibrio de empuje ($+$, $-$, $=$), y el efecto físico resultante en vista lateral (derecha). La inclinación del vehículo ($phi$, $theta$) desvía el vector de empuje total ($T$) generando las componentes de fuerza lateral ($F_y$) o longitudinal ($F_x$) que posibilitan la traslación horizontal. Fuente: elaboración propia.],
) <fig:actuacion-movimiento>

La gestión de la actuación puede entenderse a partir de cuatro combinaciones
básicas (véase la @fig:actuacion-movimiento). Si los cuatro rotores
aumentan o reducen su empuje de forma parecida, cambia el empuje total y, por tanto,
la aceleración vertical en una actitud nivelada. Si aumenta el empuje en un lado
frente al opuesto, aparece un momento de alabeo y si la diferencia se produce entre
la parte delantera y la trasera, aparece un momento de cabeceo. La guiñada se obtiene
aprovechando los pares de reacción de rotores que giran en sentidos opuestos. De forma
resumida, cada rotor aporta una fuerza $T_i$ y el conjunto produce una salida del tipo
$ bold(u) = [T \; tau_x \; tau_y \; tau_z]^top, $
donde $T$ es el empuje colectivo y $tau_x$, $tau_y$ y $tau_z$ son los momentos en el
sistema FRD.

La integración temporal del modelo exige discretizar las ecuaciones diferenciales.
Los métodos de Runge--Kutta, y en particular RK4, son una opción
clásica cuando se busca una relación favorable entre precisión y coste computacional
@butcher2016numerical. En entornos de control digital es habitual separar la
frecuencia de integración física, la frecuencia de actualización del controlador y
la frecuencia de registro de telemetría. Entre dos ciclos de control, el último mando
calculado se mantiene constante mediante un bloqueador de orden 0, aproximando así
el comportamiento de un sistema digital que actúa sobre una dinámica continua
@astrom1997computer.

Existen plataformas probadas para simular vehículos aéreos. MATLAB, Simulink y
UAV Toolbox proporcionan herramientas para diseñar, simular, probar y desplegar
aplicaciones UAV, incluyendo escenarios, sensores, autopilotos y flujos de
prueba tanto en un ordenador como en _hardware-in-the-loop_ @mathworksUAVToolbox.
En el ámbito del software libre, RotorPy ofrece un simulador Python de multirrotores
orientado a educación e investigación, con dinámica 6DOF, aerodinámica, actuadores,
sensores, viento y validación frente a datos reales @folk2023rotorpy.

El presente trabajo no necesita reproducir toda la amplitud de esas
plataformas, sino que la modularidad completa y trazabilidad son los aspectos
más importantes. Se implementan las partes tratadas previamente: dinámica 6DOF,
sistemas de referencia concretos, actitud mediante cuaterniones, ley de control
cuadrática, mixer con saturación, perturbaciones de carácter simplificado, integración
y telemetría suficiente para reproducir y revisar cada ejecución.

== Entornos de programación y aprendizaje automático

La elección de un entorno de implementación condiciona las herramientas disponibles,
la reproducibilidad y la facilidad de inspección del trabajo. Python se ha
consolidado como un entorno para programación científica y simulaciones, con licencia
abierta y un ecosistema extenso de librerías. Su interés en este contexto no
reside en ser la opción más eficiente para un futuro vuelo embarcado, sino en permitir
expresar con claridad el modelo, generar datos, ejecutar comparativas y conectar
el simulador con herramientas de aprendizaje automático.

PyTorch proporciona tensores, funciones de pérdida y optimizadores que permiten entrenar
modelos supervisados y recurrentes en CPU o GPU @pytorchDocs. Además, incluye
implementaciones estándar de capas lineales, GRU, LSTM, pérdida MSE y Adam, lo que permite
trabajar a más alto nivel y evita el riesgo de introducir errores en componentes
ampliamente establecidos.

La reproducibilidad también depende de la gestión del entorno y de los archivos
relacionados con los experimentos. Herramientas como `uv` permiten declarar,
instalar y ejecutar entornos Python de forma repetible y sencilla @uvDocs.
El uso de archivos de configuración legibles, como YAML (_YAML Ain't Markup Language_,
un formato de texto legible para describir datos estructurados mediante claves,
listas y valores), facilita que escenarios, semillas, trayectorias, controladores
y condiciones de terminación puedan revisarse sin modificar código de una forma
visual y sencilla. Frente a JSON, que está muy extendido pero es más rígido para la
lectura y escritura por parte de un investigador, y frente a TOML, que resulta claro para
configuraciones relativamente planas, YAML ofrece una sintaxis cómoda para
describir estructuras jerárquicas con listas, diccionarios y bloques anidados
@yamlSpec @jsonRFC @tomlSpec. Finalmente, Git y GitHub proporcionan un soporte
común para historial de cambios, distribución del código y trazabilidad de los experimentos
@githubDocs. Gracias a este conjunto de herramientas, se facilita la auditoría y
reproducción de los experimentos por cualquier persona.

== Control clásico en cascada y programación de ganancias

El control clásico de cuadricópteros suele organizarse en cascada. El lazo
externo trabaja sobre posición y velocidad, y calcula una fuerza o aceleración
deseada en el sistema de referencia ENU. El lazo interno transforma
esa intención de traslación en una actitud deseada y estabiliza el vehículo
mediante momentos en el sistema de referencia FRD. Esta separación también se
observa en la velocidad: la dinámica traslacional es más lenta y requiere menos
correcciones que la dinámica angular
@beard2012small @mellinger2011minimum @lee2010geometric.

En esta arquitectura, el lazo externo no decide directamente las velocidades de
los rotores, sino que su salida es una fuerza deseada en el sistema local. Si el
vehículo se encuentra por debajo de la referencia, la fuerza tendrá una componente
vertical mayor; y si necesita avanzar horizontalmente, tendrá una componente en
esta dirección. El lazo interno toma la fuerza, calcula qué orientación del vehículo
permitiría generarla con el empuje disponible y modifica la actitud hacia esa
orientación. La guiñada de referencia completa la orientación, ya que la
dirección de empuje fija únicamente la dirección del eje vertical.

Los controladores PD y PID continúan siendo la referencia por su simplicidad,
interpretabilidad y bajo coste computacional. Un término proporcional corrige el
error de posición o actitud, un término derivativo amortigua la respuesta a partir
de la velocidad o la velocidad angular, y un término integral puede reducir errores
estacionarios. Sin embargo, la acción integral puede acumular mando durante saturaciones,
por lo que requeriría mecanismos de protección contra saturación (_anti-windup_). En este caso, una estructura de PD
junto con el dato de aceleración de trayectoria y compensación de fuerza de gravedad
resulta en una implementación más factible.

La sintonización de ganancias puede abordarse de varias maneras. El ajuste
manual permite contar con una intuición, pero dificulta la trazabilidad si no se
conservan todas las iteraciones. Las reglas clásicas de Ziegler--Nichols ofrecen
procedimientos sistemáticos para ciertas clases de sistemas, aunque no representan
directamente un cuadricóptero 6DOF con saturaciones y trayectorias espaciales
@ziegler1942optimum. También es posible utilizar controladores sobre modelos
linealizados en torno a puntos de operación, o buscar ganancias mediante optimización
numérica evaluada en simulación cerrada. Esta última aproximación resulta de especial
interés cuando el objetivo es comparar diversos candidatos bajo las mismas
trayectorias, límites y métricas.

Cuando un único conjunto de ganancias no ofrece un resultado satisfactorio en
todo el rango de operación, una respuesta clásica es la programación de ganancias.
Esta técnica selecciona o interpola parámetros de control según ciertas variables que
describen el punto de operación, de manera que distintas regiones del vuelo pueden
usar ajustes distintos @leith2000survey. Conceptualmente, un conjunto de
controladores especializados por familia de trayectoria se relaciona con esta idea, ya
que se cuenta con varios expertos y se aplica el más adecuado para cada condición.
No obstante, en este trabajo la implementación neuronal no realiza una interpolación
de ganancias explícita según unos criterios fijos, sino que aprende a predecir la fuerza
del lazo externo a partir de los mismos datos que usa el PD.

== Aprendizaje por imitación y control híbrido

El aprendizaje por imitación busca realizar un entrenamiento a partir de datos generados
por un sistema experto. En su forma más directa, esta clonación de comportamiento plantea
un problema supervisado: se reciben las observaciones del sistema y se aprende a reproducir
sus acciones. Este concepto tiene antecedentes en conducción autónoma, como ALVINN,
donde una red aprendía a producir comandos de dirección a partir de ejemplos humanos
@pomerleau1989alvinn. En robótica y control, la imitación evita el diseño de una
función de recompensa completa y permite la transferencia de comportamiento de un controlador
del que ya se dispone.

Sin embargo, la clonación de comportamiento tiene una limitación importante: los datos
proceden de estados visitados por el experto, pero durante la ejecución del procedimiento
aprendido se pueden cometer pequeños errores y visitar estados no representados en los datos
de entrenamiento. Esta diferencia entre las distribuciones de entrenamiento y la inducida por
el sistema aprendido se conoce como desplazamiento de distribución. Existen métodos como DAgger
@ross2011dagger que reducen este problema mediante la agregación de datos de los estados visitados por el sistema
neuronal y consultando de nuevo al sistema original. Si bien este trabajo no implementa
DAgger, es importante recordar que una pérdida supervisada baja en el entrenamiento no garantiza
un buen comportamiento en el bucle cerrado.

En aplicaciones de control físico, un procedimiento de aprendizaje automático puede reemplazar
todo el controlador o solo una parte de la arquitectura. Los enfoques híbridos conservan elementos
clásicos cuando estos aportan estabilidad, límites o interpretación. En este caso, una red aprende
el comportamiento del lazo externo, mientras que el lazo interno, el mixer y las protecciones
siguen siendo clásicos. No obstante, esto introduce el riesgo de atribuir efectos erróneamente a la red,
por lo que se han de identificar y separar las contribuciones de cada elemento.

== Redes neuronales para control

Las redes neuronales usadas en este trabajo se formulan como modelos
supervisados de regresión. La entrada es un vector o secuencia de vectores
construidos a partir de la observación y de la referencia de la trayectoria
mientras que la salida es una fuerza tridimensional en el sistema de referencia
ENU. Durante el entrenamiento, los parámetros se ajustan para reducir la diferencia
entre la fuerza predicha y la fuerza emitida por el PD especializado. Esta formulación
requiere representar los datos como tensores, agrupar muestras en lotes y optimizar una
función de pérdida diferenciable mediante retropropagación
@rumelhart1986learning @pytorchDocs.

El entrenamiento de una red no queda determinado solo por la arquitectura y los
datos. También depende de hiperparámetros, decisiones fijadas antes del
ajuste de pesos y sesgos que regulan cómo se realiza la optimización. Entre ellos
se encuentran la tasa de aprendizaje, el tamaño del lote, el número máximo de
épocas y los criterios de parada. A diferencia de los parámetros entrenables de
la red, estos valores no se aprenden sino que se seleccionan como parte del diseño.

Un lote o _batch_ es el conjunto de muestras que se procesan conjuntamente
antes de calcular una pérdida y actualizar los parámetros del modelo. Su tamaño
se denota habitualmente por $B$: valores mayores proporcionan una estimación más
estable del gradiente, mientras que valores menores introducen más variación
entre actualizaciones y requieren más iteraciones. Una época corresponde a
una pasada completa por las muestras de entrenamiento. La parada temprana detiene
el entrenamiento cuando la pérdida de validación deja de mejorar, y la paciencia
indica cuántas épocas consecutivas sin mejora se toleran antes de interrumpir el
proceso.

Una red neuronal no almacena reglas explícitas del tipo _if--then_, sino que
aprende pesos y sesgos que transforman las entradas en salidas. En regresión supervisada,
cada muestra proporciona un par entrada--objetivo y el entrenamiento modifica los
parámetros para minimizar una pérdida. Si $theta$ agrupa todos los parámetros de la red y
$cal(L)(theta)$ mide el error medio, el descenso por gradiente actualiza
los parámetros en la dirección opuesta al gradiente:
$ theta_(n+1) = theta_n - eta nabla_theta cal(L)(theta_n), $
donde $eta$ es la tasa de aprendizaje. Un valor demasiado grande puede hacer
que el entrenamiento oscile o diverja; uno demasiado pequeño puede volverlo
excesivamente lento. Optimizadores como Adam adaptan el tamaño efectivo de
actualización usando información acumulada de los gradientes, pero siguen
dependiendo de una tasa de aprendizaje base @kingma2015adam.

=== Redes feedforward

Una red _feedforward_ calcula la salida mediante una sucesión de capas aplicadas
en una sola dirección, desde la entrada hasta la predicción de la salida. En una
capa lineal, la salida se obtiene multiplicando la entrada por una matriz de pesos y
sumando un vector de sesgos. Si solo se encadenasen transformaciones lineales,
el modelo seguiría siendo equivalente a una transformación lineal global. Es por
esto que se introducen funciones de activación no lineales entre las capas. La
unidad lineal rectificada (ReLU) es una activación habitual por su simplicidad
y por facilitar el entrenamiento frente a saturaciones propias de otras funciones
@nair2010relu.

Para una capa general, la operación puede escribirse como
$ bold(z)^((ell)) = bold(W)^((ell)) bold(a)^((ell-1)) + bold(b)^((ell)), quad bold(a)^((ell)) = phi(bold(z)^((ell))), $
donde $bold(W)^((ell))$ y $bold(b)^((ell))$ son pesos y sesgos, y $phi$ es una
activación no lineal. La profundidad viene dada por el número de capas, mientras
que la anchura se asocia al número de unidades por capa.

El perceptrón multicapa, o MLP, combina varias capas lineales con activaciones
no lineales. Teóricamente, las redes _feedforward_ con suficientes unidades pueden
aproximar un amplio rango de funciones continuas @cybenko1989approximation.
De esta manera, se emplea la MLP como la referencia neuronal sin memoria, de manera que
dos entradas iguales producen la misma fuerza, sin importar lo ocurrido en el paso anterior.
Esta característica la hace más simple y de un menor coste computacional que las arquitecturas
recurrentes, pero también limita su capacidad para usar información de carácter temporal
cuando existen retardos o estados transitorios.

=== Redes recurrentes

Las redes neuronales recurrentes (RNN) amplían la formulación _feedforward_
mediante un estado oculto que se actualiza a lo largo del tiempo. En cada
instante el modelo procesa la entrada actual y una representación compacta
de la historia previa. Así, la salida no dependerá solo del error en ese
instante, sino también de cómo se ha alcanzado ese estado.

Una RNN básica puede resumirse mediante
$ bold(h)_k = phi(bold(W)_x bold(x)_k + bold(W)_h bold(h)_(k-1) + bold(b)_h), quad bold(y)_k = bold(W)_y bold(h)_k + bold(b)_y. $
El vector $bold(x)_k$ es la entrada en el instante determinado $k$, $bold(h)_k$
es el estado oculto que resume la historia procesada hasta ese instante e
$bold(y)_k$ es la salida. Durante el entrenamiento, la red se desenrolla en el
tiempo y el gradiente se propaga hacia atrás a través de la secuencia temporal.
Este procedimiento, conocido como retropropagación a través del tiempo (BPTT),
permite ajustar los mismos parámetros a partir de los errores observados en
la secuencia temporal.

Sin embargo, la RNN básica presenta dificultades para aprender dependencias
temporales largas. Durante la retropropagación, los gradientes pueden atenuarse
o crecer de forma excesiva, dificultando la conservación de información relevante
a lo largo de un gran número de pasos. Es por ello que las arquitecturas recurrentes
modernas cuentan con compuertas internas para regular qué información se conserva,
se actualiza o se descarta @bengio1994longterm. En la @fig:comparativa-arquitecturas-control
se ilustra la diferencia fundamental entre los enfoques estáticos y los temporales de los
dos tipos de arquitecturas.

*Long short-term memory (LSTM).* La arquitectura LSTM introduce un estado de celda y varias compuertas que
controlan la entrada, el olvido y la salida de información. Su objetivo es
facilitar que la red conserve información relevante durante más pasos temporales
que una RNN simple, mitigando el problema de gradientes desvanecidos
@hochreiter1997lstm. En el contexto del seguimiento de trayectorias, esta
memoria es positiva si la historia reciente contiene información sobre retardos
o evolución del error. Sin embargo, también provoca un aumento de parámetros en la
red y puede introducir sensibilidad ante patrones temporales débilmente representados
en el conjunto de datos de entrenamiento.

#figure(
  kind: image,
  supplement: [Figura],
  fig-014(),
  caption: [Comparativa conceptual de arquitecturas neuronales para control. En (A) se muestra el carácter puramente estático de la MLP. En (B) se detalla el flujo desenrollado de la RNN básica y su vulnerabilidad al desvanecimiento del gradiente. En (C) y (D) se contrasta la estructura selectiva con compuertas de la célula LSTM y la célula GRU. Fuente: elaboración propia.],
) <fig:comparativa-arquitecturas-control>

La LSTM separa dos magnitudes internas. El estado oculto $bold(h)_k$ es la
representación que se entrega al exterior de la celda y se usa para calcular la
salida o que sirve como entrada para el siguiente paso. El estado de celda $bold(c)_k$
actúa como una memoria interna más directa, diseñada para transportar información
a lo largo de la secuencia. Las tres compuertas principales regulan esa memoria:
la compuerta de olvido decide qué parte de $bold(c)_(k-1)$ se conserva,
la compuerta de entrada qué información nueva se incorpora, y la compuerta de
salida qué parte de la memoria actualizada se expone como $bold(h)_k$.
Una formulación habitual de la LSTM es
$
  bold(f)_k &= sigma(bold(W)_f [bold(h)_(k-1), bold(x)_k] + bold(b)_f), \
  bold(i)_k &= sigma(bold(W)_i [bold(h)_(k-1), bold(x)_k] + bold(b)_i), \
  tilde(bold(c))_k &= tanh(bold(W)_c [bold(h)_(k-1), bold(x)_k] + bold(b)_c), \
  bold(c)_k &= bold(f)_k dot.o bold(c)_(k-1) + bold(i)_k dot.o tilde(bold(c))_k, \
  bold(o)_k &= sigma(bold(W)_o [bold(h)_(k-1), bold(x)_k] + bold(b)_o), \
  bold(h)_k &= bold(o)_k dot.o tanh(bold(c)_k).
$
Aquí $sigma$ es la activación sigmoide, $tanh$ es la activación tangente hiperbólica,
$[bold(h)_(k-1), bold(x)_k]$ denota concatenación y $dot.o$ producto elemento a elemento.

*Gated recurrent unit (GRU).* La GRU también utiliza compuertas, pero con una estructura más compacta que la
LSTM. En vez de separar de manera explícita un estado de celda y otro oculto,
combina mecanismos de actualización y reinicio para decidir cuánta información
previa conserva y cómo incorpora la entrada actual @cho2014learning. Esto
la sitúa como una alternativa de red recurrente con menor complejidad que LSTM,
manteniendo la capacidad de procesar secuencias. Así, comparar GRU y LSTM bajo
unas mismas condiciones permitirá valorar si una memoria más compleja aporta una
mejora para el control en lazo externo.

En una GRU, la compuerta de actualización $bold(z)_k$ regula cuánto del estado
anterior se conserva frente a cuánto se reemplaza por una nueva propuesta. La
compuerta de reinicio $bold(r)_k$ controla cuánto influye el estado anterior al
calcular el candidato $tilde(bold(h))_k$. Una formulación habitual es
$
  bold(z)_k &= sigma(bold(W)_z [bold(h)_(k-1), bold(x)_k] + bold(b)_z), \
  bold(r)_k &= sigma(bold(W)_r [bold(h)_(k-1), bold(x)_k] + bold(b)_r), \
  tilde(bold(h))_k &= tanh(bold(W)_h [bold(r)_k dot.o bold(h)_(k-1), bold(x)_k] + bold(b)_h), \
  bold(h)_k &= (1 - bold(z)_k) dot.o bold(h)_(k-1) + bold(z)_k dot.o tilde(bold(h))_k.
$
Al no mantener un estado de celda separado, la GRU suele requerir menos
parámetros que una LSTM equivalente. No obstante, puede haber casos en los
que esta menor complejidad sea suficiente para capturar la dependencia
temporal e, incluso, reducir la sensibilidad frente a secuencias con escasa
representación.

En inferencia existen dos formas prácticas de usar una red recurrente. En una
ejecución _stateful_, el estado oculto calculado en un paso se conserva y
se entrega como estado inicial del paso siguiente. En una ejecución
basada en ventana, en cambio, para cada predicción se reconstruye una secuencia
de longitud fija, se procesa completamente y se provee la salida. La primera
opción evita recalcular de forma repetida información pasada, pero provoca una
dependencia del estado interno de la propagación de la red durante el episodio.
La segunda es más costosa computacionalmente, pero mantiene un impacto local dentro
de la ventana. Esta distinción será relevante posteriormente, ya que la implementación
efectuada usa ventanas temporales de longitud fija en vez de una inferencia recurrente
plenamente _stateful_.

El entrenamiento de estas arquitecturas conserva elementos del aprendizaje
supervisado. La normalización calculada solo con el conjunto (_split_) de
entrenamiento evita que variables de distinta escala dominen la función de pérdida
y reduce fugas de información desde validación o prueba. El error cuadrático medio
(MSE) es una función útil en este caso, al penalizar con mayor intensidad las desviaciones
grandes entre la predicción y la realidad. También se emplea validación para seleccionar un
_checkpoint_ sin ajustar los pesos sobre el conjunto de prueba y parada temprana para
detener el entrenamiento si no hay mejoría tras un número determinado de épocas.

== Evaluación, generalización y métricas

En sistemas dinámicos de este tipo, la evaluación se debe realizar tanto de forma
supervisada como sobre el comportamiento del sistema en lazo cerrado. Puede ocurrir que
una red aproxime muy bien la fuerza del controlador especializado en las muestras del
conjunto de prueba y, aun así, genere una trayectoria peor o incluso divergente cuando
sus predicciones se realimentan en la dinámica. Esta diferencia se debe al hecho de que
el control en el bucle cerrado modifica los propios estados futuros que ve la red,
transformando desviaciones en las fuerzas en datos de entrada diferentes. Por este
motivo, una evaluación de aprendizaje por imitación ha de distinguir entre fidelidad
supervisada, error de seguimiento y uso de las limitaciones del sistema.

La separación entre entrenamiento, validación y prueba es necesaria para poder estimar
el comportamiento en datos no usados para el ajuste de parámetros o la selección de
_checkpoints_. Además, cuando se busca estudiar transferencia, también se ha de distinguir
entre condiciones dentro de la distribución de entrenamiento (_in-distribution_, ID)
y fuera de ella (_out-of-distribution_, OOD). Así, las primeras comprueban
interpolación dentro de familias y perturbaciones ya representadas en el entrenamiento,
mientras que las segundas evalúan si se conserva un comportamiento razonable ante
recombinaciones o geometrías nuevas.

Las métricas de seguimiento han de capturar aspectos complementarios al error. De esta
manera, el RMSE penaliza con más intensidad errores grandes, MAE describe el error medio
y el error máximo detecta extremos puntuales. Estas magnitudes se deben interpretar
junto a saturaciones, esfuerzos de control y causas de finalización de las simulaciones,
ya que se puede lograr un error medio bajo con una demanda continua de acciones no
realizables.

== Posicionamiento del trabajo

El trabajo se sitúa en un punto intermedio entre el control clásico y el control
puramente aprendido. Por un lado, el control en cascada permite la separación
entre traslación y actitud, observabilidad sobre su funcionamiento, fuerza,
momento y saturaciones. Pero cuenta con una limitación debido al proceso de sintonización dependiente de la familia de trayectorias, movimientos
transitorios y perturbaciones consideradas. Por otro lado, las redes neuronales
son una manera flexible de aproximar relaciones a partir de los datos, pero obliga
a la distinción entre fidelidad supervisada y de comportamiento en lazo cerrado.

Este trabajo, por tanto, emplea un esquema híbrido, donde se mantiene el lazo interno
clásico, el mixer y las protecciones de actuación, y se sustituye únicamente el lazo
externo por una red neuronal entrenada por imitación. La red produce una fuerza deseada
en el sistema ENU, conservando así la separación entre el componente estocástico y los
elementos deterministas.
En este contexto, se construye un simulador con trazabilidad, se ajustan controladores
PD especializados y se entrenan arquitecturas MLP, GRU y LSTM para condensar el comportamiento
de los controladores clásicos. La comparativa completa la pérdida supervisada con métricas
de seguimiento, terminaciones y activación de las protecciones en lazo cerrado.
