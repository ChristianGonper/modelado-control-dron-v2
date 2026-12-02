#import "../template/ule-tfg.typ": ule-table

// Auxiliar para subfiguras limpias en rejilla (2 columnas o 2x2)
#let subfig(path, label, caption) = {
  align(center)[
    #image(path, width: 100%)
    #v(-4pt)
    #text(size: 9pt)[(#label) #caption]
  ]
}

Las figuras de este anejo tienen como objetivo mostrar la evidencia visual
tras una simulación y dar contexto a las métricas agregadas visibles en el
capítulo de resultados. Las telemetrías usadas en este anejo proceden del
dataset clásico `data/classic_dataset/v1/results`. Por tanto, corresponden
a los PD especializados con parámetros fijados que alimentan las fases de
entrenamiento, validación y prueba. Al final se añade un ejemplo de
`results_transfer` para ilustrar la transferencia cruzada de esos mismos PD.

#heading(level: 3, numbering: none, outlined: false)[Atlas de trayectorias]

Antes de entrar en señales temporales, la @fig:atlas-trayectorias-id,
la @fig:atlas-trayectorias-ood y la
@fig:atlas-trayectoria-helix-3d sitúan visualmente la variedad de
referencias. Las dos primeras figuras resumen familias ID y trayectorias
OOD, mientras que la tercera separa una hélice para que se
aprecie su componente tridimensional.

#figure(
  image("../assets/resultados/atlas_trayectorias_id.pdf", width: 100%),
  caption: [Muestra visual de familias conocidas: `hold`, `circle`, `lissajous` y `waypoint`. Fuente: elaboración propia.],
) <fig:atlas-trayectorias-id>

#figure(
  image("../assets/resultados/atlas_trayectorias_ood.pdf", width: 100%),
  caption: [Muestra visual de trayectorias fuera de distribución: `lemniscate`, `lissajous` 3D, composición y hélice. Fuente: elaboración propia.],
) <fig:atlas-trayectorias-ood>

#figure(
  image("../assets/resultados/atlas_trayectoria_helix_3d.pdf", width: 78%),
  caption: [Vista tridimensional de una hélice OOD representativa. Fuente: elaboración propia.],
) <fig:atlas-trayectoria-helix-3d>

#heading(level: 3, numbering: none, outlined: false)[Episodios seleccionados]

La @tab:casos-telemetria-anejo resume los episodios incluidos en las
figuras siguientes. Se han escogido casos de `test` del dataset clásico
para cubrir familias, perturbaciones y modos de finalización distintos. La
selección busca mostrar qué se revisa de una ejecución más allá del RMSE.

#figure(
  {
    set text(size: 9pt)
    ule-table(
      columns: (24%, 22%, 1fr),
      inset: 5pt,
      [*Caso*], [*Procedencia*], [*Motivo de inclusión*],
      [`hold_g05_P5`], [`test`, PD `hold`], [Estacionario con perturbación combinada; permite ver equilibrio, corrección frente a viento y ruido, y empuje próximo al peso.],
      [`circle_g04_P5`], [`test`, PD `circle`], [Seguimiento curvo con perturbación combinada y trayectoria de duración fija.],
      [`circle_g07_P2`], [`test`, PD `circle`], [Caso de círculo con viento este, útil para observar error transitorio y actitud sostenida.],
      [`lissajous_g07_P5`], [`test`, PD `lissajous`], [Trayectoria periódica multieje con perturbación combinada.],
      [`waypoint_g03_P5`], [`test`, PD `waypoint`], [Trayectoria finita con tramos, cambios de dirección y terminación por trayectoria completada.],
    )
  },
  caption: [Casos del dataset clásico usados para las figuras de telemetría.],
) <tab:casos-telemetria-anejo>

#heading(level: 3, numbering: none, outlined: false)[Lectura geométrica]

La @fig:sim-telemetry-geometry-a y la
@fig:sim-telemetry-geometry-b comparan referencia y estado en el plano
horizontal. La primera muestra el contraste entre una referencia estacionaria y
una curva periódica; la segunda enfrenta seguimiento circular sostenido y una
trayectoria por puntos, donde aparecen tramos rectos y cambios de dirección.

#figure(
  grid(
    columns: (1fr, 1fr),
    column-gutter: 10pt,
    subfig("../assets/resultados/classic_hold_combined/trajectory_xy.pdf", "a", [`hold_g05_P5`.]),
    subfig("../assets/resultados/classic_lissajous_combined/trajectory_xy.pdf", "b", [`lissajous_g07_P5`.]),
  ),
  caption: [Seguimiento geométrico de dos PD especializados del dataset clásico: caso estacionario perturbado y trayectoria Lissajous multieje. Fuente: elaboración propia.],
) <fig:sim-telemetry-geometry-a>

#figure(
  grid(
    columns: (1fr, 1fr),
    column-gutter: 10pt,
    subfig("../assets/resultados/classic_circle_combined/trajectory_xy.pdf", "a", [`circle_g04_P5`.]),
    subfig("../assets/resultados/classic_waypoint_combined/trajectory_xy.pdf", "b", [`waypoint_g03_P5`.]),
  ),
  caption: [Seguimiento geométrico en una referencia circular perturbada y en una trayectoria por waypoints del _split_ de prueba. Fuente: elaboración propia.],
) <fig:sim-telemetry-geometry-b>

#heading(level: 3, numbering: none, outlined: false)[Error y actitud]

Para interpretar una simulación no basta con ver la trayectoria. La
@fig:sim-telemetry-error-attitude combina error de seguimiento y
actitud en dos episodios del dataset clásico: un círculo con viento este y una
Lissajous con perturbación combinada. Así se relacionan errores transitorios con
la inclinación que el lazo interno debe estabilizar.

