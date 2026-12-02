// ============================================================================
// FIG-014: Comparativa conceptual de arquitecturas neuronales para control
// (A) MLP (violeta), (B) RNN básica (pizarra + gradiente rojo),
// (C) Célula LSTM (ámbar), (D) Célula GRU (teal).
// ============================================================================
#import "@preview/fletcher:0.5.8" as fletcher: diagram, node, edge
#import "../template/palette.typ": *
#import "../template/notation.typ": *

#let fig-014() = {
  set text(font: "Segoe UI", size: 7.4pt, fill: ink)

  let op-node(pos, sym, stroke: ink, name: none) = {
    node(
      pos,
      text(size: 8.5pt, weight: "bold")[#sym],
      shape: circle,
      stroke: 0.9pt + stroke,
      fill: white,
      inset: 2pt,
      radius: 2.7mm,
      name: name,
    )
  }

  let gate-node(pos, body, stroke: plant, fill: white, name: none) = {
    node(
      pos,
      align(center)[#text(size: 6.8pt)[#body]],
      shape: rect,
      corner-radius: 3pt,
      stroke: 0.9pt + stroke,
      fill: fill,
      inset: 4pt,
      width: 19mm,
      name: name,
    )
  }

  let panel(badge, title, tint, bg, body) = {
    box(
      width: 100%,
      fill: bg,
      stroke: 0.95pt + tint,
      radius: 5pt,
      inset: (x: 10pt, y: 7pt),
    )[
      #grid(
        columns: (auto, 1fr),
        column-gutter: 6pt,
        align: horizon,
        box(fill: tint, radius: 3pt, inset: (x: 5pt, y: 1.5pt))[#text(size: 7pt, weight: "bold", fill: white)[#badge]],
        text(size: 8.2pt, weight: "bold", fill: tint)[#title],
      )
      #v(4pt)
      #align(center)[#body]
    ]
  }

  fit-width(
    block(width: 155mm)[
      // --- PANEL A: MLP ---
      #panel("A", "Perceptrón multicapa (MLP) — Sin memoria temporal", ctrl-mlp, ctrl-nn-bg)[
        #diagram(
          spacing: (14mm, 4mm),
          edge-stroke: 0.95pt + plant,
          mark-scale: 85%,
          node((0, 0), align(center)[*Entrada actual*\ $bold(x)_k in RR^9$], shape: rect, corner-radius: 4pt, stroke: 0.95pt + outer-loop, fill: white, inset: 5pt, width: 32mm, name: <inA>),
          edge(<inA>, <nnA>, "->"),
          node((1, 0), align(center)[*Red MLP*\ Capas lineales + ReLU], shape: rect, corner-radius: 4pt, stroke: 1.15pt + ctrl-mlp, fill: white, inset: 5pt, width: 42mm, name: <nnA>),
          edge(<nnA>, <outA>, "->"),
          node((2, 0), align(center)[*Fuerza deseada*\ $#FdWhat in RR^3$], shape: rect, corner-radius: 4pt, stroke: 0.95pt + outer-loop, fill: white, inset: 5pt, width: 32mm, name: <outA>),
        )
      ]

      #v(6pt)

      // --- PANEL B: RNN básica ---
      #panel("B", "Red recurrente básica (RNN) — Memoria simple sin compuertas", plant, plant-bg)[
        #diagram(
          spacing: (16mm, 6mm),
          edge-stroke: 0.9pt + plant,
          mark-scale: 82%,

          node((-0.7, 0), text(fill: muted)[$bold(h)_(k-3)$], stroke: none, fill: none, name: <hm3>),
          edge(<hm3>, <h0>, "->", stroke: (paint: muted, thickness: 0.85pt, dash: "dashed")),

          node((0, 0), align(center)[*Estado*\ $bold(h)_(k-2)$], shape: rect, corner-radius: 4pt, stroke: 1pt + plant, fill: white, inset: 4.5pt, width: 20mm, name: <h0>),
          node((1, 0), align(center)[*Estado*\ $bold(h)_(k-1)$], shape: rect, corner-radius: 4pt, stroke: 1pt + plant, fill: white, inset: 4.5pt, width: 20mm, name: <h1>),
          node((2, 0), align(center)[*Estado*\ $bold(h)_k$], shape: rect, corner-radius: 4pt, stroke: 1pt + plant, fill: white, inset: 4.5pt, width: 20mm, name: <h2>),
          node((3, 0), align(center)[*Fuerza*\ $#FdWhat$], shape: rect, corner-radius: 4pt, stroke: 0.95pt + outer-loop, fill: white, inset: 4.5pt, width: 22mm, name: <outB>),

          node((0, 1), [$bold(x)_(k-2)$], shape: rect, corner-radius: 3pt, stroke: 0.8pt + border, fill: white, inset: 3.5pt, width: 15mm, name: <x0>),
          node((1, 1), [$bold(x)_(k-1)$], shape: rect, corner-radius: 3pt, stroke: 0.8pt + border, fill: white, inset: 3.5pt, width: 15mm, name: <x1>),
          node((2, 1), [$bold(x)_k$], shape: rect, corner-radius: 3pt, stroke: 0.8pt + border, fill: white, inset: 3.5pt, width: 15mm, name: <x2>),

          edge(<x0>, <h0>, "->"),
          edge(<x1>, <h1>, "->"),
          edge(<x2>, <h2>, "->"),

          // Flujo hacia adelante
          edge(<h0>, <h1>, "->", shift: 2.5pt, label: text(size: 6.6pt, fill: muted)[$bold(h)_(t-1) arrow bold(h)_t$], label-side: left),
          edge(<h1>, <h2>, "->", shift: 2.5pt),
          edge(<h2>, <outB>, "->"),

          // Retropropagación / atenuación del gradiente
          edge(<h1>, <h0>, "->", shift: 3pt, stroke: (paint: alert, thickness: 1.1pt, dash: "dashed"), label: text(size: 6.5pt, weight: "bold", fill: alert)[Gradiente], label-side: left),
          edge(<h2>, <h1>, "->", shift: 3pt, stroke: (paint: alert.lighten(30%), thickness: 0.75pt, dash: "dashed"), label: text(size: 6.5pt, fill: alert)[Atenuación], label-side: left),
        )
      ]

      #v(6pt)

      // --- PANEL C: Célula LSTM ---
      #panel("C", "Célula Long Short-Term Memory (LSTM) — Regulación mediante estado de celda", ctrl-lstm, disturbance-bg)[
        #diagram(
          spacing: (8.5mm, 6.5mm),
          edge-stroke: 0.85pt + plant,
          mark-scale: 80%,

          // Carril superior: estado de celda c_k
          node((-0.8, 0), text(weight: "bold", fill: ctrl-lstm)[$bold(c)_(k-1)$], stroke: none, fill: none, name: <cprev>),
          op-node((0, 0), [$times.o$], stroke: ctrl-lstm, name: <mf>),
          op-node((1.5, 0), [$plus.o$], stroke: ctrl-lstm, name: <ai>),
          node((4.1, 0), text(weight: "bold", fill: ctrl-lstm)[$bold(c)_k$], stroke: none, fill: none, name: <cnext>),
          edge(<cprev>, <mf>, "->", stroke: 1.1pt + ctrl-lstm),
          edge(<mf>, <ai>, "->", stroke: 1.1pt + ctrl-lstm),
          edge(<ai>, <cnext>, "->", stroke: 1.1pt + ctrl-lstm),

          // Carril medio: operaciones y salida oculta h_k
          node((-0.8, 1), text(weight: "bold", fill: plant)[$bold(h)_(k-1)$], stroke: none, fill: none, name: <hprev>),
          op-node((1.5, 1), [$times.o$], stroke: plant, name: <mi>),
          node((2.5, 1), text(size: 6.6pt, weight: "bold")[$tanh$], shape: rect, corner-radius: 6pt, stroke: 0.9pt + ctrl-lstm, fill: white, inset: 3pt, name: <thc>),
          op-node((3.3, 1), [$times.o$], stroke: plant, name: <mo>),
          node((4.1, 1), text(weight: "bold", fill: plant)[$bold(h)_k$], stroke: none, fill: none, name: <hnext>),

          // Compuertas inferiores
          gate-node((0, 2), [Olvido\ $bold(f)_k$ ($sigma$)], stroke: plant, fill: white, name: <gf>),
          gate-node((1.0, 2), [Entrada\ $bold(i)_k$ ($sigma$)], stroke: plant, fill: white, name: <gi>),
          gate-node((2.0, 2), [Candidato\ $tilde(bold(c))_k$ ($tanh$)], stroke: ctrl-lstm, fill: white, name: <gc>),
          gate-node((3.3, 2), [Salida\ $bold(o)_k$ ($sigma$)], stroke: plant, fill: white, name: <go>),

          // Entrada x_k
          node((1.5, 2.95), [$bold(x)_k, bold(h)_(k-1)$], shape: rect, corner-radius: 3pt, stroke: 0.9pt + outer-loop, fill: outer-loop-bg, inset: 3.5pt, name: <xlstm>),

          // Conexiones internas LSTM
          edge(<gf>, <mf>, "->"),
          edge(<gi.north>, (1.0, 1), <mi.west>, "->"),
          edge(<gc.north>, (2.0, 1), <mi.east>, "->"),
          edge(<mi>, <ai>, "->"),
          edge((2.5, 0), <thc.north>, "->", stroke: 0.9pt + ctrl-lstm),
          edge(<thc>, <mo>, "->"),
          edge(<go>, <mo>, "->"),
          edge(<mo>, <hnext>, "->"),

          // Bus de entrada [h_{k-1}, x_k] hacia las 4 compuertas
          edge(<hprev.east>, (-0.45, 1), (-0.45, 2.95), <xlstm.west>, "->", stroke: (paint: muted, thickness: 0.8pt, dash: "dashed")),
          edge(<xlstm.north>, (1.5, 2.52), (0, 2.52), <gf.south>, "->"),
          edge((1.0, 2.52), <gi.south>, "->"),
          edge((2.0, 2.52), <gc.south>, "->"),
          edge((1.5, 2.52), (3.3, 2.52), <go.south>, "->"),
        )
      ]

      #v(6pt)

      // --- PANEL D: Célula GRU ---
      #panel("D", "Célula Gated Recurrent Unit (GRU) — Compuertas compactas sin estado de celda separado", ctrl-gru, frame-body-bg)[
        #diagram(
          spacing: (10mm, 6.5mm),
          edge-stroke: 0.85pt + plant,
          mark-scale: 80%,

          // Carril superior: h_{k-1} -> h_k
          node((-0.8, 0), text(weight: "bold", fill: ctrl-gru)[$bold(h)_(k-1)$], stroke: none, fill: none, name: <ghprev>),
          op-node((0.2, 0), [$times.o$], stroke: ctrl-gru, name: <gmix>),
          op-node((2.6, 0), [$plus.o$], stroke: ctrl-gru, name: <gadd>),
          node((3.5, 0), text(weight: "bold", fill: ctrl-gru)[$bold(h)_k$], stroke: none, fill: none, name: <ghnext>),
          edge(<ghprev>, <gmix>, "->", stroke: 1.1pt + ctrl-gru),
          edge(<gmix>, <gadd>, "->", stroke: 1.1pt + ctrl-gru),
          edge(<gadd>, <ghnext>, "->", stroke: 1.1pt + ctrl-gru),

          // Compuertas inferiores
          gate-node((0.2, 1.3), [Actualiz.\ $bold(z)_k$ ($sigma$)], stroke: plant, fill: white, name: <gz>),
          gate-node((1.4, 1.3), [Reinicio\ $bold(r)_k$ ($sigma$)], stroke: plant, fill: white, name: <gr>),
          gate-node((2.6, 1.3), [Candidato\ $tilde(bold(h))_k$ ($tanh$)], stroke: ctrl-gru, fill: white, name: <ghcand>),

          // Entrada
          node((1.4, 2.3), [$bold(x)_k, bold(h)_(k-1)$], shape: rect, corner-radius: 3pt, stroke: 0.9pt + outer-loop, fill: outer-loop-bg, inset: 3.5pt, name: <xgru>),

          // Conexiones internas GRU
          edge(<gz>, <gmix>, "->"),
          edge(<gr>, <ghcand>, "->"),
          edge(<ghcand>, <gadd>, "->"),

          // Bus de entrada [h_{k-1}, x_k]
          edge(<ghprev.east>, (-0.42, 0), (-0.42, 2.3), <xgru.west>, "->", stroke: (paint: muted, thickness: 0.8pt, dash: "dashed")),
          edge(<xgru.north>, (1.4, 1.85), (0.2, 1.85), <gz.south>, "->"),
          edge((1.4, 1.85), <gr.south>, "->"),
          edge((1.4, 1.85), (2.6, 1.85), <ghcand.south>, "->"),
        )
      ]
    ]
  )
}
