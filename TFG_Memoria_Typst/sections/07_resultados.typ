#import "../template/ule-tfg.typ": ule-table
#import "../template/notation.typ": *

== Cobertura y validez de la ejecución <subsec:resultados-cobertura>

La comparativa usada para contrastar las hipótesis se apoya en una ejecución
cerrada, reproducible y trazable. Antes de realizar interpretaciones, se expone
el tamaño de la serie de evaluación; por ello la @tab:cobertura-ejecucion
resume escenarios, controladores, ejecuciones y porcentaje de casos que completan
la simulación sin sobrepasar las limitaciones establecidas. Por último, los comandos
de generación y visualización se recogen en el #link(<anejo:comandos>)[Anejo 1] y la estructura
de código que produce estos artefactos se sintetiza en el #link(<anejo:codigo>)[Anejo 2].

#figure(
  {
    set text(size: 9.2pt)
    ule-table(
      columns: (1fr, auto, auto, auto, auto, auto),
      align: (left, right, right, right, right, right),
      inset: 5.5pt,
      [*Split*], [*Escenarios*], [*Controladores*], [*Ejecuciones*], [*Completadas [%]*], [*Límites [%]*],
      [`test`], [23], [8], [184], [99.5], [99.5],
      [`ood`], [10], [8], [80], [66.3], [76.3],
    )
  },
  caption: [Cobertura de la ejecución comparativa.],
) <tab:cobertura-ejecucion>

Los ocho controladores de la tabla corresponden a cuatro PD de las familias
(`hold`, `circle`, `lissajous` y `waypoint`), tres
redes neuronales (MLP, GRU y LSTM) y una referencia PD representativa, para
la cual se toma el PD nativo en condiciones nominales y el que ha sido asignado
para cada escenario OOD.

En la tabla se observa una clara diferencia entre las condiciones ID y OOD. En esta
última aparecen una mayor cantidad de fallos en la trayectoria y superación de los
límites de actuación.

== Referencia clásica y transferencia entre familias <subsec:resultados-referencia-clasica>

Antes de valorar las redes se ha de medir la transferencia de los PD especializados
a familias distintas. Esta fase es de elevada importancia ya que el objetivo de las
redes neuronales reside en competir contra esta transferencia.

La @fig:res-pid-transfer-matrix muestra una especialización parcial.
El PD de `hold` es el que peor transfiere al resto de familias, y la propia
familia `hold` obtiene mejor RMSE con otros PD que con su controlador especializado.
Este resultado sugiere que la sintonización de `hold`, al menos con el criterio
aplicado en esta ejecución, no logra el mejor resultado de esta familia.

#figure(
  image("../assets/resultados/res_pid_transfer_matrix.pdf", width: 72%),
  caption: [Transferencia cruzada de los controladores PD en el conjunto de `test`. Las filas indican la familia usada para la sintonización y las columnas la familia evaluada. La diagonal marca el uso del controlador especializado en su familia. Fuente: evaluación propia.],
) <fig:res-pid-transfer-matrix>

En `circle`, el PD especializado ofrece un error bajo y también transfiere de
forma razonable a `waypoint`, coherente con que ambas referencias exigen
seguimiento continuo y regular, aunque con geometría distinta. El PD de
`lissajous` presenta el mejor RMSE en su familia y también funciona muy
bien en `hold` y `waypoint`, pero no reproduce el mismo margen en
`circle`. Por último, el PD de `waypoint` no transfiere con la
misma calidad a `circle` ni a `lissajous`, donde el seguimiento
curvo y sostenido exige una respuesta distinta a la de tramos esencialmente rectos.

== Aprendizaje neuronal en condiciones conocidas <subsec:resultados-neuronal-id>

La evaluación supervisada no mide seguimiento de trayectorias, sino fidelidad a
la fuerza deseada calculada por los PD especializados. Así, la
@tab:fidelidad-supervisada se introduce en primera instancia para poder responder
a dos preguntas: por un lado, cómo de bien imita cada red la señal de entrenamiento y,
por otro, qué ocurre posteriormente al realimentarse a la dinámica.

#figure(
  {
    set text(size: 9.5pt)
    ule-table(
      columns: (1.1fr, 1fr, 1.2fr, 1.3fr, 1.2fr),
      align: (left, center, center, center, center),
      [*Arquitectura*], [*MSE norm.*], [*RMSE fuerza [N]*], [*Clip supervisado [%]*], [*Clip cerrado [%]*],
      [MLP], [0.0185], [0.083], [0.057], [0.062],
      [GRU], [0.0102], [0.053], [0.000], [0.000],
      [LSTM], [0.0111], [0.055], [0.000], [0.000],
    )
  },
  caption: [Fidelidad supervisada de fuerza y recorte de inclinación asociado. Los porcentajes de recorte corresponden a la activación del límite de inclinación antes de aplicar la fuerza en el lazo interno.],
) <tab:fidelidad-supervisada>

GRU y LSTM imitan mejor la fuerza del PD especializado. Sin embargo, esa ventaja
no se traslada de forma directa al seguimiento de posición. La
@fig:res-id-rmse-family muestra que MLP obtiene menor RMSE en
`circle` y `lissajous`, mientras que LSTM queda por detrás pese a
su mejor fidelidad de fuerza. En `hold` todas las redes se mantienen en
errores bajos, y en `waypoint` ninguna supera con claridad al PD
representativo.

El contraste entre la @tab:fidelidad-supervisada y la
@fig:res-id-rmse-family muestra que una red puede aproximar mejor la
fuerza del PD especializado en las muestras y, aun así, no ser la mejor al cerrar el
bucle.

