// ============================================================================
// FIG-012 (Versión creativa ilustrada CeTZ): Lógica del mixer con gráficas
// visuales de barras de los 4 rotores comparando Ruta Nominal vs. Saturación.
// ============================================================================
#import "@preview/cetz:0.4.2"
#import "../template/palette.typ": *
#import "../template/notation.typ": *

#let fig-012() = {
  set text(font: "Segoe UI", size: 7.3pt, fill: ink)

  fit-width(
    cetz.canvas(length: 1.0cm, {
      import cetz.draw: *

      // ======================================================================
      // CABECERA: ENTRADAS -> PROYECCIÓN INVERSA -> LÍMITES DE HOLGURA
      // ======================================================================
      rect((0.2, 6.25), (3.4, 7.55), radius: 0.16, fill: plant-bg, stroke: 1pt + plant)
      content((1.8, 7.18), text(size: 7.4pt, weight: "bold", fill: ink)[Entradas mixer])
      content((1.8, 6.66), text(size: 6.8pt, fill: ink)[$T$ [N] • $#tauB$ [N·m]])

      line((3.4, 6.9), (4.05, 6.9), stroke: 1pt + plant, mark: (end: "stealth", fill: plant, scale: 0.48))

      rect((4.05, 6.25), (8.75, 7.55), radius: 0.16, fill: white, stroke: 1pt + plant)
      content((6.4, 7.28), text(size: 7.3pt, weight: "bold", fill: ink)[Proyección inversa ($bold(M)^(-1)$)])
      content((6.4, 6.84), text(size: 6.4pt, fill: ink)[$T_"thrust_part" = bold(M)^(-1)[T, 0, 0, 0]^top$])
      content((6.4, 6.48), text(size: 6.4pt, fill: ink)[$T_"moment_part" = bold(M)^(-1)[0, tau_x, tau_y, tau_z]^top$])

      line((8.75, 6.9), (9.4, 6.9), stroke: 1pt + plant, mark: (end: "stealth", fill: plant, scale: 0.48))

      rect((9.4, 6.25), (14.6, 7.55), radius: 0.16, fill: frame-body-bg, stroke: 1.05pt + frame-body)
      content((12.0, 7.26), text(size: 7.3pt, weight: "bold", fill: frame-body)[Cálculo de holgura en colectivo])
      content((12.0, 6.84), text(size: 6.3pt, fill: ink)[$delta_min = max_i #h(0.1em) (T_min - T_("th", i) - T_("mom", i))$])
      content((12.0, 6.48), text(size: 6.3pt, fill: ink)[$delta_max = min_i #h(0.1em) (T_max - T_("th", i) - T_("mom", i))$])

      // ======================================================================
      // BIFURCACIÓN CENTRAL: ¿delta_max >= delta_min?
      // ======================================================================
      line((12.0, 6.25), (12.0, 5.75), (7.4, 5.75), (7.4, 5.38), stroke: 1pt + plant, mark: (end: "stealth", fill: plant, scale: 0.48))

      // Rombo de decisión compacto
      line((7.4, 5.38), (9.1, 4.92), (7.4, 4.46), (5.7, 4.92), close: true, fill: white, stroke: 1.1pt + plant)
      content((7.4, 4.92), text(size: 7.0pt, weight: "bold", fill: ink)[¿$delta_max >= delta_min$?])

      // Flecha izquierda (SÍ -> Ruta Nominal)
      line((5.7, 4.92), (3.55, 4.92), (3.55, 4.35), stroke: 1.15pt + ok, mark: (end: "stealth", fill: ok, scale: 0.5))
      content((4.65, 5.14), text(size: 7.1pt, weight: "bold", fill: ok)[SÍ (existe holgura)])

      // Flecha derecha (NO -> Ruta Saturación)
      line((9.1, 4.92), (11.25, 4.92), (11.25, 4.35), stroke: 1.15pt + disturbance, mark: (end: "stealth", fill: disturbance, scale: 0.5))
      content((10.18, 5.14), text(size: 7.1pt, weight: "bold", fill: disturbance)[NO (saturado)])

      // ======================================================================
      // RAMA IZQUIERDA: RUTA NOMINAL + GRÁFICA DE 4 ROTORES
      // ======================================================================
      rect((0.2, 1.55), (6.9, 4.35), radius: 0.18, fill: ok-bg, stroke: 1.15pt + ok)
      content((3.55, 4.05), text(size: 7.6pt, weight: "bold", fill: ok)[Ruta nominal — Conserva momentos intactos])
      content((3.55, 3.68), text(size: 6.5pt, fill: ink)[$delta = op("clip")(0, delta_min, delta_max), quad T_"req" = T_"th" + delta + T_"mom"$])

      // Mini-gráfica de barras de 4 rotores (todos dentro de [T_min, T_max])
      let nx0 = 0.75
      let ny0 = 1.98
      let nw = 5.6
      let nh = 1.38
      rect((nx0, ny0), (nx0 + nw, ny0 + nh), radius: 0.08, fill: white, stroke: 0.7pt + ok.lighten(35%))
      // Líneas T_min y T_max
      line((nx0 + 0.15, ny0 + 0.16), (nx0 + nw - 0.15, ny0 + 0.16), stroke: (paint: alert, thickness: 0.7pt, dash: "dashed"))
      line((nx0 + 0.15, ny0 + 1.18), (nx0 + nw - 0.15, ny0 + 1.18), stroke: (paint: alert, thickness: 0.7pt, dash: "dashed"))
      content((nx0 + nw - 0.45, ny0 + 1.28), text(size: 5.6pt, fill: alert)[$T_max$])
      content((nx0 + nw - 0.45, ny0 + 0.07), text(size: 5.6pt, fill: alert)[$T_min$])

      let nom-bars = (0.72, 0.98, 0.56, 0.84)
      for i in range(0, 4) {
        let bx = nx0 + 0.65 + i * 1.18
        let bh = nom-bars.at(i)
        rect((bx, ny0 + 0.16), (bx + 0.62, ny0 + 0.16 + bh), radius: 0.05, fill: ok.lighten(60%), stroke: 0.95pt + ok)
        content((bx + 0.31, ny0 - 0.18), text(size: 6.2pt, fill: muted)[$R_#i$])
      }

      // ======================================================================
      // RAMA DERECHA: RUTA DE SATURACIÓN + GRÁFICA DE 4 ROTORES RECORTADOS
      // ======================================================================
      rect((7.9, 1.55), (14.6, 4.35), radius: 0.18, fill: disturbance-bg, stroke: 1.15pt + disturbance)
      content((11.25, 4.05), text(size: 7.0pt, weight: "bold", fill: disturbance)[Ruta de saturación — Prioriza actitud ($k in [0, 1]$)])
      content((11.25, 3.68), text(size: 6.5pt, fill: ink)[$T_"target" = (T_min + T_max)/2, quad T_"req" = T_"target" + k T_"mom"$])

      // Mini-gráfica de barras: original desbordando (discontinuo rojo) vs. reescalado (ámbar)
      let sx0 = 8.45
      let sy0 = 1.98
      rect((sx0, sy0), (sx0 + nw, sy0 + nh), radius: 0.08, fill: white, stroke: 0.7pt + disturbance.lighten(35%))
      line((sx0 + 0.15, sy0 + 0.16), (sx0 + nw - 0.15, sy0 + 0.16), stroke: (paint: alert, thickness: 0.7pt, dash: "dashed"))
      line((sx0 + 0.15, sy0 + 1.18), (sx0 + nw - 0.15, sy0 + 1.18), stroke: (paint: alert, thickness: 0.7pt, dash: "dashed"))
      // Línea T_target centrada
      line((sx0 + 0.15, sy0 + 0.67), (sx0 + nw - 0.15, sy0 + 0.67), stroke: (paint: disturbance, thickness: 0.6pt, dash: "dotted"))
      content((sx0 + nw - 0.45, sy0 + 1.28), text(size: 5.6pt, fill: alert)[$T_max$])
      content((sx0 + nw - 0.52, sy0 + 0.76), text(size: 5.5pt, fill: disturbance)[$T_"target"$])

      let raw-bars = (1.30, 0.04, 1.22, 0.35)
      let scl-bars = (1.00, 0.24, 0.94, 0.46)
      for i in range(0, 4) {
        let bx = sx0 + 0.65 + i * 1.18
        // Demanda original desbordada en rojo discontinuo
        rect((bx - 0.06, sy0 + 0.16), (bx + 0.68, sy0 + 0.16 + raw-bars.at(i)), radius: 0.04, fill: none, stroke: (paint: alert.lighten(20%), thickness: 0.8pt, dash: "dashed"))
        // Empuje final escalado por k en ámbar sólido
        rect((bx, sy0 + 0.16), (bx + 0.62, sy0 + 0.16 + scl-bars.at(i)), radius: 0.05, fill: disturbance.lighten(60%), stroke: 0.95pt + disturbance)
        content((bx + 0.31, sy0 - 0.18), text(size: 6.2pt, fill: muted)[$R_#i$])
      }

      // ======================================================================
      // CONVERGENCIA FINAL: CLIP -> CONVERSIÓN OMEGA -> SALIDA
      // ======================================================================
      line((3.55, 1.55), (3.55, 1.15), (2.75, 1.15), (2.75, 0.85), stroke: 1pt + ok, mark: (end: "stealth", fill: ok, scale: 0.45))
      line((11.25, 1.55), (11.25, 1.15), (4.35, 1.15), (4.35, 0.85), stroke: 1pt + disturbance, mark: (end: "stealth", fill: disturbance, scale: 0.45))

      rect((0.6, -0.05), (5.65, 0.85), radius: 0.14, fill: alert-bg, stroke: 1pt + alert)
      content((3.12, 0.56), text(size: 7.0pt, weight: "bold", fill: alert)[Límite físico estricto])
      content((3.12, 0.20), text(size: 6.4pt, fill: ink)[$T_("req", i) = op("clip")(T_("req", i), T_min, T_max)$])

      line((5.65, 0.40), (6.25, 0.40), stroke: 1pt + plant, mark: (end: "stealth", fill: plant, scale: 0.45))

      rect((6.25, -0.05), (9.75, 0.85), radius: 0.14, fill: white, stroke: 1pt + plant)
      content((8.0, 0.56), text(size: 7.0pt, weight: "bold", fill: ink)[Velocidad de rotor])
      content((8.0, 0.20), text(size: 6.6pt, fill: ink)[$omega_i = sqrt(T_("req", i) / k_f)$])

      line((9.75, 0.40), (10.35, 0.40), stroke: 1pt + plant, mark: (end: "stealth", fill: plant, scale: 0.45))

      rect((10.35, -0.05), (14.2, 0.85), radius: 0.14, fill: plant-bg, stroke: 1.05pt + plant)
      content((12.27, 0.56), text(size: 7.0pt, weight: "bold", fill: ink)[Salidas del mixer])
      content((12.27, 0.20), text(size: 6.4pt, fill: muted)[$bold(omega)_"req"$ [rad/s] • Degradación])
    })
  )
}
