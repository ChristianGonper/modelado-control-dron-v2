#import "../template/notation.typ": *
#import "../figures/fig_004.typ": fig-004
#import "../figures/fig_005.typ": fig-005

== Control clásico en cascada <subsec:control-clasico-cascada>

#heading(level: 3, numbering: none, outlined: false)[Arquitectura PD en cascada]

El controlador clásico cumple tres funciones. En primer lugar, proporciona la referencia
contra la que se compararán las implementaciones neuronales. En segundo lugar, genera los
datos para el propio aprendizaje por imitación. Y, en tercer lugar, aporta el lazo interno
de actitud que acompaña al lazo externo de tipo neuronal.

La estructura se separa en dos lazos. Un lazo externo para traslación, que recibe la observación de
posición y velocidad y la referencia de la trayectoria en el sistema ENU, y calcula una fuerza deseada
$#FdW$. El lazo interno recibe esa fuerza y la guiñada de referencia, construye una actitud
compatible con la dirección del empuje y calcula los momentos en el sistema FRD. Por último, el mixer
previamente descrito en el #link(<subsubsec:actuadores-mixer>)[epígrafe de actuadores, mixer y límites de actuación]
transforma el empuje colectivo y los momentos en comandos de rotor. Este flujo se puede ver en la
@fig:arquitectura-cascada.

Mediante esta separación se observa de forma clara qué parte será sustituida por aprendizaje y
por qué se dice que emplea la misma interfaz. Tanto el lazo externo clásico como la red neuronal
reciben los errores de posición y velocidad y entregan la fuerza deseada. Cabe mencionar que la
red recibirá como entrada también la aceleración requerida por la referencia, mientras que la compensación
de gravedad se añadirá de la misma manera que con el lazo externo clásico. A partir de la salida de fuerza, el resto del flujo permanecerá
idéntico.

#figure(
  kind: image,
  supplement: [Figura],
  fig-004(),
  caption: [Arquitectura del controlador clásico en cascada implementado. Se destacan el lazo externo (posición en mundo ENU), la conversión geométrica de fuerza a actitud y el lazo interno (estabilización de actitud en cuerpo FRD). La frontera de sustitución neuronal se sitúa en la señal de fuerza deseada $#FdW$. Fuente: elaboración propia.],
) <fig:arquitectura-cascada>

#heading(level: 3, numbering: none, outlined: false)[Ecuaciones, ganancias y límites]

La referencia de la trayectoria proporciona en cada instante posición, velocidad,
aceleración y guiñada. En las familias continuas, la aceleración procede de la
derivada analítica de la referencia mientras que en la familia `waypoint`, del perfil descrito e ilustrado en la @fig:perfiles-waypoint.

Con $#ep = bold(p)_r - bold(p)$ y
$#ev = bold(v)_r - bold(v)$ representando los errores de posición y velocidad,
respectivamente, donde $bold(p), bold(v) in RR^3$ corresponden a la
posición y velocidad observadas del vehículo en el sistema ENU, y
$bold(p)_r, bold(v)_r in RR^3$ son la posición y velocidad de referencia
dictadas por la trayectoria, el lazo externo calcula el comando de aceleración
$bold(a)_"cmd"$ y la fuerza deseada en ENU $#FdW$ mediante:
$
  bold(a)_"cmd" &= #Kpp dot.o #ep + #Kdp dot.o #ev + bold(a)_r, \
  #FdW &= m (bold(a)_"cmd" - [0 \; 0 \; -g]^top).
$ <eq:pd-fuerza-deseada>
Aquí, $bold(a)_r in RR^3$ representa la aceleración de referencia,
$m$ es la masa del cuadricóptero, $g$ la aceleración de la gravedad y el
símbolo $dot.o$ indica producto componente a componente. La aceleración de
referencia actúa como prealimentación de la trayectoria y el término gravitatorio
convierte la aceleración cinemática deseada en fuerza física. En un estacionario,
por ejemplo, $bold(a)_r = bold(0)$ y los errores nulos conducen a
$#FdW = [0 \; 0 \; m g]^top$, es decir, a la fuerza ascendente
necesaria para compensar el peso.