#figure(
  image("../assets/resultados/res_id_rmse_family.pdf", width: 92%),
  caption: [RMSE medio en condiciones conocidas para el PD representativo y las tres arquitecturas neuronales. Se muestra únicamente el seguimiento, por ser la métrica principal en esta comparación.],
) <fig:res-id-rmse-family>

== Generalización fuera de distribución <subsec:resultados-transferencia-ood>

La evaluación OOD es la parte más exigente de la comparativa ya que somete a
los controladores a geometrías, velocidades y combinaciones de perturbaciones no
presentes de forma directa en el conjunto de entrenamiento. En esta serie, el
PD representativo se toma del PD especializado más cercano al escenario:
`lissajous` para `lemniscate`, `composite` y
`lissajous`, y `waypoint` para las hélices.

#figure(
  image("../assets/resultados/res_ood_rmse_family.pdf", width: 92%),
  caption: [RMSE medio fuera de distribución por familia de escenario.],
) <fig:res-ood-rmse-family>

La @fig:res-ood-rmse-family agrega primero por familia OOD para
identificar tendencias generales. Muestra que el PD representativo conserva
un comportamiento competitivo en varios grupos OOD. También confirma que LSTM
vuelve a ser la arquitectura con mayor error medio en las familias más
exigentes. GRU obtiene mejor resultado que MLP en las familias completamente
nuevas de `lemniscate` y `composite`, mientras que MLP se mantiene
especialmente competitivo en las variantes OOD más próximas a familias conocidas,
como `lissajous` y `waypoint`.

Esa agregación de alto nivel puede ocultar una gran variabilidad. Por ello la
@fig:res-ood-scenario-matrix desciende al nivel de escenario y muestra
qué combinaciones concretas de controlador y trayectoria concentran el error.

El desglose por escenario de la @fig:res-ood-scenario-matrix matiza las
medias de la @fig:res-ood-rmse-family. La mayoría de escenarios mantiene
errores reducidos, pero los casos que combinan lemniscatas, transiciones
compuestas o exigencia dinámica elevada concentran los fallos. En particular,
MLP aumenta mucho el error en escenarios compuestos con lemniscata, mientras
que LSTM se degrada de forma clara en trayectorias rápidas o con cambios
geométricos pronunciados. El patrón sugiere que la memoria temporal no aporta
una ventaja uniforme y puede introducir sensibilidad adicional cuando el estado
visitado se aleja de la distribución de entrenamiento.

El siguiente paso es distinguir entre error y fallo en la simulación. La
@fig:res-ood-termination-summary agrupa las causas de finalización para
analizar si la degradación procede de actitud, saturación, tiempo máximo u otras
condiciones.

#figure(
  image("../assets/resultados/res_ood_scenario_matrix.pdf", width: 100%),
  caption: [Desglose OOD por escenario y controlador para las cuatro referencias principales. El número de cada celda es el RMSE en metros; el asterisco indica que la ejecución no se completó aunque el episodio se conserva en la agregación.],
) <fig:res-ood-scenario-matrix>

#figure(
  image("../assets/resultados/res_ood_termination_summary.pdf", width: 76%),
  caption: [Tipos de terminación en la serie OOD para los controladores principales.],
) <fig:res-ood-termination-summary>

El PD representativo acumula fallos de actitud en varios escenarios OOD, mientras
que las redes concentran sus fallos en saturación. Además, la cantidad de errores
es mayor en la implementación clásica, lo cual es relevante para emitir una conclusión.

== Caso representativo de arquitectura <subsec:resultados-caso-representativo>

La @fig:res-trajectory-lemniscate-mlp-lstm ilustra un caso concreto en
el que dos arquitecturas con la misma interfaz producen comportamientos muy
distintos. MLP presenta un error inicial mayor, pero estabiliza el seguimiento y completa
la geometría de forma razonable. LSTM, por el contrario, se separa de la
referencia durante toda la simulación. Este resultado refuerza la necesidad de evaluar
el comportamiento trayectoria por trayectoria y por ello se presenta en el
#link(<anejo:telemetria>)[Anejo 3] un conjunto de representaciones de geometrías así como
información de telemetría.

#figure(
  image("../assets/resultados/res_trajectory_lemniscate_mlp_lstm.pdf", width: 95%),
  caption: [Escenario OOD `lemniscate_fast_center_yaw`: comparación visual entre MLP y LSTM. El panel superior muestra el plano horizontal y el inferior el error de posición a lo largo del episodio.],
) <fig:res-trajectory-lemniscate-mlp-lstm>

== Actuación, protecciones y límites compartidos <subsec:resultados-protecciones>

Los resultados observados no dependen únicamente de la red. El lazo interno clásico,
el mixer, la saturación de actuadores y los recortes de fuerza limitan las
órdenes que finalmente llegan al vehículo. En la
@fig:res-protections-ood, la degradación del mixer mide el porcentaje
de tiempo en que se ha de intervenir sobre el colectivo para respetar
límites de actuación y los porcentajes de _clipping_ indican cuánto se recortan las
fuerzas antes de pasar al lazo interno.

#figure(
  image("../assets/resultados/res_protections_ood.pdf", width: 90%),
  caption: [Activación media de protecciones y límites de actuación en OOD. La figura separa error de seguimiento, demanda de control y restricciones compartidas por la arquitectura de control.],
) <fig:res-protections-ood>

MLP es la única de las tres redes que activa _clipping_ de fuerza e inclinación de
forma apreciable en OOD. Este comportamiento es coherente con una arquitectura
sin estado que responde a errores instantáneos con demandas más agresivas. GRU
y LSTM, al incorporar historia temporal, no activan esos recortes en la misma
medida, ya que observan la tendencia reciente.
