// ============================================================================
// Presentación TFG (Typst + Touying) — Defensa Grado en Ingeniería Aeroespacial
// Reutiliza palette.typ, notation.typ, figuras CeTZ/Fletcher y gráficas Python
// ============================================================================
#import "@preview/cetz:0.4.2"
#import "template/aero-theme.typ": *
#import "template/palette.typ": *
#import "template/notation.typ": *

#import "figures/fig_001.typ": fig-001
#import "figures/fig_003.typ": fig-003
#import "figures/fig_004.typ": fig-004
#import "figures/fig_005.typ": fig-005
#import "figures/fig_006.typ": fig-006
#import "figures/fig_012.typ": fig-012
#import "figures/fig_013.typ": fig-013

#show: aero-theme.with(
  aspect-ratio: "16-9",
  short-title: "Control híbrido en cascada de un cuadricóptero",
)

// ============================================================================
// 1. PORTADA (DARK AEROSPACE EXECUTIVE)
// ============================================================================
#dark-slide[
  #grid(
    columns: (1fr, auto),
    align: (left + horizon, right + horizon),
    box(fill: white, radius: 6pt, inset: (x: 10pt, y: 5pt))[
      #image("assets/branding/ule-transparent.png", height: 1.05cm)
    ],
    image("assets/branding/escudo-ingenierias.png", height: 1.45cm),
  )

  #v(1.1cm)
  #text(size: 11pt, weight: "bold", fill: sky, tracking: 1.5pt)[TRABAJO DE FIN DE GRADO • GRADO EN INGENIERÍA AEROESPACIAL]
  #v(0.35cm)
  #text(size: 31pt, weight: "bold", fill: white)[Control híbrido en cascada de un cuadricóptero]
  #v(0.25cm)
  #text(size: 17pt, fill: rgb("#cbd5e1"))[Sustitución neuronal de controladores especializados del lazo externo]

  #v(0.75cm)
  #box(
    fill: navy-mid,
    stroke: 0.9pt + sky.darken(25%),
    radius: 20pt,
    inset: (x: 14pt, y: 6pt),
  )[
    #set text(size: 11.5pt, weight: "semibold")
    #text(fill: rgb("#7dd3fc"))[PD especializados]
    #h(10pt) #text(fill: sky)[→] #h(10pt)
    #text(fill: rgb("#c4b5fd"))[Controlador neuronal único]
    #h(10pt) #text(fill: muted)[|] #h(10pt)
    #text(fill: rgb("#5eead4"))[Lazo interno clásico compartido]
  ]

  #v(1fr)
  #line(length: 100%, stroke: 0.6pt + rgb("#334155"))
  #v(0.35cm)
  #grid(
    columns: (1fr, 1.4fr, auto),
    column-gutter: 16pt,
    [
      #text(size: 9.5pt, fill: rgb("#94a3b8"))[AUTOR] \
      #text(size: 12.5pt, weight: "bold", fill: white)[Christian González Pérez]
    ],
    [
      #text(size: 9.5pt, fill: rgb("#94a3b8"))[TUTORES] \
      #text(size: 12pt, fill: rgb("#e2e8f0"))[José Ramón Rodríguez Ossorio • Guzmán González Mateos]
    ],
    align(right)[
      #text(size: 9.5pt, fill: rgb("#94a3b8"))[CONVOCATORIA] \
      #text(size: 12pt, weight: "semibold", fill: sky)[Junio, 2026]
    ],
  )
]

