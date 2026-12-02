#import "../template/notation.typ": *
#import "../figures/fig_001.typ": fig-001

== Motivación <subsec:motivacion-contexto>

El seguimiento autónomo de trayectorias de un cuadricóptero exige disponer de
una estimación suficiente de su estado respecto al entorno y a la referencia, y
transformar el error de seguimiento en una actuación que estabilice el vehículo
mientras lo conduce por el recorrido indicado. La dificultad no reside en
minimizar un error instantáneo respecto a una posición fija, sino que la referencia
evoluciona con el tiempo y el controlador actúa sobre un sólido rígido con dinámica
acoplada y expuesto a perturbaciones internas y externas. Por tanto, debe coordinar
la traslación y actitud sin perder la estabilidad ni fallar en el desplazamiento.

Esta naturaleza acoplada motiva el uso de una arquitectura de control en dos
niveles @beard2012small @mellinger2011minimum @lee2010geometric. En este
caso, un PD en cascada transforma en primer lugar los errores de posición y
velocidad en una fuerza deseada en el sistema de referencia local East--North--Up
(ENU). Posteriormente, el lazo interno convierte esa fuerza, junto con la referencia
de guiñada, en una actitud deseada, empuje y momentos en el sistema de referencia
cuerpo Forward--Right--Down (FRD). Finalmente, el mezclador (mixer) distribuye
estos mandos entre los cuatro rotores. Ajustar un único controlador para maniobras
de diversa naturaleza puede imponer un compromiso entre, por ejemplo, mantener una
posición y recorrer una geometría con movimiento cambiante continuo. La especialización
evita ese compromiso, pero escala el número de controladores a ajustar y validar
así como el cambio constante de ganancias en operación. Es por ello que en este
trabajo se decide construir un conjunto de controladores con un PD para cada
familia de trayectorias y se estudia si una implementación de tipo neuronal puede
condensar el funcionamiento en conjunto de los expertos. Esta idea de disponer de
parámetros de control distintos en función del régimen de operación está estrechamente
relacionada con la programación de ganancias (_gain scheduling_) @leith2000survey.

La comparación entre los dos enfoques requiere un entorno donde el modelo, referencias,
perturbaciones, semillas de aleatoriedad, límites de actuación y métricas permanezcan
bajo control. El simulador 6DOF desarrollado proporciona esta base de ensayo donde
todos los controladores comparten vehículo, observación de estado y cadena de actuación.
Asimismo, cada ejecución conserva trazabilidad sobre la configuración para poder reproducir
el experimento así como la telemetría necesaria para la revisión posterior. Esta plataforma
no pretende sustituir una futura validación en vuelo, sino aislar las diferencias en un
entorno controlado y reproducible.

#figure(
  kind: image,
  supplement: [Figura],
  fig-001(),
  caption: [Esquema conceptual del flujo experimental del trabajo. Consta de la generación de trayectorias, especialización de controladores clásicos, entrenamiento de redes neuronales y evaluación comparativa. Fuente: elaboración propia.],
) <fig:estrategia-experimental>

En la @fig:estrategia-experimental se detalla visualmente la lógica
experimental estructurada en dos etapas. La primera etapa ilustra la obtención de los
controladores expertos y generación de datos para entrenar las redes neuronales. La
segunda etapa muestra la evaluación comparativa de las tres referencias de control en el
simulador bajo las mismas condiciones: condiciones dentro de la distribución de
entrenamiento o _in-distribution_ (ID), y condiciones fuera de dicha distribución
u _out-of-distribution_ (OOD).

#heading(level: 3, numbering: none, outlined: false)[Problema abordado]

El problema principal del trabajo consiste en determinar si un único controlador mediante
redes neuronales, entrenado a partir de datos generados por controladores PD
optimizados para distintas familias de trayectorias, puede sustituir ese conjunto de
controladores cuando se evalúa bajo las mismas referencias y perturbaciones. La comparativa
debe indicar si la implementación neuronal conserva un comportamiento competitivo bajo
las condiciones conocidas y si posee una mejor transferencia a trayectorias compuestas,
nuevas y con variaciones.

Se comparan tres referencias. El _PD especializado_ es el controlador cuyos
parámetros se han fijado para la familia a la que pertenece la trayectoria. Un
_PD transferido_ es uno de esos mismos controladores aplicado, sin reajuste,
a otra familia. El sistema neuronal sustituye el lazo externo y realiza una
_predicción de fuerza deseada_ a partir de la observación y la referencia, produce
un vector tridimensional en el sistema de referencia ENU y conserva el lazo interno
clásico. De este modo, la red no transmite comandos directamente a los rotores ni genera
momentos en el sistema de referencia FRD.

