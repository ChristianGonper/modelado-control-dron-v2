// ============================================================================
// FIG-007: Flujo general del procedimiento experimental en 10 fases
// Paleta unificada: Etapa I Clásica (azul acero), Etapa II Neuronal (violeta),
// Etapa III Evaluación (teal), Artefactos (ámbar discontinuo).
// ============================================================================
#import "@preview/fletcher:0.5.8" as fletcher: diagram, node, edge
#import "../template/palette.typ": *

#let fig-007() = {
  set text(font: "Segoe UI", size: 7.4pt, fill: ink)

  let phase-node(pos, num, body, stroke: plant, name: none) = {
    node(
      pos,
      align(center)[*Fase #num*\ #body],
      shape: rect,
      corner-radius: 4pt,
      stroke: 1pt + stroke,
      fill: white,
      inset: 5.5pt,
      width: 28mm,
      name: name,
    )
  }

  let art-node(pos, body, name: none) = {
    node(
      pos,
      align(center)[#text(size: 6.8pt)[#body]],
      shape: rect,
      corner-radius: 3.5pt,
      stroke: (paint: disturbance, thickness: 1pt, dash: "dashed"),
      fill: disturbance-bg,
      inset: 4.5pt,
      width: 27mm,
      name: name,
    )
  }

  fit-width(
    diagram(
      spacing: (9mm, 7mm),
      edge-stroke: 0.9pt + plant,
      mark-scale: 85%,

      // --- Panel Etapa I ---
      node((0, -0.58), [], stroke: none, fill: none, inset: 2pt, name: <e1-top>),
      node((3, 0.95), [], stroke: none, fill: none, inset: 2pt, name: <e1-bot>),
      node(
        enclose: (<e1-top>, <f1>, <f4>, <art-pids>, <e1-bot>),
        stroke: 1pt + ctrl-pd,
        fill: ctrl-pd-bg,
        corner-radius: 5pt,
        inset: 9pt,
        layer: -1,
      ),
      node(
        (1.5, -0.62),
        text(size: 7.6pt, weight: "bold", fill: ctrl-pd)[ETAPA I: SINTONIZACIÓN Y SIMULACIONES CLÁSICAS],
        stroke: none,
        fill: none,
        inset: 0pt,
      ),

      phase-node((0, 0), "1", [Tests y validación\ de entradas], stroke: ctrl-pd, name: <f1>),
      edge(<f1>, <f2>, "->"),
      phase-node((1, 0), "2", [Dataset clásico\ inicial], stroke: ctrl-pd, name: <f2>),
      edge(<f2>, <f3>, "->"),
      phase-node((2, 0), "3", [Diagnóstico y\ ajuste PD], stroke: ctrl-pd, name: <f3>),
      edge(<f3>, <f4>, "->"),
      phase-node((3, 0), "4", [Simulaciones clásicas\ y transferencia], stroke: ctrl-pd, name: <f4>),

      art-node((2.5, 0.92), [YAMLs de PD\ fijados por\ familia], name: <art-pids>),
      edge(<f3.south>, (2, 0.92), <art-pids.west>, "->", stroke: (paint: disturbance, thickness: 0.9pt, dash: "dashed")),
      edge(<art-pids.east>, (2.92, 0.92), (2.92, 0.35), "->", stroke: (paint: disturbance, thickness: 0.9pt, dash: "dashed")),

      // --- Panel Etapa II (mismo ancho que Etapas I y III) ---
      node((0, 1.85), [], stroke: none, fill: none, inset: 2pt, width: 28mm, name: <e2-top>),
      node((3, 2.75), [], stroke: none, fill: none, inset: 2pt, width: 28mm, name: <e2-bot>),
      node(
        enclose: (<e2-top>, <f5>, <f6>, <art-w>, <e2-bot>),
        stroke: 1pt + ctrl-nn,
        fill: ctrl-nn-bg,
        corner-radius: 5pt,
        inset: 9pt,
        layer: -1,
      ),
      node(
        (1.5, 1.8),
        text(size: 7.6pt, weight: "bold", fill: ctrl-nn)[ETAPA II: GENERACIÓN DE DATOS Y ENTRENAMIENTO NEURONAL],
        stroke: none,
        fill: none,
        inset: 0pt,
      ),

      phase-node((0.8, 2.55), "5", [Dataset de\ imitación], stroke: ctrl-nn, name: <f5>),
      edge(<f5>, <f6>, "->"),
      phase-node((1.95, 2.55), "6", [Entrenamiento\ MLP / GRU / LSTM], stroke: ctrl-nn, name: <f6>),
      edge(<f6>, <art-w>, "->"),
      art-node((3, 2.55), [Checkpoints\ entrenados\ (`best.pt`)], name: <art-w>),

      // Entradas Etapa I -> Fase 5
      edge(<f4.south>, (3.08, 1.48), (0.15, 1.48), (0.15, 2.42), <f5.west>, "->", stroke: 0.9pt + plant),
      edge((2.92, 0.92), (2.92, 1.32), (-0.05, 1.32), (-0.05, 2.68), <f5.west>, "->", stroke: (paint: disturbance, thickness: 0.85pt, dash: "dashed")),

      // --- Panel Etapa III ---
      node((0, 3.65), [], stroke: none, fill: none, inset: 2pt, width: 28mm, name: <e3-top>),
      node((3, 5.45), [], stroke: none, fill: none, inset: 2pt, width: 28mm, name: <e3-bot>),
      node(
        enclose: (<e3-top>, <f7>, <f10>, <art-tab>, <e3-bot>),
        stroke: 1pt + frame-body,
        fill: frame-body-bg,
        corner-radius: 5pt,
        inset: 9pt,
        layer: -1,
      ),
      node(
        (1.5, 3.6),
        text(size: 7.6pt, weight: "bold", fill: frame-body)[ETAPA III: EVALUACIÓN Y CONSOLIDACIÓN DE RESULTADOS],
        stroke: none,
        fill: none,
        inset: 0pt,
      ),

      phase-node((0, 4.6), "7", [Evaluación\ supervisada], stroke: frame-body, name: <f7>),
      edge(<f7>, <f8>, "->"),
      phase-node((1, 4.6), "8", [Simulación bucle\ cerrado (Test ID)], stroke: frame-body, name: <f8>),
      edge(<f8>, <f9>, "->"),
      phase-node((2, 4.6), "9", [Simulación bucle\ cerrado (OOD)], stroke: frame-body, name: <f9>),
      edge(<f9>, <f10>, "->"),
      phase-node((3, 4.6), "10", [Resumen\ de métricas], stroke: frame-body, name: <f10>),

      art-node((3, 5.48), [Tablas y gráficas\ comparativas], name: <art-tab>),
      edge(<f10.south>, <art-tab.north>, "->", stroke: (paint: disturbance, thickness: 0.9pt, dash: "dashed")),

      // Bus de checkpoints: art-w -> Fases 7, 8, 9
      edge(<art-w.south>, (3, 4.02), (0, 4.02), <f7.north>, "->", stroke: (paint: ctrl-nn, thickness: 0.9pt, dash: "dashed")),
      edge((1, 4.02), <f8.north>, "->", stroke: (paint: ctrl-nn, thickness: 0.9pt, dash: "dashed")),
      edge((2, 4.02), <f9.north>, "->", stroke: (paint: ctrl-nn, thickness: 0.9pt, dash: "dashed")),

      // Línea base clásica (Fase 4 -> Fase 10 por el canal exterior derecho, fuera de los paneles)
      edge(
        <f4.east>,
        (3.85, 0),
        (3.85, 4.6),
        <f10.east>,
        "->",
        stroke: 1pt + ctrl-pd,
        label: text(size: 6.8pt, style: "italic", fill: ctrl-pd)[Línea base\ clásica],
        label-pos: 0.5,
        label-side: left,
      ),
    )
  )
}