// ============================================================================
// 2. UNA PREGUNTA, CUATRO PASOS
// ============================================================================
#aero-slide(title: [Una pregunta, cuatro pasos], subtitle: [¿Puede un único controlador neuronal sustituir a un banco de PD especializados?])[
  #v(0.7cm)
  #let step-card(num, title, desc, tint, bg) = {
    box(
      width: 100%,
      height: 5.8cm,
      fill: bg,
      stroke: 1.1pt + tint,
      radius: 8pt,
      inset: 14pt,
    )[
      #text(size: 24pt, weight: "bold", fill: tint.lighten(25%))[#num]
      #v(0.35cm)
      #text(size: 15pt, weight: "bold", fill: navy)[#title]
      #v(0.25cm)
      #text(size: 11pt, fill: text-body)[#desc]
    ]
  }

  #grid(
    columns: (1fr, auto, 1fr, auto, 1fr, auto, 1fr),
    column-gutter: 8pt,
    align: horizon,
    step-card("01", "Problema", [Un único PD impone compromisos; especializar multiplica ajustes y conmutaciones.], ctrl-pd, ctrl-pd-bg),
    text(size: 20pt, weight: "bold", fill: muted)[→],
    step-card("02", "Sustitución", [Reemplazar solo el lazo externo con una interfaz física interpretable ($#FdW$).], ctrl-nn, ctrl-nn-bg),
    text(size: 20pt, weight: "bold", fill: muted)[→],
    step-card("03", "Experimento", [Mismo simulador 6DOF, mismo lazo interno, perturbaciones y límites.], frame-body, frame-body-bg),
    text(size: 20pt, weight: "bold", fill: muted)[→],
    step-card("04", "Resultado", [Evaluación rigurosa en fidelidad supervisada, bucle cerrado ID y OOD.], disturbance, disturbance-bg),
  )

  #bottom-banner(tint: outer-loop, bg: outer-loop-bg)[
    La comparación decisiva no ocurre en validación supervisada: ocurre en *bucle cerrado*.
  ]
]

// ============================================================================
// 3. DE CUATRO ESPECIALISTAS A UN CONTROLADOR COMÚN
// ============================================================================
#aero-slide(title: [De cuatro especialistas a un controlador común], subtitle: [Condensar cuatro ternas de ganancias PD en una única red neuronal])[
  #let gain-card(fam, kp, kd, tint) = {
    box(
      width: 100%,
      fill: white,
      stroke: (top: 3pt + tint, rest: 0.8pt + border),
      radius: 6pt,
      inset: 10pt,
    )[
      #text(size: 13pt, weight: "bold", fill: tint)[#fam]
      #v(4pt)
      #grid(
        columns: (auto, 1fr),
        column-gutter: 6pt,
        row-gutter: 4pt,
        text(size: 9.5pt, weight: "bold", fill: muted)[$K_p$],
        text(font: "Cascadia Mono", size: 9pt, fill: ink)[#kp],
        text(size: 9.5pt, weight: "bold", fill: muted)[$K_d$],
        text(font: "Cascadia Mono", size: 9pt, fill: ink)[#kd],
      )
    ]
  }

  #v(0.15cm)
  #grid(
    columns: (1fr, 1fr, 1fr, 1fr),
    column-gutter: 12pt,
    gain-card("Hold", "4.50 · 4.50 · 11.25", "1.50 · 1.50 · 3.00", ctrl-pd),
    gain-card("Circle", "4.35 · 4.35 · 10.88", "2.87 · 2.87 · 5.74", outer-loop),
    gain-card("Lissajous", "5.65 · 5.65 · 14.11", "3.80 · 3.80 · 7.60", frame-body),
    gain-card("Waypoint", "5.44 · 5.44 · 13.61", "2.40 · 2.40 · 4.80", disturbance),
  )

  // Embudo de convergencia vectorial en CeTZ
  #align(center)[
    #cetz.canvas(length: 1cm, {
      import cetz.draw: *
      let xs = (1.8, 5.4, 9.0, 12.6)
      for x in xs {
        bezier((x, 1.3), (7.2, 0.05), (x, 0.55), (7.2, 0.75), stroke: 1.2pt + ctrl-nn.lighten(25%))
      }
      line((7.2, 0.25), (7.2, -0.15), stroke: 1.6pt + ctrl-nn, mark: (end: "stealth", fill: ctrl-nn, scale: 0.6))
    })
  ]

  // Bloque controlador neuronal unificado
  #box(
    width: 100%,
    fill: ctrl-nn-bg,
    stroke: 1.3pt + ctrl-nn,
    radius: 8pt,
    inset: (x: 18pt, y: 12pt),
  )[
    #grid(
      columns: (1.2fr, 1.8fr),
      column-gutter: 16pt,
      align: horizon,
      [
        #text(size: 14.5pt, weight: "bold", fill: ctrl-nn)[Un controlador — tres memorias]
        #v(4pt)
        #text(size: 10.5pt, fill: text-body)[Observación + referencia *→* fuerza deseada $#FdW$ (ENU)]
      ],
      grid(
        columns: (1fr, 1fr, 1fr),
        column-gutter: 10pt,
        box(width: 100%, fill: white, stroke: 1pt + ctrl-mlp, radius: 5pt, inset: 8pt)[
          #align(center)[*#text(fill: ctrl-mlp)[MLP]* \ #text(size: 9pt, fill: muted)[Instante actual]]
        ],
        box(width: 100%, fill: white, stroke: 1pt + ctrl-gru, radius: 5pt, inset: 8pt)[
          #align(center)[*#text(fill: ctrl-gru)[GRU]* \ #text(size: 9pt, fill: muted)[Ventana 20 pasos]]
        ],
        box(width: 100%, fill: white, stroke: 1pt + ctrl-lstm, radius: 5pt, inset: 8pt)[
          #align(center)[*#text(fill: ctrl-lstm)[LSTM]* \ #text(size: 9pt, fill: muted)[Ventana 20 pasos]]
        ],
      ),
    )
  ]
]

