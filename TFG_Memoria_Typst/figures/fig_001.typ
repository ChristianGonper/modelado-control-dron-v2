// ============================================================================
// FIG-001: Esquema conceptual del flujo experimental (Etapa 1 y Etapa 2)
// ============================================================================
#import "@preview/fletcher:0.5.8" as fletcher: diagram, node, edge
#import "../template/palette.typ": *
#import "../template/notation.typ": *

#let fig-001() = {
  set text(font: "Segoe UI", size: 7.8pt, fill: ink)

  let box-node(pos, body, stroke: plant, fill: white, dash: "solid", width: 28mm, name: none) = {
    node(
      pos,
      align(center)[#body],
      shape: rect,
      corner-radius: 4pt,
      stroke: (paint: stroke, thickness: 1pt, dash: dash),
      fill: fill,
      inset: 5.5pt,
      width: width,
      name: name,
    )
  }

  fit-width(
    block[
      #diagram(
        spacing: (9mm, 7mm),
        edge-stroke: 0.95pt + plant,
        mark-scale: 85%,

        // --- Título Etapa 1 ---
        node(
          (2, -0.78),
          text(size: 8.8pt, weight: "bold", fill: outer-loop)[Etapa 1: Generación de datos y entrenamiento de las redes neuronales],
          stroke: none,
          fill: none,
          inset: 0pt,
        ),

        // --- Nodos Etapa 1 ---
        box-node((0, 0), [Familias de\ trayectorias\ #text(size: 6.8pt, fill: muted)[(Escenarios)]], stroke: plant, fill: plant-bg, name: <e1-tray>),
        edge(<e1-tray>, <e1-exp>, "->"),
        box-node((1, 0), [*Conjunto de*\ *expertos PD*], stroke: ctrl-pd, fill: ctrl-pd-bg, name: <e1-exp>),
        edge(<e1-exp>, <e1-sel>, "->"),
        box-node((2, 0), [Selección de\ experto], stroke: plant, fill: white, name: <e1-sel>),
        edge(<e1-sel>, <e1-fuerza>, "->"),
        box-node((3, 0), [Obtención\ de fuerza\ $#FdW$ [N] (ENU)], stroke: outer-loop, fill: outer-loop-bg, name: <e1-fuerza>),
        edge(<e1-fuerza>, <e1-train>, "->"),
        box-node((4, 0), [*Entrenamiento*\ MLP / GRU / LSTM], stroke: ctrl-nn, fill: ctrl-nn-bg, name: <e1-train>),

        // --- Separador horizontal entre Etapas ---
        edge((-0.55, 0.72), (4.55, 0.72), stroke: (paint: border, thickness: 0.9pt, dash: "dashed")),

        // --- Título Etapa 2 ---
        node(
          (2, 1.08),
          text(size: 8.8pt, weight: "bold", fill: frame-body)[Etapa 2: Comparación experimental en bucle cerrado],
          stroke: none,
          fill: none,
          inset: 0pt,
        ),

        // --- Nodos Etapa 2 ---
        box-node((0, 2.3), [Escenarios de\ evaluación\ #text(size: 6.8pt, fill: muted)[(ID y OOD)]], stroke: plant, fill: plant-bg, name: <e2-eval>),

        box-node((1.35, 1.55), [*PD transferido*], stroke: ctrl-pd, fill: white, dash: "dashed", width: 27mm, name: <e2-pd-tr>),
        box-node((1.35, 2.3), [*PD especializado*], stroke: ctrl-pd, fill: ctrl-pd-bg, width: 27mm, name: <e2-pd-es>),
        box-node((1.35, 3.05), [*Controlador*\ *neuronal*], stroke: ctrl-nn, fill: ctrl-nn-bg, width: 27mm, name: <e2-nn>),

        node(
          (2.75, 2.3),
          align(center)[*Simulador 6DOF*\ #text(size: 6.8pt, fill: muted)[Modelo cuadricóptero,\ lazo interno clásico,\ perturbaciones y límites]],
          shape: rect,
          corner-radius: 4pt,
          stroke: 1.1pt + plant,
          fill: plant-bg,
          inset: 6.5pt,
          width: 36mm,
          name: <e2-sim>,
        ),

        node(
          (4, 2.3),
          align(center)[*Evaluación*\ *comparativa*\ #text(size: 6.8pt, fill: muted)[Métricas de éxito,\ error y esfuerzo]],
          shape: rect,
          corner-radius: 4pt,
          stroke: 1pt + frame-body,
          fill: frame-body-bg,
          inset: 6pt,
          width: 28mm,
          name: <e2-comp>,
        ),

        // Conexiones ortogonales limpias en Etapa 2
        edge((0, 2.3), (0.68, 2.3), (0.68, 1.55), <e2-pd-tr.west>, "->"),
        edge(<e2-eval.east>, <e2-pd-es.west>, "->"),
        edge((0, 2.3), (0.68, 2.3), (0.68, 3.05), <e2-nn.west>, "->"),

        edge(<e2-pd-tr.east>, (2.02, 1.55), (2.02, 2.05), <e2-sim.west>, "->"),
        edge(<e2-pd-es.east>, <e2-sim.west>, "->"),
        edge(<e2-nn.east>, (2.02, 3.05), (2.02, 2.55), <e2-sim.west>, "->"),
        edge(<e2-sim.east>, <e2-comp.west>, "->"),

        // Transferencia de pesos aprendidos (Etapa 1 -> Etapa 2)
        edge(
          <e1-train.east>,
          (4.62, 0),
          (4.62, 3.72),
          (1.35, 3.72),
          <e2-nn.south>,
          "->",
          stroke: (paint: ctrl-nn, thickness: 1pt, dash: "dashed"),
          label: text(size: 7.2pt, style: "italic", fill: ctrl-nn)[Parámetros aprendidos (pesos fijados)],
          label-pos: 0.56,
          label-side: right,
        ),
      )

      #v(4pt)
      #align(center)[
        #box(
          fill: surface,
          stroke: 0.6pt + border,
          radius: 4pt,
          inset: (x: 12pt, y: 5pt),
        )[
          #set text(size: 7.4pt, fill: ink)
          #grid(
            columns: (auto, auto, auto, auto),
            column-gutter: 14pt,
            align: horizon,
            [*Leyenda:*],
            [#box(width: 14pt, height: 7.5pt, radius: 1.5pt, fill: ctrl-pd-bg, stroke: 1pt + ctrl-pd) #h(3pt) PD especializado],
            [#box(width: 14pt, height: 7.5pt, radius: 1.5pt, fill: white, stroke: (paint: ctrl-pd, thickness: 1pt, dash: "dashed")) #h(3pt) PD transferido],
            [#box(width: 14pt, height: 7.5pt, radius: 1.5pt, fill: ctrl-nn-bg, stroke: 1pt + ctrl-nn) #h(3pt) Controlador neuronal],
          )
        ]
      ]
    ]
  )
}
