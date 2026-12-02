#import "../template/notation.typ": *
#import "../figures/fig_003.typ": fig-003
#import "../figures/fig_011.typ": fig-011
#import "../figures/fig_012.typ": fig-012

== Modelo físico y simulador 6DOF <subsec:modelo-simulador>

#heading(level: 3, numbering: none, outlined: false)[Requisitos, convenciones e hipótesis]

El simulador se ha planteado para que el controlador clásico y el controlador
neuronal se enfrenten al mismo problema físico y al mismo flujo de actuación, es
decir, comparten la misma interfaz, de manera que el simulador no diferencia la
naturaleza del controlador. De esta manera, las diferencias observadas se deberán
exclusivamente al controlador y no a factores externos.

El estado se escribe como $bold(x) = (#posW, #velW, #quatWB, #omegaB)$,
posición y velocidad en el sistema de referencia mundo $#frameW$,
orientación del cuerpo respecto del mundo y velocidad angular en el sistema de
referencia cuerpo $#frameB$. La entrada que se aplica al simulador está
formada por la fuerza total de los rotores y el momento total, ambos
expresados en el sistema de referencia cuerpo. La salida registrada incluye
el estado, la observación entregada al controlador, la referencia de
trayectoria, el comando solicitado y la actuación aplicada. De esta manera
se puede comprobar cuándo y por qué un mando no ha podido aplicarse.

#figure(
  image("../assets/diagramas/FIG-002.pdf", width: 82%),
  caption: [Sistemas de referencia empleados por el simulador. El sistema mundo sigue la convención ENU y el sistema cuerpo la convención FRD; el empuje total se aplica en la dirección opuesta al eje vertical del cuerpo ($z_B$). Fuente: elaboración propia.],
) <fig:marcos-referencia>

El sistema de referencia $#frameW$ sigue la convención ENU, donde $x$ apunta al Este,
$y$ al Norte y $z$ hacia arriba. El sistema de referencia $#frameB$ es FRD, donde
$x_B$ apunta hacia delante, $y_B$ a la derecha y $z_B$ hacia abajo. Los rotores
deben generar empuje en dirección $-z_B$ (véase @fig:marcos-referencia). La
matriz de rotación $#Rwb (#quatWB)$ transforma vectores expresados en FRD a
vectores expresados en ENU. La actitud se almacena mediante el cuaternión
$#quatWB = [q_0, q_1, q_2, q_3]^top$. Las magnitudes se expresan en el Sistema
Internacional y los ángulos solo se convierten a grados para visualización.

Se supone un cuerpo rígido de masa e inercia constantes, centro de masas fijo y
gravedad uniforme. Los rotores se modelan con un empuje proporcional al cuadrado
de su velocidad angular, con retardo y _lag_ de primer orden. No se modelan aerodinámica avanzada, _flapping_ de rotores, flexibilidad estructural ni sensores físicos detallados.

#heading(level: 3, numbering: none, outlined: false)[Vehículo de referencia y parámetros físicos]

Se ha definido un cuadricóptero hipotético de #qty[1][kg], gravedad
#qty[9.81][m/s#super[2]] e inercia en ejes principales
$#IB = op("diag")(0.05, 0.05, 0.10) #h(0.2em) upright("kg·m")^2$. Los cuatro rotores
se sitúan, en el sistema de referencia FRD, en
$
  bold(r)_(i,B) in {(0.17, 0.17, 0), (0.17, -0.17, 0), (-0.17, 0.17, 0), (-0.17, -0.17, 0)} #h(0.2em) upright("m"),
$
lo que corresponde a una configuración en X respecto a los ejes de cuerpo. Los sentidos
de giro se codifican mediante $s_i = {-1, 1, 1, -1}$, donde el signo determina el par de reacción de guiñada. En la @fig:configuracion-rotores se muestra un esquema de la configuración del vehículo.

#figure(
  kind: image,
  supplement: [Figura],
  fig-011(),
  caption: [Configuración en X de los motores y sentidos de giro del rotor en el sistema de referencia cuerpo. La dirección física de los rotores se asocia con el signo del momento de reacción en guiñada. Fuente: elaboración propia.],
) <fig:configuracion-rotores>

Cada rotor utiliza $k_f = 1 times 10^(-4) #h(0.2em) upright("N·s")^2 / upright("rad")^2$ para el empuje y
$k_m = 1 times 10^(-6) #h(0.2em) upright("N·m·s")^2 / upright("rad")^2$ para el par de reacción. En los escenarios se toma $omega_max = 500 #h(0.2em) upright("rad/s")$, de modo que el empuje
máximo por rotor es
$
  T_max = k_f omega_max^2 = 25 #h(0.2em) upright("N").