La norma de $#FdW$ define el empuje colectivo solicitado, limitado en el
controlador a $[0, 2.5 m g]$. Como se usa un sistema FRD, el empuje actúa en
dirección $-z_B$, de manera que para que el vehículo genere una fuerza
$#FdW$, el eje $z_B$ deseado se toma opuesto a dicha fuerza:
$ bold(z)_(B,d) = - (#FdW) / (norm(#FdW)). $
En caso de que la norma sea prácticamente nula, entonces la actitud se establece
como nivelada.

La guiñada de referencia completa la orientación deseada. Primero se forma un eje
horizontal auxiliar
$bold(x)_C = [-sin psi_r \; cos psi_r \; 0]^top$ y se obtiene
$bold(y)_(B,d)$ como producto vectorial entre $bold(z)_(B,d)$ y $bold(x)_C$,
normalizándolo cuando es posible. Después se calcula
$bold(x)_(B,d) = bold(y)_(B,d) times bold(z)_(B,d)$ y se construye la matriz
$#Rwbd$ con esos tres ejes como columnas. A continuación, esta matriz se
transforma a cuaternión para comparar la actitud deseada con la actitud observada.

La estructura en cascada y la conversión de una fuerza a actitud son
coherentes con formulaciones habituales de control de cuadricópteros
@beard2012small @mellinger2011minimum.
El error de actitud se calcula como
$bold(q)_e = bold(q)_(W B)^(-1) times.o #quatWBd$, donde $bold(q)_(W B)$ es el
cuaternión que describe la actitud observada del cuerpo $#frameB$ con respecto
al mundo $#frameW$, $#quatWBd$ es la actitud deseada calculada en el paso
anterior y el operador $times.o$ representa el producto de cuaterniones. En caso de
que la parte escalar del cuaternión de error sea negativa, este se cambia de signo para tomar la
representación equivalente de menor giro. Para errores pequeños, la desviación angular se
aproxima mediante el vector $#eq = 2 bold(q)_(e,v)$, donde $bold(q)_(e,v) in RR^3$ es la
parte vectorial del cuaternión $bold(q)_e$. Asumiendo una velocidad angular
de referencia nula, el momento solicitado en el sistema FRD $#tauB in RR^3$
se define como:
$
  #tauB = #Kpa dot.o #eq + #Kda dot.o (-#omegaB) + #omegaB times #IB #omegaB.
$ <eq:pd-actitud>
Aquí, $#Kpa$ y $#Kda$ son los vectores de ganancias proporcional y
derivativa del lazo de actitud, $#omegaB in RR^3$ es la velocidad angular
del vehículo en FRD y $#IB$ es su matriz de inercia respecto al centro de masas. El
último término compensa el acoplamiento giroscópico que aparece en la dinámica
rotacional descrita en el #link(<subsubsec:cinematica-dinamica-cuerpo>)[epígrafe de cinemática y dinámica del cuerpo rígido]. El resultado se satura por
componente con los límites declarados en el controlador.

Todos los controladores parten de unas ganancias por defecto que posteriormente se ajustarán y quedarán
fijadas en un PD especializado por familia en archivos `pid_<familia>_v1.yaml`. Y como se puede
observar, el controlador no incluye término integral. Esto se debe al riesgo de acumular mando durante las fases con saturación o cambios continuos de referencia, lo que exige mecanismos adicionales como _anti-windup_.

#heading(level: 3, numbering: none, outlined: false)[Elección del método de sintonización]

El objetivo del ajuste no es encontrar el óptimo analítico para una trayectoria
aislada, sino obtener un controlador adecuado para una familia completa de
trayectorias, con variantes de parámetros, perturbaciones y dinámica de actuadores.
Por este motivo, la sintonización se evalúa directamente en simulación sobre un conjunto
de trayectorias de entrenamiento y se emplean las métricas de seguimiento, actitud,
esfuerzo de control, saturación, degradación y finalización.

La alternativa de ajuste manual produciría un controlador válido si quedasen
registradas todas las iteraciones, pero aportaría menos trazabilidad que una
búsqueda reproducible. Reglas clásicas como Ziegler--Nichols se conciben para
sistemas y criterios de respuesta que no representan directamente un
cuadricóptero con lazos acoplados, saturaciones y trayectorias espaciales
variables. Un diseño basado en modelo linealizado también sería posible, pero
obligaría a fijar puntos de operación y criterios locales distintos de la
evaluación que se quiere ejecutar.

#heading(level: 3, numbering: none, outlined: false)[Algoritmo de búsqueda progresiva] <subsubsec:busqueda-progresiva>

La búsqueda comienza con un diagnóstico por familia sobre el conjunto de
entrenamiento definido en el #link(<subsubsec:diseno-dataset-clasico>)[diseño del conjunto de datos clásico]. En la @fig:optimizacion-pid se ilustra un esquema de este algoritmo. Para cada
familia se toman dos geometrías representativas, una lenta y otra exigente, y se
combinan con tres perfiles: nominal, viento Este y perturbación combinada. Si el
controlador inicial supera los filtros en todos los casos y su RMSE medio
queda por debajo del umbral seleccionado para la familia, se conserva sin reajuste. Los umbrales,
establecidos por heurística, son de #qty[0.25][m], #qty[0.35][m], #qty[0.45][m] y #qty[0.40][m] para
`hold`, `circle`, `lissajous` y `waypoint` respectivamente.

Cuando el diagnóstico exige ajuste, se modifican de forma conjunta los cuatro
bloques de ganancias: $#Kpp$, $#Kdp$, $#Kpa$ y $#Kda$. Cada candidato
se define mediante cuatro multiplicadores que escalan esos bloques completos.
La primera ronda evalúa 32 candidatos con multiplicadores log-uniformes entre
0.5 y 2, además del candidato inicial. A continuación se seleccionan los mejores
candidatos de esa ronda y se generan 16 perturbaciones locales alrededor
de ellos, de manera que cada familia cuenta con 49 evaluaciones para sintonizar
su controlador. Esta segunda fase se plantea como un refinamiento local tipo simplex, inspirado en
la lógica de Nelder--Mead @nelder1965simplex para explorar el entorno de los
mejores candidatos pero sin llegar a la convergencia.

Antes de comparar las puntuaciones de los controladores se aplican filtros. Se descartan
candidatos con métricas ausentes o no finitas, finalización no válida, más del 2 % de
saturación, más del 2 % de degradación del mando, o un error máximo superior al límite.

Los candidatos restantes reciben la puntuación
$
  J = e_"rms" + 0.5 e_max + 0.2 e_"att" + 0.1 u + 2 s + 2 d,
$ <eq:score-pd>
donde $e_"rms"$ y $e_max$ son métricas de posición,
$e_"att"$ es la RMS de los ángulos de actitud,
$s$ y $d$ son las fracciones de muestras con saturación y degradación, y
$
  u = overline(T) / (m g) + overline(norm(#tauB)) / 0.1.
$
El primer término de $u$ normaliza el empuje medio con el peso del vehículo y el
segundo usa #qty[0.1][N·m] como escala para los momentos. Esta métrica busca favorecer
controladores que requieren una menor actuación.

La selección final se realiza sobre la menor puntuación del conjunto. Dentro de un 5 %
de la mejor se escoge el controlador de menor esfuerzo medio, y si aún hay empate se prefiere
el más cercano al controlador inicial en término de multiplicadores. De esta manera, se favorecen
los cambios moderados a igualdad de resultado.

Los pesos de la ecuación @eq:score-pd, los umbrales, el intervalo de
multiplicadores, el número de candidatos y el margen del 5 % son decisiones
heurísticas de la ejecución. No son constantes derivadas de una teoría de control ni
demuestran una optimización global. Deben interpretarse como un óptimo local bajo un
presupuesto de cómputo razonable y con criterios declarados antes de evaluar
_test_ u OOD.

#heading(level: 3, numbering: none, outlined: false)[Controladores con parámetros fijados y transferencia cruzada]

El ajuste solo consulta escenarios del conjunto de entrenamiento. Una vez elegido
el candidato de una familia, sus ganancias, origen, conjunto de trayectorias de diagnóstico
y métricas se guardan en un YAML. Las ejecuciones posteriores, escenarios de validación, prueba
y OOD usan esos archivos como conjunto de controladores con parámetros fijados, sin modificarlos.

Se denomina PD especializado al controlador cuyos parámetros se han fijado para la misma
familia que la trayectoria evaluada. La transferencia cruzada consiste en
ejecutar un escenario con los PD de las demás familias sin reajustarlos, manteniendo
el resto de la configuración fija.

La matriz de transferencia permite cuantificar la importancia de disponer de un
PD optimizado por familia. También define una referencia para el controlador neuronal,
que debe compararse con los PD transferidos al evaluar la capacidad de usar la red
para condiciones distintas.

#figure(
  kind: image,
  supplement: [Figura],
  fig-005(),
  caption: [Flujo lógico de optimización y ajuste progresivo de ganancias clásicas. Los candidatos aleatorios globales se filtran por condiciones de estabilidad y seguridad antes de que se inicie el refinamiento local tipo simplex/Nelder--Mead. Fuente: elaboración propia.],
) <fig:optimizacion-pid>