// ============================================================================
// 4. LA ESTRATEGIA EXPERIMENTAL
// ============================================================================
#aero-slide(title: [La estrategia experimental], subtitle: [Misma plataforma 6DOF, mismas perturbaciones y trazabilidad completa])[
  #v(0.1cm)
  #align(center)[#box(width: 96%)[#fig-001()]]
  #v(1fr)
  #grid(
    columns: (1fr, 1fr, 1fr),
    column-gutter: 10pt,
    pill("1. Ajustar expertos PD por familia", tint: ctrl-pd, bg: ctrl-pd-bg),
    pill("2. Generar dataset de fuerza deseada", tint: ctrl-nn, bg: ctrl-nn-bg),
    pill("3. Evaluar en bucle cerrado ID y OOD", tint: frame-body, bg: frame-body-bg),
  )
]

// ============================================================================
// 5. PARA AVANZAR, EL DRON DEBE INCLINARSE
// ============================================================================
#aero-slide(title: [Para avanzar, el dron debe inclinarse], subtitle: [Acoplamiento físico entre traslación (ENU) y actitud (FRD)])[
  #grid(
    columns: (1.55fr, 1fr),
    column-gutter: 16pt,
    align: horizon,
    box(width: 100%, fill: surface, stroke: 0.7pt + border, radius: 6pt, inset: 8pt)[
      #align(center)[#image("assets/diagramas/FIG-015-lateral.svg", width: 98%)]
    ],
    stack(
      dir: ttb,
      spacing: 10pt,
      callout-card("1. Empuje desigual", [Diferencia de empuje entre rotores genera momento de alabeo o cabeceo.], tint: ctrl-pd, bg: ctrl-pd-bg),
      callout-card("2. Empuje inclinado", [La actitud desvía el vector $T$ creando componente horizontal.], tint: disturbance, bg: disturbance-bg),
      callout-card("3. Movimiento lateral", [La traslación horizontal está acoplada a la orientación del cuerpo.], tint: frame-body, bg: frame-body-bg),
    ),
  )

  #bottom-banner(tint: frame-body, bg: frame-body-bg)[
    *Idea física clave:* mover la posición exige controlar continuamente la actitud.
  ]
]