$ <eq:empuje-maximo-rotor>
Este límite es arbitrario y muy superior al empuje por rotor en estacionario
($m g / 4 tilde.eq 2.45 #h(0.2em) upright("N")$). El controlador impone además un límite de
fuerza total de $2.5 m g$ antes de la conversión a actitud, de manera que una
saturación de rotor se interpretará como límite en la asignación.

La metodología seguida mantiene el mismo vehículo en todos los escenarios de
comparación, si bien el simulador permitiría cambiar masa, inercia o parámetros
de rotor en la configuración individual de cada escenario.

#heading(level: 3, numbering: none, outlined: false)[Cinemática y dinámica del cuerpo rígido] <subsubsec:cinematica-dinamica-cuerpo>

Sean $#FB$ y $#tauB$ la fuerza y el momento aplicados en el sistema
de referencia FRD. La dinámica traslacional es
$
  dot(bold(p))_frameW &= #velW, \
  m dot(bold(v))_frameW &= #Rwb #FB + #FdW + [0 \; 0 \; -m g]^top,
$ <eq:dinamica-traslacional>
donde $#FdW$ es el drag lineal definido en el #link(<subsubsec:perturbaciones-observacion-seguridad>)[epígrafe de perturbaciones, observación y seguridad]. La dinámica rotacional se expresa como
$
  dot(bold(q))_(frameW frameB) &= 1/2 #quatWB times.o [0 \; #omegaB^top]^top, \
  dot(bold(omega))_frameB &= #IB^(-1) (#tauB - #omegaB times #IB #omegaB).
$ <eq:dinamica-rotacional>
Durante las evaluaciones intermedias del método de Runge--Kutta y al final de
cada paso se normaliza el cuaternión, evitando así que los errores numéricos
acumulados separen su norma de la unidad.

El estado avanza mediante Runge--Kutta de cuarto orden (RK4) y paso fijo de
#qty[0.01][s]. Esta elección se sustenta en un menor coste computacional y una
discretización suficiente para trayectorias sin maniobras bruscas. El comando
aplicado se mantiene constante durante cada paso de integración @butcher2016numerical.

#heading(level: 3, numbering: none, outlined: false)[Actuadores, mixer y límites de actuación] <subsubsec:actuadores-mixer>

Para el rotor $i$, la velocidad aplicada determina empuje y par de reacción
mediante
$
  T_i = k_f omega_i^2, quad Q_i = s_i k_m omega_i^2,
$ <eq:rotor-cuadratico>
donde $s_i in {-1, 1}$ representa el sentido de giro. La fuerza del rotor en
el sistema FRD es $bold(F)_(i,B) = [0 \; 0 \; -T_i]^top$ y su contribución al
momento incluye el término de brazo $bold(r)_(i,B) times bold(F)_(i,B)$ y el par de
reacción $[0 \; 0 \; Q_i]^top$. El modelo cuadrático de empuje y par de
reacción es una aproximación habitual en modelos de cuadricóptero de bajo orden @beard2012small @mellinger2011minimum.

El mixer transforma una petición de empuje total y momentos en comandos individuales
de rotor. Para ello construye una matriz de asignación $bold(M)$ cuyas columnas recogen
la contribución de cada empuje $T_i$ al empuje total y momentos de alabeo, cabeceo y guiñada:
$
  mat(T; tau_x; tau_y; tau_z) =
  underbrace(
    mat(
      1, 1, 1, 1;
      -y_1, -y_2, -y_3, -y_4;
      x_1, x_2, x_3, x_4;
      s_1 k_m / k_f, s_2 k_m / k_f, s_3 k_m / k_f, s_4 k_m / k_f
    ),
    bold(M)
  )
  mat(T_1; T_2; T_3; T_4).
$ <eq:matriz-mixer>

Por tanto, un rotor situado a la derecha del vehículo
($y_i > 0$) aporta momento de alabeo negativo cuando aumenta su empuje, mientras
que un rotor situado delante ($x_i > 0$) aporta momento de cabeceo positivo, como se
muestra en la @fig:actuacion-movimiento.

La solución del sistema se obtiene invirtiendo la matriz de asignación ($bold(M)$) para
la geometría definida. Tal como se ilustra en el esquema de la @fig:flujo-mixer,
el mixer separa la contribución del empuje colectivo solicitado ($T$) de la parte debida
a los momentos de actitud ($#tauB$):
$
  T_"thrust_part" &= bold(M)^(-1) [T, 0, 0, 0]^top, \
  T_"moment_part" &= bold(M)^(-1) [0, tau_x, tau_y, tau_z]^top.
$

Para evitar que los empujes finales superen los límites físicos individuales de los actuadores,
establecidos en el rango $[T_min, T_max]$, se evalúa la existencia de una holgura en el
empuje colectivo. Los límites inferior ($delta_min$) y superior ($delta_max$) para el
desplazamiento del colectivo se calculan determinando el valor más restrictivo de entre los
cuatro rotores:
$
  delta_min &= max_i (T_min - T_("thrust_part", i) - T_("moment_part", i)), \
  delta_max &= min_i (T_max - T_("thrust_part", i) - T_("moment_part", i)).
$

#figure(
  kind: image,
  supplement: [Figura],
  fig-012(),
  caption: [Esquema lógico y toma de decisiones del mezclador de rotores (mixer) ante condiciones nominales y saturadas. Se prioriza el control de actitud mediante el recorte proporcional de momentos ($k$) frente a la desviación del empuje colectivo solicitado. Fuente: elaboración propia.],
) <fig:flujo-mixer>

A partir de estos márgenes de holgura, el algoritmo del mixer bifurca su ejecución en dos posibles rutas:

- *Ruta Nominal* ($delta_max >= delta_min$): Existe un rango para ajustar el colectivo sin perturbar los momentos. El desplazamiento se halla mediante $delta = op("clip")(0.0, delta_min, delta_max)$, dando lugar al empuje solicitado por rotor:
  $ T_("req", i) = T_("thrust_part", i) + delta + T_("moment_part", i). $

- *Ruta de Saturación* ($delta_max < delta_min$): No existe ninguna solución factible y los límites de los motores impiden satisfacer simultáneamente el colectivo y la actitud. En esta condición, el mixer prioriza la estabilidad frente a la consigna de empuje colectivo. Se fija un empuje medio de referencia $T_"target" = (T_min + T_max) / 2.0$ y se aplica un recorte proporcional $k in [0, 1]$ a la parte de momentos para asegurar que ningún rotor sature:
  $ k = min_i (op("recorte")(T_"target", T_("moment_part", i))), $
  donde la función de recorte evalúa la holgura disponible hasta los límites de empuje en función del sentido de giro y actuación del rotor:
  $
    op("recorte")(T_"target", T_("moment_part", i)) = cases(
      display((T_max - T_"target") / T_("moment_part", i)) & "si " T_("moment_part", i) > 0,
      display((T_min - T_"target") / T_("moment_part", i)) & "si " T_("moment_part", i) < 0.
    )
  $
  El empuje resultante para cada motor es:
  $ T_("req", i) = T_"target" + k T_("moment_part", i). $

En cualquiera de los dos casos en que la consigna original deba modificarse para cumplir los límites físicos
de los actuadores, el simulador registra una degradación del mando. Finalmente, los empujes se limitan de
forma estricta mediante $T_("req", i) = op("clip")(T_("req", i), T_min, T_max)$
y se transforman en velocidades angulares de consigna del rotor $omega_i = sqrt(T_("req", i) / k_f)$.

La dinámica de rotor combina un retardo puro discretizado y un _lag_ de primer orden.
El retardo puro retrasa la consigna un número entero de pasos del lazo de física,
mientras que el _lag_ aproxima que la velocidad del rotor no alcanza instantáneamente
el comando, sino que se aproxima a él con una constante de tiempo $tau$.
En las ejecuciones se emplean, según el perfil de la trayectoria, valores de
$tau = #qty[0.03][s]$ con retardo de #qty[0.01][s] y $tau = #qty[0.05][s]$ con retardo
de #qty[0.02][s].

#heading(level: 3, numbering: none, outlined: false)[Perturbaciones, observación y seguridad] <subsubsec:perturbaciones-observacion-seguridad>

El drag lineal se calcula en el sistema de referencia FRD a partir de la
velocidad relativa respecto al viento:
$ bold(v)_(r,B) = #Rwb^top (#velW - bold(v)_(w,W)), $
y se vuelve a expresar en ENU como
$ #FdW = #Rwb (-#DB bold(v)_(r,B)). $ <eq:drag-lineal>

En el simulador se han implementado dos niveles de trayectorias con distinta
disipación. También puede aplicarse un viento definido por una magnitud, dirección y
sentido fijos durante toda la ejecución. La observación que recibe el controlador puede
incluir una pequeña componente gaussiana que representa de forma simplificada que la
señal observada no es perfecta; mientras que la dinámica base, la integración y la evaluación continúan usando el estado real. La semilla del escenario fija la
inicialización pseudoaleatoria, de modo que un mismo YAML puede reproducirse.

La simulación termina si el vehículo impacta con el suelo, si la inclinación de
_roll/pitch_ supera el límite configurado, si aparece un valor no finito o si la
saturación de actuadores persiste más que el tiempo permitido. En las ejecuciones se usa un umbral de #qty[2][s] para saturación persistente y un límite de
inclinación de #qty[1.256][rad]. La ejecución del simulador mantiene además límites
internos de posición y velocidad para detener trayectorias numéricamente divergentes.

#heading(level: 3, numbering: none, outlined: false)[Trayectorias y escenarios reproducibles]

Las familias de trayectorias se eligieron para introducir una variabilidad suficiente
sin convertir este módulo en un problema excesivamente complejo. En la @fig:familias-trayectorias
se muestra un caso representativo de cada familia. `hold` exige
mantener una posición y una guiñada constantes. `circle` impone una trayectoria
horizontal con aceleración centrípeta y avance continuo, que introduce un efecto no
periódico con el viento. `lissajous` introduce un movimiento periódico acoplado
entre ejes:
$
  x(t) &= c_x + A_x sin(omega_x t), \
  y(t) &= c_y + A_y sin(omega_y t), \
  z(t) &= c_z + A_z sin(omega_z t).
$ <eq:lissajous>
Al usar frecuencias distintas por eje, la referencia cubre una región espacial
más rica que un círculo y obliga al controlador a seguir cambios simultáneos de
posición, velocidad y aceleración.

#figure(
  image("../assets/diagramas/FIG-009.pdf", width: 90%),
  caption: [Familias de trayectorias analíticas del simulador. Cada geometría introduce estímulos diferentes (estacionario, velocidad variable, aceleración acoplada en 3 ejes o tramos discretos). Fuente: elaboración propia.],
) <fig:familias-trayectorias>