#figure(
  grid(
    columns: (1fr, 1fr),
    column-gutter: 10pt,
    row-gutter: 10pt,
    subfig("../assets/resultados/classic_circle_wind/tracking_error.pdf", "a", [Error en `circle_g07_P2`.]),
    subfig("../assets/resultados/classic_circle_wind/attitude_time.pdf", "b", [Actitud en `circle_g07_P2`.]),
    subfig("../assets/resultados/classic_lissajous_combined/tracking_error.pdf", "c", [Error en `lissajous_g07_P5`.]),
    subfig("../assets/resultados/classic_lissajous_combined/attitude_time.pdf", "d", [Actitud en `lissajous_g07_P5`.]),
  ),
  caption: [Relación visual entre error de seguimiento y actitud en dos casos del dataset clásico con perturbaciones. Fuente: elaboración propia.],
) <fig:sim-telemetry-error-attitude>

#heading(level: 3, numbering: none, outlined: false)[Series temporales por eje]

La lectura por ejes de la @fig:sim-telemetry-position-time resulta
útil cuando la geometría en planta no muestra toda la exigencia de la ejecución. En
Lissajous se aprecia la variación simultánea de altura, mientras que en waypoint
se distinguen tramos de avance y mesetas asociadas a la llegada a cada punto.

#figure(
  grid(
    columns: (1fr, 1fr),
    column-gutter: 10pt,
    subfig("../assets/resultados/classic_lissajous_combined/position_time.pdf", "a", [Posición por eje en `lissajous_g07_P5`.]),
    subfig("../assets/resultados/classic_waypoint_combined/position_time.pdf", "b", [Posición por eje en `waypoint_g03_P5`.]),
  ),
  caption: [Evolución temporal de la posición frente a la referencia en dos familias con lectura geométrica diferente. Fuente: elaboración propia.],
) <fig:sim-telemetry-position-time>

#heading(level: 3, numbering: none, outlined: false)[Actuación]

La @fig:sim-telemetry-actuation muestra telemetría de actuación en tres
casos del dataset clásico. El caso `hold` permite reconocer el
nivel de empuje alrededor del peso del vehículo, el círculo con viento exige
correcciones sostenidas, y la trayectoria Lissajous combinada muestra cómo se
reparten empuje, momentos y velocidades de rotor en una referencia multieje.

#figure(
  grid(
    columns: (1fr, 1fr),
    column-gutter: 10pt,
    row-gutter: 10pt,
    subfig("../assets/resultados/classic_hold_combined/control_effort.pdf", "a", [Esfuerzo de control en `hold_g05_P5`.]),
    subfig("../assets/resultados/classic_circle_wind/control_effort.pdf", "b", [Esfuerzo de control en `circle_g07_P2`.]),
    subfig("../assets/resultados/classic_lissajous_combined/control_effort.pdf", "c", [Esfuerzo de control en `lissajous_g07_P5`.]),
    subfig("../assets/resultados/classic_lissajous_combined/rotor_speeds.pdf", "d", [Velocidad de rotores en `lissajous_g07_P5`.]),
  ),
  caption: [Señales de actuación inspeccionadas tras la simulación cerrada con PD experto nativo. Fuente: elaboración propia.],
) <fig:sim-telemetry-actuation>

Finalmente, la @fig:sim-telemetry-rates completa la lectura de
actuación con velocidades angulares en FRD. Estos datos permiten detectar
si una ejecución aparentemente aceptable en posición se apoya en oscilaciones de
actitud o en demandas rápidas del lazo interno.

#figure(
  grid(
    columns: (1fr, 1fr),
    column-gutter: 10pt,
    subfig("../assets/resultados/classic_circle_wind/angular_velocity_time.pdf", "a", [Velocidades angulares en `circle_g07_P2`.]),
    subfig("../assets/resultados/classic_waypoint_combined/angular_velocity_time.pdf", "b", [Velocidades angulares en `waypoint_g03_P5`.]),
  ),
  caption: [Velocidades angulares del vehículo en cuerpo para dos escenarios de seguimiento del dataset clásico. Fuente: elaboración propia.],
) <fig:sim-telemetry-rates>

#heading(level: 3, numbering: none, outlined: false)[Ejemplo de transferencia cruzada]

El dataset `results_transfer` permite ejecutar un mismo escenario con
PD de otras familias sin reajustar sus ganancias. La
@fig:sim-telemetry-transfer muestra el escenario
`circle_g04_P5` con su PD nativo de círculo y con el PD de Lissajous.
El objetivo es ilustrar lo que ocurre y cómo Lissajous falla al comienzo.

#figure(
  grid(
    columns: (1fr, 1fr),
    column-gutter: 10pt,
    row-gutter: 10pt,
    subfig("../assets/resultados/transfer_circle_native/tracking_error.pdf", "a", [Error con PD nativo de `circle`.]),
    subfig("../assets/resultados/transfer_circle_lissajous/tracking_error.pdf", "b", [Error con PD transferido de `lissajous`.]),
    subfig("../assets/resultados/transfer_circle_native/attitude_time.pdf", "c", [Actitud con PD nativo.]),
    subfig("../assets/resultados/transfer_circle_lissajous/attitude_time.pdf", "d", [Actitud con PD transferido.]),
  ),
  caption: [Inspección visual de una transferencia cruzada en el escenario `circle_g04_P5`: comparación entre el PD nativo y un PD de otra familia. Fuente: elaboración propia.],
) <fig:sim-telemetry-transfer>