// ============================================================================
// 6. DOS LAZOS, UNA INTERFAZ FÍSICA
// ============================================================================
#aero-slide(title: [Dos lazos, una interfaz física], subtitle: [La fuerza deseada en ENU separa seguimiento traslacional y estabilización])[
  #grid(
    columns: (1fr, auto, 1fr, auto, 1fr, auto, 1fr),
    column-gutter: 6pt,
    align: horizon,
    pill("Lazo externo: pos. + vel.", tint: outer-loop, bg: outer-loop-bg),
    text(weight: "bold", fill: muted)[→],
    pill("Interfaz: fuerza ENU", tint: ctrl-nn, bg: ctrl-nn-bg),
    text(weight: "bold", fill: muted)[→],
    pill("Lazo interno: actitud FRD", tint: frame-body, bg: frame-body-bg),
    text(weight: "bold", fill: muted)[→],
    pill("Mixer + rotores", tint: plant, bg: plant-bg),
  )

  #v(0.25cm)
  #align(center)[#box(width: 99%)[#fig-004()]]

  #v(1fr)
  #align(center)[
    #grid(
      columns: (auto, auto, auto),
      column-gutter: 18pt,
      text(size: 10pt, weight: "bold", fill: frame-body)[● 100 Hz física RK4],
      text(size: 10pt, weight: "bold", fill: outer-loop)[● 50 Hz control ZOH],
      text(size: 10pt, weight: "bold", fill: disturbance)[● 10 Hz telemetría],
    )
  ]
]

// ============================================================================
// 7. LA RED SUSTITUYE EL LAZO EXTERNO
// ============================================================================
#aero-slide(title: [La red sustituye el lazo externo], subtitle: [Arquitectura híbrida: política aprendida + protecciones y lazo interno clásicos])[
  #v(0.15cm)
  #align(center)[#box(width: 96%)[#fig-006()]]

  #bottom-banner(tint: ctrl-nn, bg: ctrl-nn-bg)[
    *Cadena clásica compartida:* protecciones → conversión fuerza–actitud → PD actitud → mixer → rotores.
  ]
]

// ============================================================================
// 8. DE DATOS DE FUERZA A TRES ARQUITECTURAS
// ============================================================================
#aero-slide(title: [De datos de fuerza a tres arquitecturas], subtitle: [Mismas 9 entradas, mismo objetivo ($#FdW$) y mismo protocolo de entrenamiento])[
  #v(0.25cm)
  #grid(
    columns: (1.1fr, 1.4fr),
    column-gutter: 18pt,
    align: top,
    // Izquierda: Dataset 150 episodios + barra proporcional
    box(width: 100%, fill: surface, stroke: 0.9pt + border, radius: 8pt, inset: 14pt)[
      #text(size: 11pt, weight: "bold", fill: muted)[DATASET ID (4 FAMILIAS)]
      #v(4pt)
      #text(size: 32pt, weight: "bold", fill: navy)[150] #h(4pt) #text(size: 13pt, fill: muted)[episodios]
      #v(10pt)
      // Barra proporcional 105 / 22 / 23
      #grid(
        columns: (105fr, 22fr, 23fr),
        column-gutter: 2pt,
        box(width: 100%, height: 18pt, fill: outer-loop, radius: (left: 4pt))[#align(center + horizon)[#text(size: 8.5pt, weight: "bold", fill: white)[105 train]]],
        box(width: 100%, height: 18pt, fill: frame-body)[#align(center + horizon)[#text(size: 8pt, weight: "bold", fill: white)[22]]],
        box(width: 100%, height: 18pt, fill: disturbance, radius: (right: 4pt))[#align(center + horizon)[#text(size: 8pt, weight: "bold", fill: white)[23]]],
      )
      #v(6pt)
      #text(size: 9.5pt, fill: muted)[70 % entrenamiento • 15 % validación • 15 % prueba]
      #v(10pt)
      #text(size: 10pt, fill: text-body)[Entradas: $#ep, #ev, bold(a)_r in RR^9$ \ Normalización solo sobre _train_ • Adam ($10^(-3)$) • MSE]
    ],
    // Derecha: 3 arquitecturas + ventana visual
    stack(
      dir: ttb,
      spacing: 10pt,
      grid(
        columns: (1fr, 1fr, 1fr),
        column-gutter: 10pt,
        callout-card("MLP", [4 995 params.\ Sin memoria\ $[B, 9]$], tint: ctrl-mlp, bg: ctrl-nn-bg),
        callout-card("GRU", [14 595 params.\ Ventana $L=20$\ $[B, 20, 9]$], tint: ctrl-gru, bg: frame-body-bg),
        callout-card("LSTM", [19 395 params.\ Ventana $L=20$\ $[B, 20, 9]$], tint: ctrl-lstm, bg: disturbance-bg),
      ),
      box(width: 100%, fill: white, stroke: 0.9pt + border, radius: 7pt, inset: 12pt)[
        #text(size: 10.5pt, weight: "bold", fill: navy)[Ventana recurrente FIFO (inferencia no-_stateful_)]
        #v(6pt)
        #grid(
          columns: (1fr,) * 20,
          column-gutter: 2.5pt,
          ..range(0, 19).map(_ => box(width: 100%, height: 16pt, fill: outer-loop-bg, stroke: 0.7pt + outer-loop.lighten(25%), radius: 2pt)),
          box(width: 100%, height: 16pt, fill: ctrl-nn, stroke: 0.8pt + ctrl-nn, radius: 2pt),
        )
        #v(5pt)
        #grid(
          columns: (1fr, auto),
          text(size: 9.2pt, fill: muted)[19 muestras pasadas ($k-19 dots k-1$)],
          text(size: 9.2pt, weight: "bold", fill: ctrl-nn)[Instante actual $k$ ($20 times 0.02 = 0.40$ s)],
        )
      ],
    ),
  )
]