La familia `waypoint` define una trayectoria punto a punto. El vehículo debe
alcanzar una serie de posiciones, frenar, asentarse dentro de una tolerancia de
posición y velocidad y permanecer allí durante un tiempo de asentamiento
configurable (con un valor por defecto de #qty[0.40][s]) antes de avanzar al
siguiente punto. Para cada tramo se genera una coordenada escalar $s(t)$ sobre
la recta que une dos waypoints. Si la distancia permite alcanzar la velocidad
máxima, el perfil es trapezoidal, con aceleración constante, tramo de velocidad
constante y frenado. Si el tramo es corto, el perfil es triangular y no se alcanza
la velocidad máxima. En ambos casos la posición y la velocidad son continuas,
evitando escalones en la referencia. En la @fig:perfiles-waypoint se muestran
los perfiles cinemáticos de ambas casuísticas.

#figure(
  image("../assets/diagramas/FIG-010.pdf", width: 90%),
  caption: [Perfiles cinemáticos generados en las transiciones entre waypoints. A la izquierda se ilustra el perfil trapezoidal (para tramos largos) y a la derecha el perfil triangular (para tramos cortos, donde no se alcanza la velocidad de consigna). Todas las magnitudes representadas son escalares sobre el eje de avance del tramo. Fuente: elaboración propia.],
) <fig:perfiles-waypoint>