Por un lado, el _rendimiento competitivo_ se define como la capacidad de
preservar, en bucle cerrado, la finalización de la trayectoria obteniendo al mismo
tiempo errores de seguimiento, esfuerzo de control y un uso de las protecciones
comparables a los de la referencia pertinente. Las métricas y criterios de evaluación
asociados a estos conceptos se definen en el #link(<subsubsec:metricas-criterios>)[epígrafe de métricas, criterios de éxito y análisis]. Por otro lado, la _transferencia_ se evalúa aplicando el
controlador fuera de las condiciones de operación para las que fue ajustado
originalmente. Para estructurar este análisis, la evaluación distingue entre
escenarios dentro de la distribución de entrenamiento (ID,
_in-distribution_) y fuera de ella (OOD, _out-of-distribution_),
cuyos atributos se definen posteriormente en el apartado @subsec:flujo-reproducibilidad.
En el caso ID, se evalúan escenarios del mismo tipo que los usados para ajustar los
PD y entrenar las redes, aunque con parámetros reservados para pruebas. En el caso OOD,
se imponen variaciones dinámicas no vistas, perturbaciones externas o nuevas geometrías.
Dentro de estas últimas referencias geométricas, se diferencian composiciones
de trayectorias ya conocidas y familias geométricas completamente inéditas.

Es importante precisar que este estudio no pretende demostrar la superioridad completa
de una arquitectura en particular, ni garantizar la robustez del sistema ante cualquier
perturbación física o su aptitud para vuelo real. Asimismo, no se atribuye al controlador
neuronal la acción de estabilización del lazo interno ni la gestión de protecciones impuestas
mediante saturaciones y límites de fuerza. El alcance de este trabajo se limita a una comparación
experimental trazable, realizada sobre un mismo modelo físico y entorno, entre la especialización
de ganancias, la transferencia de controladores clásicos y la imitación neuronal.

== Hipótesis y objetivos <subsec:hipotesis-objetivos>

La hipótesis central sostiene que un sistema neuronal único, entrenado por
imitación para predecir la fuerza deseada del lazo externo, puede alcanzar una
capacidad de seguimiento competitiva frente al PD especializado de cada familia
en condiciones conocidas y transferir mejor que los PD aplicados fuera de su
familia, mientras se conserva el lazo interno clásico en ambos.

El objetivo general es desarrollar un entorno reproducible de simulación que
permita determinar si el controlador neuronal por imitación puede sustituir
a un conjunto de controladores PD especializados y ofrecer un mejor rendimiento
en trayectorias no empleadas durante el ajuste de ganancias y entrenamiento.

Este objetivo se descompone en los siguientes objetivos específicos:

+ Formular e implementar un modelo 6DOF de cuerpo rígido para un cuadricóptero, con sistemas de referencia apropiados, actuadores, perturbaciones simplificadas y frecuencias de actualización diferenciadas;
+ Definir familias de trayectorias y parámetros que permitan repetir las condiciones experimentales;
+ Implementar un PD en cascada y obtener, mediante un ajuste determinista sobre los escenarios de entrenamiento, un controlador especializado para cada familia;
+ Valorar la especialización de los PD y su capacidad de transferencia al aplicar cada controlador a familias distintas de la nativa;
+ Entrenar MLP, GRU y LSTM para predecir la fuerza deseada y comparar la ausencia o presencia de memoria temporal bajo las mismas condiciones;
+ Evaluar la calidad de la predicción en ejecución supervisada y, de forma separada, el seguimiento en bucle cerrado en condiciones ID y OOD; y
+ Conservar resultados suficientes para reconstruir los experimentos.

== Estructura del documento <subsec:estructura-documento>

La aportación del trabajo es la integración de cuatro elementos: un simulador
6DOF, un conjunto de trayectorias y parámetros mediante escenarios, un proceso de
selección de PD en cascada especializado por familia y una comparación de MLP, GRU
y LSTM en bucle cerrado. El interés reside en construir un entorno que permita distinguir
qué propiedades proceden del PD especializado, qué aprende la red, qué aporta el lazo interno
clásico y cuáles son los límites de esta aproximación al problema.

Tras esta introducción, el documento se estructura en cuatro bloques. El estado del arte
sobre modelado, control clásico y control por imitación; la metodología, que detalla el
simulador y las arquitecturas de control evaluadas; el análisis de los resultados experimentales;
y, por último, las conclusiones y líneas futuras de desarrollo.