// ============================================================================
// 9. ÉXITO TIENE TRES SIGNIFICADOS
// ============================================================================
#aero-slide(title: [Éxito tiene tres significados], subtitle: [Separar fidelidad supervisada, seguimiento ID y generalización OOD])[
  #v(0.5cm)
  #grid(
    columns: (1fr, 1fr, 1fr),
    column-gutter: 16pt,
    box(width: 100%, height: 6.4cm, fill: ctrl-pd-bg, stroke: 1.1pt + ctrl-pd, radius: 8pt, inset: 14pt)[
      #text(size: 22pt, weight: "bold", fill: ctrl-pd.lighten(25%))[01]
      #v(6pt)
      #text(size: 15pt, weight: "bold", fill: navy)[Fidelidad supervisada]
      #v(6pt)
      #text(size: 11pt, fill: text-body)[¿Aproxima bien la fuerza deseada $#FdW$ del experto PD sobre muestras fijas?]
      #v(1fr)
      #pill("Métrica: MSE / RMSE de fuerza [N]", tint: ctrl-pd, bg: white)
    ],
    box(width: 100%, height: 6.4cm, fill: frame-body-bg, stroke: 1.1pt + frame-body, radius: 8pt, inset: 14pt)[
      #text(size: 22pt, weight: "bold", fill: frame-body.lighten(25%))[02]
      #v(6pt)
      #text(size: 15pt, weight: "bold", fill: navy)[Bucle cerrado — ID]
      #v(6pt)
      #text(size: 11pt, fill: text-body)[¿Mantiene el seguimiento en las 4 familias conocidas cuando el error se realimenta?]
      #v(1fr)
      #pill("Métrica: RMSE posición [m] (23 casos)", tint: frame-body, bg: white)
    ],
    box(width: 100%, height: 6.4cm, fill: alert-bg, stroke: 1.1pt + alert, radius: 8pt, inset: 14pt)[
      #text(size: 22pt, weight: "bold", fill: alert.lighten(25%))[03]
      #v(6pt)
      #text(size: 15pt, weight: "bold", fill: navy)[Bucle cerrado — OOD]
      #v(6pt)
      #text(size: 11pt, fill: text-body)[¿Qué ocurre ante composiciones, hélices y lemniscatas nunca vistas?]
      #v(1fr)
      #pill("RMSE + finalización + protecciones", tint: alert, bg: white)
    ],
  )
]