#figure(
  kind: raw,
  supplement: [Listing],
  caption: [Estructura simplificada de un escenario YAML.],
)[
```yaml
name: "Waypoint Clean"
seed: 42
vehicle: {mass_kg: 1.0, rotors: [...]}
initial_state: {position_W_m: [0, 0, 0], velocity_W_m_s: [0, 0, 0]}
trajectory:
  type: "waypoint"
  waypoints: [[0, 0, 0], [0, 0, 2], [2, 0, 2]]
  max_speed_m_s: 0.6
  max_acceleration_m_s2: 0.5
controller: {type: "classic"}
perturbations: {constant_wind_W_m_s: [0, 0, 0], pos_std_m: 0.0}
timing: {physics_dt_s: 0.01, control_dt_s: 0.02, telemetry_dt_s: 0.1}
termination: {max_duration_s: 40.0, z_min_m: -0.1}
```
] <lst:yaml-escenario>

En cada fichero YAML, como se muestra en el @lst:yaml-escenario, se fija
el vehículo, el estado inicial, la trayectoria, el controlador, las
perturbaciones, la semilla, los periodos de ejecución y las condiciones de
terminación. Por convención, el estado inicial se iguala a la referencia de la
trayectoria en $t = 0$, con actitud nivelada y empuje inicial de situación
estacionaria. Así se evalúa el seguimiento de la trayectoria y no la recuperación
desde una caída inicial provocada por arrancar con los rotores apagados.

