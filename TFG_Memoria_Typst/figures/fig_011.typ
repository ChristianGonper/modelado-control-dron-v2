// ============================================================================
// FIG-011: Configuración en X de los rotores en el sistema cuerpo B (FRD)
// Dibujada nativamente con CeTZ + paleta unificada del TFG.
// ============================================================================
#import "@preview/cetz:0.4.2"
#import "../template/palette.typ": *
#import "../template/notation.typ": *

#let fig-011() = {
  set text(font: "Segoe UI", size: 8pt, fill: ink)

  fit-width(
    block[
      #align(center)[
        #cetz.canvas(length: 2.3cm, {
          import cetz.draw: *

          let r0 = (0.8, 0.8)    // Delantero-Derecho  (+0.17, +0.17) CW (-1)
          let r1 = (-0.8, 0.8)   // Delantero-Izquierdo (+0.17, -0.17) CCW (+1)
          let r2 = (0.8, -0.8)   // Trasero-Derecho    (-0.17, +0.17) CCW (+1)
          let r3 = (-0.8, -0.8)  // Trasero-Izquierdo  (-0.17, -0.17) CW (-1)

          // --- Brazos en X ---
          line(r1, r2, stroke: (paint: rgb("#94a3b8"), thickness: 5pt, cap: "round"))
          line(r0, r3, stroke: (paint: rgb("#94a3b8"), thickness: 5pt, cap: "round"))

          // --- Ejes del sistema cuerpo B (FRD) en teal ---
          line((0, 0), (0, 1.38), stroke: 1.5pt + frame-body, mark: (end: "stealth", fill: frame-body, scale: 0.7))
          content((0, 1.52), text(weight: "bold", fill: frame-body)[$x_B$ (Delante)])

          line((0, 0), (1.38, 0), stroke: 1.5pt + frame-body, mark: (end: "stealth", fill: frame-body, scale: 0.7))
          content((1.82, 0), text(weight: "bold", fill: frame-body)[$y_B$ (Derecha)])

          // Eje z_B hacia dentro de la página (símbolo círculo con cruz)
          let zpos = (-1.45, 0)
          circle(zpos, radius: 0.11, stroke: 1.3pt + frame-body, fill: frame-body-bg)
          line((-1.52, 0.07), (-1.38, -0.07), stroke: 1.2pt + frame-body)
          line((-1.52, -0.07), (-1.38, 0.07), stroke: 1.2pt + frame-body)
          content((-1.45, -0.25), text(weight: "bold", fill: frame-body)[$z_B$ (Abajo)])

          // --- Centro de masas (CM) ---
          circle((0, 0), radius: 0.14, fill: white, stroke: 1.3pt + ink)
          arc((0, 0.14), start: 90deg, stop: 180deg, radius: 0.14, mode: "PIE", fill: ink, stroke: none)
          arc((0, -0.14), start: 270deg, stop: 360deg, radius: 0.14, mode: "PIE", fill: ink, stroke: none)
          content((0.26, -0.20), text(size: 7.4pt, weight: "bold", fill: ink)[CM])

          // --- Helper de rotor ---
          let draw-rotor(pos, id, coord-txt, side, cw: true) = {
            let (x, y) = pos
            let col = if cw { alert } else { outer-loop }
            let bg = if cw { alert-bg } else { outer-loop-bg }

            // Disco de hélice
            circle(pos, radius: 0.34, fill: bg, stroke: (paint: col.lighten(55%), thickness: 0.8pt, dash: "dashed"))
            // Arco de sentido de giro (~250°)
            if cw {
              arc((x, y + 0.27), start: 90deg, delta: -255deg, radius: 0.27, stroke: 1.35pt + col, mark: (end: "stealth", fill: col, scale: 0.55))
            } else {
              arc((x, y + 0.27), start: 90deg, delta: 255deg, radius: 0.27, stroke: 1.35pt + col, mark: (end: "stealth", fill: col, scale: 0.55))
            }
            // Motor central + número
            circle(pos, radius: 0.13, fill: white, stroke: 1.2pt + plant)
            content(pos, text(size: 7.5pt, weight: "bold", fill: ink)[#id])

            // Etiqueta de posición
            if side == "right" {
              content((x + 0.44, y), anchor: "west", text(size: 7.4pt, fill: text-body)[#coord-txt])
            } else {
              content((x - 0.44, y), anchor: "east", text(size: 7.4pt, fill: text-body)[#coord-txt])
            }
          }

          draw-rotor(r0, "0", [$bold(r)_0 = (+0.17, +0.17)$ m], "right", cw: true)
          draw-rotor(r1, "1", [$bold(r)_1 = (+0.17, -0.17)$ m], "left", cw: false)
          draw-rotor(r2, "2", [$bold(r)_2 = (-0.17, +0.17)$ m], "right", cw: false)
          draw-rotor(r3, "3", [$bold(r)_3 = (-0.17, -0.17)$ m], "left", cw: true)
        })
      ]

      #v(4pt)
      #align(center)[
        #box(
          fill: surface,
          stroke: 0.7pt + border,
          radius: 4pt,
          inset: (x: 12pt, y: 5pt),
        )[
          #set text(size: 7.5pt)
          #grid(
            columns: (auto, auto, auto),
            column-gutter: 14pt,
            align: horizon,
            [*Par de reacción $s_i$ (guiñada):*],
            [#text(weight: "bold", fill: alert)[↻ Horario (CW)] — $s_i = -1$],
            [#text(weight: "bold", fill: outer-loop)[↺ Antihorario (CCW)] — $s_i = +1$],
          )
        ]
      ]
    ]
  )
}