// ============================================================================
// 10. LA REFERENCIA CLÁSICA SORPRENDE
// ============================================================================
#aero-slide(title: [La referencia clásica sorprende], subtitle: [Matriz de transferencia cruzada entre los 4 PD especializados en `test`])[
  #grid(
    columns: (1.35fr, 1fr),
    column-gutter: 18pt,
    align: horizon,
    align(center)[#image("assets/resultados/res_pid_transfer_matrix.pdf", width: 92%)],
    stack(
      dir: ttb,
      spacing: 12pt,
      callout-card("Especialización parcial", [La diagonal (PD nativo) no domina en todas las familias.], tint: ctrl-pd, bg: ctrl-pd-bg),
      callout-card("Transferencia desigual", [`lissajous` transfiere muy bien; `waypoint` se degrada en trayectorias curvas.], tint: frame-body, bg: frame-body-bg),
      callout-card("Caso Hold", [El PD de `hold` es el que peor transfiere y es superado incluso en su propia familia.], tint: disturbance, bg: disturbance-bg),
    ),
  )
]

// ============================================================================
// 11. IMITAR MEJOR NO IMPLICA CONTROLAR MEJOR
// ============================================================================
#aero-slide(title: [Imitar mejor no implica controlar mejor], subtitle: [Contraste entre fidelidad supervisada de fuerza y seguimiento en bucle cerrado ID])[
  #let bar-row(lbl, val-str, pct, tint) = {
    grid(
      columns: (1.5cm, 1fr, 1.8cm),
      column-gutter: 8pt,
      align: horizon,
      text(size: 11pt, weight: "bold", fill: tint)[#lbl],
      box(width: 100%, height: 14pt, fill: border.lighten(50%), radius: 3pt)[
        #box(width: pct, height: 14pt, fill: tint, radius: 3pt)
      ],
      align(right)[#text(font: "Cascadia Mono", size: 10pt, weight: "bold", fill: ink)[#val-str]],
    )
  }

  #grid(
    columns: (1fr, 1.35fr),
    column-gutter: 18pt,
    align: top,
    // Izquierda: RMSE supervisado de fuerza
    box(width: 100%, fill: surface, stroke: 0.9pt + border, radius: 8pt, inset: 14pt)[
      #kicker("Test supervisado — RMSE fuerza", color: ctrl-nn)
      #v(14pt)
      #stack(
        dir: ttb,
        spacing: 12pt,
        bar-row("MLP", "0.083 N", 100%, ctrl-mlp),
        bar-row("GRU", "0.053 N", 64%, ctrl-gru),
        bar-row("LSTM", "0.055 N", 66%, ctrl-lstm),
      )
      #v(14pt)
      #text(size: 10.5pt, fill: text-body)[*GRU y LSTM* reproducen con mayor precisión la fuerza del experto PD.]
      #v(10pt)
      #box(width: 100%, fill: white, stroke: 0.7pt + border, radius: 5pt, inset: 8pt)[
        #align(center)[#text(size: 9pt, fill: muted)[predicción → dinámica → nuevo estado → nueva predicción]]
      ]
    ],
    // Derecha: Bucle cerrado ID
    box(width: 100%, fill: white, stroke: 0.9pt + border, radius: 8pt, inset: 10pt)[
      #kicker("Bucle cerrado ID — RMSE posición", color: frame-body)
      #v(4pt)
      #align(center)[#image("assets/resultados/res_id_rmse_family.pdf", width: 96%)]
      #align(center)[#text(size: 10.5pt, weight: "bold", fill: ctrl-mlp)[MLP obtiene el menor RMSE en `circle` y `lissajous`]]
    ],
  )
]