La especificación de la cantidad y características de las trayectorias de
cada familia usadas para entrenamiento, validación y prueba (_train_, _validation_, _test_)
se desarrolla en el #link(<subsubsec:diseno-dataset-clasico>)[epígrafe de diseño del conjunto de datos clásico]. Adicionalmente, el simulador permite composiciones secuenciales
de trayectorias de las familias descritas, así como lemniscatas. Estas variantes se desarrollan posteriormente dentro del contexto de evaluación OOD, distinguiendo entre
#link(<subsubsec:variaciones-composiciones-ood>)[variaciones y composiciones de familias conocidas] y
#link(<subsubsec:trayectorias-nuevas-ood>)[trayectorias completamente nuevas].

#figure(
  kind: image,
  supplement: [Figura],
  fig-003(),
  caption: [Secuencia de ejecución temporal multirate y dependencias de datos. Se diferencian las tres bandas de frecuencia asociadas a la integración física (100 Hz), el ciclo digital de control (50 Hz) y el registro periódico de variables (10 Hz). Fuente: elaboración propia.],
) <fig:arquitectura-multirate>

#heading(level: 3, numbering: none, outlined: false)[Flujo multirate de simulación]

El simulador trabaja con un flujo _multirate_, es decir, con varios periodos de
actualización dentro de una misma ejecución, como se puede observar en la
@fig:arquitectura-multirate. La física se integra cada #qty[0.01][s],
el controlador calcula un nuevo comando cada #qty[0.02][s] y la telemetría se
guarda cada #qty[0.1][s]. Cabe destacar que, al igual que el resto de parámetros,
estas frecuencias son configurables en el YAML del episodio. En cada instante
se obtiene la referencia, se forma la observación y, cuando corresponde,
se calcula un comando nuevo. El mixer y los actuadores producen la fuerza y el
momento aplicados a partir del último comando disponible, RK4 avanza el estado y
la telemetría registra las variables.

Entre dos ciclos de control se aplica un bloqueador de orden 0, de manera que
el último comando solicitado por el controlador se mantiene constante hasta la
siguiente actualización. Esto trata de aproximar un sistema real, donde la física
es continua y los sensores, controladores y actuadores operan a frecuencias finitas.

#heading(level: 3, numbering: none, outlined: false)[Telemetría]

Cada toma de telemetría contiene el tiempo de simulación, el estado, la
observación que recibe el controlador, la referencia, el comando de control,
el comando de cada rotor y la actuación aplicada. En los rotores se cuenta con
el empuje y la velocidad tanto objetivo como aplicado, par de reacción y
revoluciones por minuto. También se incluye el motivo de finalización de la
simulación en la última toma.

Esta estructura permite el estudio posterior del error de seguimiento, la
diferencia entre estado y observación, estado del mixer, saturación de actuadores
y el efecto del retardo y _lag_ del rotor. Adicionalmente se cuenta con un resumen de
valores estadísticos así como los datos de configuración de la simulación.

#heading(level: 3, numbering: none, outlined: false)[Elección del entorno de implementación]

La implementación se ha realizado en Python ya que ofrece un equilibrio adecuado
entre capacidades, facilidad de uso y disponibilidad. Es un lenguaje de programación
abierto, sin coste de licencia, con una amplia cantidad de programadores y numerosas
librerías científicas. Se cuenta con PyTorch, una librería de altas capacidades y
flexibilidad para las labores de entrenamiento y trabajo con redes neuronales.
Asimismo, Python permite trabajar de forma natural con archivos externos usados
en el desarrollo, como CSV, YAML, JSON, Markdown y LaTeX.

La gestión del entorno se realiza con `uv`, de manera que las dependencias de
paquetes y comandos de reproducción quedan definidos de forma clara y sencilla para
que otros usuarios puedan usarlo. El trabajo en su conjunto ha sido desarrollado de
forma abierta en un repositorio de GitHub, lo que facilita la inspección de código,
trazabilidad de cambios y reutilización del material#footnote[#link("https://github.com/ChristianGonper/modelado-control-dron-v2")]
@pytorchDocs @uvDocs @githubDocs.

No obstante, no se afirma que Python sea la mejor opción para todas las fases del trabajo.
Una implementación en C o C++ contaría con unos requisitos de rendimiento menores y sería
ideal para una plataforma embarcada o para ejecución en tiempo real, si bien aumentaría la
complejidad del desarrollo, especialmente con las redes neuronales. Dado que el objetivo
central es comparar estrategias de control en un entorno de simulación asíncrono, Python
resulta suficiente y adecuado para el desarrollo.
