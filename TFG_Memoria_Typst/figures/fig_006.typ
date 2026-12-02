// ============================================================================
// FIG-006 (Versión creativa ilustrada CeTZ): Controlador neuronal híbrido
// con mini-red neuronal vectorial, curva de saturación en filtros de seguridad
// y silueta vectorial del cuadricóptero inclinándose en la Planta 6DOF.
// ============================================================================
#import "@preview/cetz:0.4.2"
#import "../template/palette.typ": *
#import "../template/notation.typ": *

#let fig-006() = {
  set text(font: "Segoe UI", size: 7.3pt, fill: ink)

  fit-width(
    cetz.canvas(length: 1.0cm, {
      import cetz.draw: *

      // ======================================================================
      // CONTENEDORES SEMÁNTICOS DE FONDO
      // ======================================================================
      // Superior: Lazo externo neuronal (violeta)
      rect((3.3, 4.35), (14.8, 7.15), radius: 0.22, fill: ctrl-nn-bg, stroke: 1.15pt + ctrl-nn)
      content((9.05, 7.42), text(size: 8.2pt, weight: "bold", fill: ctrl-nn)[Lazo externo neuronal (aprendizaje por imitación — Mundo $#frameW$ ENU)])

      // Inferior: Módulo clásico compartido (teal)
      rect((3.3, 0.15), (14.8, 3.35), radius: 0.22, fill: frame-body-bg, stroke: 1.15pt + frame-body)
      content((9.05, -0.15), text(size: 8.2pt, weight: "bold", fill: frame-body)[Módulo clásico compartido (protecciones, actitud FRD y asignación a rotores)])

      // ======================================================================
      // FILA SUPERIOR: ENTRADAS + MÓDULO NEURONAL ILUSTRADO
      // ======================================================================
      // Entradas observadas (ENU)
      rect((0.1, 4.95), (2.75, 6.55), radius: 0.16, fill: outer-loop-bg, stroke: 1.05pt + outer-loop)
      content((1.42, 6.18), text(size: 7.4pt, weight: "bold", fill: outer-loop)[Entradas (ENU)])
      content((1.42, 5.68), text(size: 7.4pt, fill: ink)[$#ep, #ev, bold(a)_r$])
      content((1.42, 5.24), text(size: 6.4pt, fill: muted)[9 variables])

      // Normalización + FIFO
      rect((3.65, 4.95), (6.15, 6.55), radius: 0.16, fill: white, stroke: 1pt + ctrl-nn)
      content((4.9, 6.18), text(size: 7.3pt, weight: "bold", fill: ink)[Normalización])
      content((4.9, 5.68), text(size: 6.8pt, fill: ink)[$bold(x) arrow bold(x)_"norm"$])
      content((4.9, 5.24), text(size: 6.3pt, fill: ctrl-nn)[\+ Cola FIFO ($L=20$)])

      // Red Neuronal con MINI-GRAFO DE NEURONAS VECTORIAL
      rect((6.70, 4.65), (11.30, 6.85), radius: 0.18, fill: white, stroke: 1.3pt + ctrl-nn)
      content((9.0, 6.56), text(size: 7.3pt, weight: "bold", fill: ctrl-nn)[Red neuronal (MLP / GRU / LSTM)])

      // Dibujo de red neuronal (3 -> 4 -> 4 -> 3 neuronas)
      let layers = (
        (7.45, (5.2, 5.65, 6.1)),
        (8.48, (5.05, 5.45, 5.85, 6.25)),
        (9.52, (5.05, 5.45, 5.85, 6.25)),
        (10.55, (5.2, 5.65, 6.1)),
      )
      // Conexiones
      for l in range(0, 3) {
        let (x1, ys1) = layers.at(l)
        let (x2, ys2) = layers.at(l + 1)
        for y1 in ys1 {
          for y2 in ys2 {
            line((x1, y1), (x2, y2), stroke: 0.45pt + ctrl-nn.lighten(55%))
          }
        }
      }
      // Neuronas
      for l in range(0, 4) {
        let (xl, ysl) = layers.at(l)
        let col = if l == 0 or l == 3 { outer-loop } else { ctrl-nn }
        for yl in ysl {
          circle((xl, yl), radius: 0.10, fill: white, stroke: 1pt + col)
        }
      }
      content((9.0, 4.82), text(size: 6.2pt, fill: muted)[Pesos fijados (imitación del lazo externo)])

      // Desnormalización
      rect((11.85, 4.95), (14.45, 6.55), radius: 0.16, fill: white, stroke: 1pt + ctrl-nn)
      content((13.15, 6.18), text(size: 7.3pt, weight: "bold", fill: ink)[Desnormalización])
      content((13.15, 5.68), text(size: 7.8pt, fill: ctrl-nn)[$#FdWhat$])
      content((13.15, 5.24), text(size: 6.3pt, fill: muted)[Fuerza predicha])

      // Flechas fila superior
      line((2.75, 5.75), (3.65, 5.75), stroke: 1pt + plant, mark: (end: "stealth", fill: plant, scale: 0.5))
      line((6.15, 5.75), (6.85, 5.75), stroke: 1pt + ctrl-nn, mark: (end: "stealth", fill: ctrl-nn, scale: 0.5))
      line((11.15, 5.75), (11.85, 5.75), stroke: 1pt + ctrl-nn, mark: (end: "stealth", fill: ctrl-nn, scale: 0.5))

      // Bajada a Filtros de Seguridad
      line((13.15, 4.95), (13.15, 3.05), stroke: 1.35pt + ctrl-nn, mark: (end: "stealth", fill: ctrl-nn, scale: 0.55))
      content((13.68, 3.88), text(size: 7.4pt, weight: "bold", fill: ctrl-nn)[$#FdWhat$])

      // ======================================================================
      // FILA INFERIOR (DERECHA -> IZQUIERDA): FILTROS -> CONVERSIÓN -> PD -> MIXER -> PLANTA
      // ======================================================================
      // 1. Filtros de seguridad con MINI-CURVA DE SATURACIÓN
      rect((11.45, 1.05), (14.65, 3.05), radius: 0.16, fill: disturbance-bg, stroke: 1.05pt + disturbance)
      content((13.05, 2.78), text(size: 7.2pt, weight: "bold", fill: disturbance)[Filtros de seguridad])
      // Mini gráfica de saturación (rampa lineal + mesetas planas)
      let gx = 11.65
      let gy = 1.28
      line((gx, gy + 0.52), (gx + 0.92, gy + 0.52), stroke: 0.45pt + muted)
      line((gx + 0.46, gy), (gx + 0.46, gy + 1.05), stroke: 0.45pt + muted)
      line((gx + 0.05, gy + 0.15), (gx + 0.25, gy + 0.15), (gx + 0.67, gy + 0.90), (gx + 0.87, gy + 0.90), stroke: 1.3pt + alert)
      // Reglas al lado
      content((12.70, 2.22), anchor: "west", text(size: 5.9pt, fill: ink)[• $norm(bold(F)) <= 2.5 m g$])
      content((12.70, 1.82), anchor: "west", text(size: 5.9pt, fill: ink)[• Inclinación máx.])
      content((12.70, 1.42), anchor: "west", text(size: 5.9pt, fill: ink)[• $F_z >= 0.2 m g$])

      // 2. Conversión fuerza–actitud
      rect((8.80, 1.15), (10.85, 2.95), radius: 0.16, fill: white, stroke: 1pt + disturbance)
      content((9.82, 2.58), text(size: 7.1pt, weight: "bold", fill: ink)[Conversión])
      content((9.82, 2.18), text(size: 7.1pt, weight: "bold", fill: ink)[fuerza--actitud])
      content((9.82, 1.62), text(size: 6.2pt, fill: disturbance)[$#FdW arrow (T, #quatWBd)$])

      // 3. Lazo interno PD actitud (FRD)
      rect((6.25, 1.15), (8.15, 2.95), radius: 0.16, fill: white, stroke: 1.05pt + frame-body)
      content((7.2, 2.52), text(size: 7.2pt, weight: "bold", fill: frame-body)[Lazo interno])
      content((7.2, 2.02), text(size: 6.8pt, fill: ink)[PD de actitud])
      content((7.2, 1.52), text(size: 6.3pt, fill: muted)[Marco $#frameB$ (FRD)])

      // 4. Mixer
      rect((3.65, 1.15), (5.55, 2.95), radius: 0.16, fill: plant-bg, stroke: 1pt + plant)
      content((4.6, 2.48), text(size: 7.2pt, weight: "bold", fill: ink)[Mixer])
      content((4.6, 1.98), text(size: 6.6pt, fill: muted)[Asignación])
      content((4.6, 1.58), text(size: 6.6pt, fill: muted)[y saturación])

      // Flechas fila inferior
      line((11.55, 2.05), (10.85, 2.05), stroke: 1pt + plant, mark: (end: "stealth", fill: plant, scale: 0.5))
      content((11.2, 2.34), text(size: 6.6pt, fill: ink)[$#FdW$])
      line((8.85, 2.05), (8.15, 2.05), stroke: 1pt + plant, mark: (end: "stealth", fill: plant, scale: 0.5))
      content((8.5, 2.34), text(size: 6.6pt, fill: ink)[$#quatWBd$])
      line((6.25, 2.05), (5.55, 2.05), stroke: 1pt + plant, mark: (end: "stealth", fill: plant, scale: 0.5))
      content((5.9, 2.34), text(size: 6.6pt, fill: ink)[$#tauB$])

      // Bus de empuje colectivo T (limpiamente dentro del contenedor teal)
      line((9.85, 1.15), (9.85, 0.58), (4.6, 0.58), (4.6, 1.15),
        stroke: 1pt + disturbance, mark: (end: "stealth", fill: disturbance, scale: 0.5))
      content((7.2, 0.78), text(size: 6.8pt, weight: "bold", fill: disturbance)[Empuje colectivo $T$ [N]])

      // ======================================================================
      // PLANTA 6DOF CON SILUETA VECTORIAL DEL CUADRICÓPTERO INCLINÁNDOSE
      // ======================================================================
      rect((0.1, 0.65), (2.75, 3.25), radius: 0.18, fill: rgb("#e2e8f0"), stroke: 1.2pt + plant)
      content((1.42, 2.95), text(size: 7.4pt, weight: "bold", fill: ink)[Planta 6DOF])

      // Silueta del dron inclinado ~18° en el centro del bloque
      let dx = 1.42
      let dy = 1.82
      // Cuerpo inclinado
      line((dx - 0.72, dy - 0.22), (dx + 0.72, dy + 0.22), stroke: 2.2pt + plant)
      rect((dx - 0.22, dy - 0.1), (dx + 0.22, dy + 0.1), radius: 0.05, fill: plant, stroke: none)
      // Hélices
      line((dx - 0.92, dy - 0.12), (dx - 0.52, dy - 0.0), stroke: 1.4pt + frame-body)
      line((dx + 0.52, dy + 0.28), (dx + 0.92, dy + 0.40), stroke: 1.4pt + frame-body)
      // Vector empuje T (perpendicular al chasis, inclinado)
      line((dx, dy), (dx - 0.26, dy + 0.78), stroke: 1.4pt + outer-loop, mark: (end: "stealth", fill: outer-loop, scale: 0.48))
      content((dx - 0.46, dy + 0.65), text(size: 6.8pt, weight: "bold", fill: outer-loop)[$T$])
      // Vector gravedad mg hacia abajo
      line((dx, dy), (dx, dy - 0.62), stroke: 1.1pt + alert, mark: (end: "stealth", fill: alert, scale: 0.45))
      content((dx + 0.34, dy - 0.48), text(size: 6.4pt, fill: alert)[$m bold(g)$])
      content((1.42, 0.92), text(size: 6.2pt, fill: muted)[RK4 • Rotores • Viento])

      // Flecha Mixer -> Planta
      line((3.65, 2.05), (2.75, 2.05), stroke: 1pt + plant, mark: (end: "stealth", fill: plant, scale: 0.5))
      content((3.2, 2.34), text(size: 6.6pt, fill: ink)[$bold(omega)_"req"$])

      // ======================================================================
      // REALIMENTACIONES (SIN CRUCES)
      // ======================================================================
      // 1. Posición/velocidad (ENU) -> Entradas
      line((1.1, 3.25), (1.1, 4.95), stroke: (paint: outer-loop, thickness: 1pt, dash: "dashed"), mark: (end: "stealth", fill: outer-loop, scale: 0.5))
      content((0.52, 4.10), text(size: 6.7pt, fill: outer-loop)[$#posW$\ $#velW$])

      // 2. Actitud (FRD) -> Lazo interno
      line((1.85, 3.25), (1.85, 3.85), (7.2, 3.85), (7.2, 2.95),
        stroke: (paint: frame-body, thickness: 1pt, dash: "dashed"), mark: (end: "stealth", fill: frame-body, scale: 0.5))
      content((4.55, 4.06), text(size: 6.8pt, fill: frame-body)[Actitud $#quatWB$, vel. angular $#omegaB$])
    })
  )
}