// ============================================================================
// 12. FUERA DE DISTRIBUCIÓN APARECE EL LÍMITE
// ============================================================================
#aero-slide(title: [Fuera de distribución aparece el límite], subtitle: [Evaluación OOD (10 escenarios nuevos): 66.3 % completados frente a 99.5 % en `test`])[
  #grid(
    columns: (1.15fr, 1fr),
    column-gutter: 14pt,
    align: horizon,
    box(width: 100%, fill: white, stroke: 0.7pt + border, radius: 6pt, inset: 8pt)[
      #align(center)[#image("assets/resultados/res_ood_rmse_family.pdf", width: 98%)]
    ],
    box(width: 100%, fill: white, stroke: 0.7pt + border, radius: 6pt, inset: 8pt)[
      #align(center)[#image("assets/resultados/res_ood_termination_summary.pdf", width: 96%)]
    ],
  )

  #bottom-banner(tint: disturbance, bg: disturbance-bg)[
    *Sin ganador absoluto:* GRU supera a MLP en `lemniscate` y `composite`; LSTM se degrada en casos rápidos; el PD acumula fallos de actitud.
  ]
]

// ============================================================================
// 13A. LOS AGREGADOS ESCONDEN DÓNDE FALLA — MATRIZ OOD
// ============================================================================
#aero-slide(title: [Los agregados esconden dónde falla], subtitle: [Desglose OOD escenario a escenario (RMSE en metros; `*` indica episodio incompleto)])[
  #align(center + horizon)[#image("assets/resultados/res_ood_scenario_matrix.pdf", height: 92%)]
]

// ============================================================================
// 13B. CASO REPRESENTATIVO: LEMNISCATA RÁPIDA (MLP vs. LSTM)
// ============================================================================
#aero-slide(title: [Caso representativo: `lemniscate_fast_center_yaw`], subtitle: [Misma interfaz de entrada/salida, evolución radicalmente distinta en bucle cerrado])[
  #grid(
    columns: (1.6fr, 1fr),
    column-gutter: 16pt,
    align: horizon,
    align(center)[#image("assets/resultados/res_trajectory_lemniscate_mlp_lstm.pdf", width: 96%)],
    stack(
      dir: ttb,
      spacing: 12pt,
      callout-card("MLP (sin memoria)", [Asume un error transitorio inicial, pero estabiliza el seguimiento y completa la curva.], tint: ctrl-mlp, bg: ctrl-nn-bg),
      callout-card("LSTM (con memoria)", [Se separa progresivamente de la referencia al acumular desviaciones fuera de cobertura.], tint: ctrl-lstm, bg: disturbance-bg),
      callout-card("Lección", [La memoria recurrente no garantiza mejor generalización OOD.], tint: plant, bg: plant-bg),
    ),
  )
]

// ============================================================================
// 14. EL RESULTADO PERTENECE AL SISTEMA COMPLETO
// ============================================================================
#aero-slide(title: [El resultado pertenece al sistema completo], subtitle: [Activación de protecciones compartidas y saturación del mixer en OOD])[
  #grid(
    columns: (1.45fr, 1fr),
    column-gutter: 18pt,
    align: horizon,
    align(center)[#image("assets/resultados/res_protections_ood.pdf", width: 98%)],
    stack(
      dir: ttb,
      spacing: 8pt,
      callout-card("1. Recorte de fuerza (2.5 mg)", [MLP activa _clipping_ apreciable ante errores instantáneos grandes.], tint: ctrl-mlp, bg: ctrl-nn-bg),
      callout-card("2. Límite de inclinación", [Evita peticiones de actitud físicamente inalcanzables.], tint: disturbance, bg: disturbance-bg),
      callout-card("3. Degradación del mixer", [Prioriza actitud sobre colectivo cuando los rotores saturan.], tint: frame-body, bg: frame-body-bg),
      callout-card("4. Saturación persistente (> 2 s)", [Detiene el episodio por seguridad física.], tint: alert, bg: alert-bg),
    ),
  )

  #bottom-banner(tint: alert, bg: alert-bg)[
    *Lectura crítica:* completar un episodio apoyándose en protecciones *no* equivale a completar limpiamente.
  ]
]

