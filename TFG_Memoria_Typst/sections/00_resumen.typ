#import "../template/ule-tfg.typ": tfg-meta, show-chrome
#import "../template/palette.typ": ink

#pagebreak(weak: true)
#show-chrome.update(false)

#{
  set par(first-line-indent: 0pt, leading: 0.62em)
  set text(size: 9.5pt)

  table(
    columns: (1fr, 1fr),
    stroke: 0.7pt + ink,
    inset: 6pt,
    table.cell(colspan: 2, align: center)[
      #v(4pt)
      #text(size: 11.5pt, weight: "bold")[UNIVERSIDAD DE LEÓN] \
      *#tfg-meta.escuela-l1* \
      *#tfg-meta.escuela-l2* \
      *#upper(tfg-meta.grado)* \
      *Trabajo de Fin de Grado*
      #v(4pt)
    ],
    table.cell(colspan: 2)[*ESTUDIANTE:* #tfg-meta.autor],
    table.cell(colspan: 2)[
      #grid(
        columns: (auto, 1fr),
        column-gutter: 6pt,
        [*TUTORES:*],
        [#tfg-meta.tutores.at(0) \ #tfg-meta.tutores.at(1)],
      )
    ],
    table.cell(colspan: 2)[*TÍTULO:* #tfg-meta.titulo],
    table.cell(colspan: 2)[*TITLE:* #tfg-meta.titulo-en],
    table.cell(colspan: 2)[*CONVOCATORIA:* #tfg-meta.convocatoria],
    table.cell(colspan: 2)[
      *RESUMEN:* \
      Este trabajo estudia si un controlador neuronal entrenado por imitación puede sustituir a un conjunto de controladores proporcional--derivativos (PD) especializados en el seguimiento de trayectorias de un cuadricóptero simulado. Para ello se desarrolla un entorno reproducible de simulación que modela la dinámica de cuerpo rígido en sistemas de referencia ENU/FRD, la actitud mediante cuaterniones, actuadores con saturación y retardo, perturbaciones y frecuencias diferenciadas de física, control y telemetría. Sobre este entorno se implementa una arquitectura en cascada con un lazo externo que genera la fuerza deseada y un lazo interno clásico que conserva la estabilización de actitud y la asignación a rotores. Primero se sintonizan controladores PD especializados para familias de trayectorias `hold`, círculo, Lissajous y `waypoint`; después se usan como expertos para generar datos de imitación. Se entrenan y comparan tres arquitecturas, MLP, GRU y LSTM, con las mismas entradas, objetivos y procedimiento. La evaluación distingue fidelidad supervisada, seguimiento en bucle cerrado dentro de distribución, transferencia clásica entre familias y escenarios fuera de distribución con variaciones, composiciones, y trayectorias nuevas. Los resultados muestran que la imitación neuronal es viable y puede sustituir a varios PD especializados en condiciones conocidas y en algunas variaciones no vistas. Sin embargo, no se observa una superioridad global de las redes. GRU y LSTM aproximan mejor la fuerza en evaluación supervisada, pero esa ventaja no se traduce de forma sistemática en menor RMSE de posición; MLP resulta competitivo en varias familias y LSTM se degrada en trayectorias geométrica o dinámicamente exigentes. El estudio concluye que la calidad del seguimiento depende de la arquitectura, de la distribución de entrenamiento, de los límites de actuación y del lazo clásico compartido, por lo que la generalización requiere un mayor nivel de evaluaciones.
    ],
  )

  pagebreak()

  table(
    columns: (1fr, 1fr),
    stroke: 0.7pt + ink,
    inset: 6pt,
    table.cell(colspan: 2)[
      *ABSTRACT:* \
      This work studies whether an imitation-trained neural controller can replace a set of specialized proportional--derivative (PD) controllers for trajectory tracking of a simulated quadrotor. For this purpose, a reproducible simulation environment is developed that models rigid-body dynamics in ENU/FRD reference frames, attitude using quaternions, actuators with saturation and lag, disturbances, and differentiated frequencies for physics, control, and telemetry. On this environment, a cascaded architecture is implemented with an outer loop that generates the desired force and a classical inner loop that preserves attitude stabilization and rotor allocation. First, specialized PD controllers are tuned for the `hold`, circle, Lissajous, and `waypoint` trajectory families; they are then used as experts to generate imitation data. Three architectures, MLP, GRU, and LSTM, are trained and compared with the same inputs, targets, and procedure. The evaluation distinguishes supervised fidelity, in-distribution closed-loop tracking, classical transfer between families, and out-of-distribution scenarios with variations, compositions, and new trajectories. The results show that neural imitation is feasible and can replace several specialized PD controllers in known conditions and in some unseen variations. However, no global superiority of the networks is observed. GRU and LSTM approximate the force better in supervised evaluation, but this advantage does not systematically translate into lower position RMSE; MLP is competitive in several families, and LSTM degrades in geometrically or dynamically demanding trajectories. The study concludes that tracking quality depends on the architecture, the training distribution, the actuation limits, and the shared classical loop, which is why generalization requires a higher level of evaluations.
    ],
    table.cell(colspan: 2)[
      *Palabras clave:* cuadricóptero, simulación 6DOF, control PD, aprendizaje por imitación, redes neuronales.
    ],
    [
      *Firma del estudiante:* \
      #v(1.4cm)
      // Si añades assets/firma.jpg localmente, descomenta la línea siguiente:
      // #align(center)[#image("../assets/firma.jpg", height: 1.25cm)]
    ],
    [
      *V.º B.º Tutor/es:* \
      #v(1.4cm)
    ],
  )
}