// ============================================================================
// 15. LA HIPÓTESIS SE CUMPLE CON MATICES
// ============================================================================
#aero-slide(title: [La hipótesis se cumple con matices], subtitle: [Cuatro conclusiones respaldadas por evidencia trazable])[
  #v(0.25cm)
  #grid(
    columns: (1fr, 1fr),
    column-gutter: 14pt,
    row-gutter: 12pt,
    callout-card("01 • Sustitución viable en ID", [Una única red puede sustituir a los 4 PD especializados en condiciones conocidas (99.5 % de éxito).], tint: ok, bg: ok-bg),
    callout-card("02 • Sin superioridad global", [Ninguna arquitectura domina todos los escenarios; GRU equilibra mejor OOD nuevo y MLP destaca en ID.], tint: ctrl-pd, bg: ctrl-pd-bg),
    callout-card("03 • Imitación ≠ control", [Menor error supervisado de fuerza no garantiza menor RMSE en bucle cerrado por desplazamiento de distribución.], tint: ctrl-nn, bg: ctrl-nn-bg),
    callout-card("04 • Generalización condicionada", [Depende conjuntamente de arquitectura, cobertura de entrenamiento y protecciones clásicas.], tint: disturbance, bg: disturbance-bg),
  )

  #bottom-banner(tint: navy, bg: surface)[
    Un controlador neuronal *puede sustituir* a los PD especializados en familias conocidas, pero *no iguala ni supera sistemáticamente* su comportamiento en condiciones completamente desconocidas.
  ]
]

// ============================================================================
// 16. CIERRE (DARK AEROSPACE EXECUTIVE)
// ============================================================================
#dark-slide[
  #v(1.2cm)
  #text(size: 11pt, weight: "bold", fill: sky, tracking: 1.5pt)[CONCLUSIÓN FINAL]
  #v(0.5cm)
  #block(width: 92%)[
    #set par(leading: 0.72em)
    #text(size: 25pt, fill: rgb("#e2e8f0"))[
      No se trata de demostrar que una red gana siempre, sino de identificar #text(weight: "bold", fill: sky)[cuándo la sustitución es competitiva] y dónde deja de serlo.
    ]
  ]

  #v(1.2cm)
  #text(size: 30pt, weight: "bold", fill: white)[Muchas gracias]
  #v(0.2cm)
  #text(size: 13pt, fill: rgb("#94a3b8"))[Turno de preguntas del tribunal]

  #v(1fr)
  #line(length: 100%, stroke: 0.6pt + rgb("#334155"))
  #v(0.3cm)
  #grid(
    columns: (1fr, auto),
    align: horizon,
    text(size: 10.5pt, fill: rgb("#94a3b8"))[Christian González Pérez • Grado en Ingeniería Aeroespacial • Universidad de León],
    text(size: 10pt, fill: sky)[github.com/ChristianGonper/modelado-control-dron-v2],
  )
]

// ============================================================================
// DIAPOSITIVAS DE RESPALDO (PREGUNTAS DEL TRIBUNAL)
// ============================================================================
#aero-slide(title: [Sistemas de referencia ENU y FRD], backup: true)[
  #align(center + horizon)[#image("assets/diagramas/FIG-002.pdf", height: 84%)]
]

#aero-slide(title: [Ejecución temporal multirate (100 / 50 / 10 Hz)], backup: true)[
  #align(center + horizon)[#box(width: 96%)[#fig-003()]]
]

#aero-slide(title: [Algoritmo de sintonización progresiva PD], backup: true)[
  #align(center + horizon)[#box(width: 96%)[#fig-005()]]
]

#aero-slide(title: [Gestión de la ventana deslizante FIFO ($L = 20$)], backup: true)[
  #align(center + horizon)[#box(width: 94%)[#fig-013()]]
]

#aero-slide(title: [Lógica del mezclador de rotores (nominal vs. saturación)], backup: true)[
  #align(center + horizon)[#box(width: 96%)[#fig-012()]]
]
