// ============================================================================
// FIG-004 (Versión creativa ilustrada CeTZ): Control clásico PD en cascada
// Gemelo visual de FIG-006: Lazo externo ENU (azul), Frontera de sustitución,
// Conversión (ámbar), Lazo interno FRD (teal), Mixer y Planta 6DOF ilustrada.
// ============================================================================
#import "@preview/cetz:0.4.2"
#import "../template/palette.typ": *
#import "../template/notation.typ": *

#let fig-004() = {
  set text(font: "Segoe UI", size: 7.2pt, fill: ink)

  fit-width(
    cetz.canvas(length: 1.0cm, {
      import cetz.draw: *

      // ======================================================================
      // CONTENEDORES SEMÁNTICOS DE FONDO
      // ======================================================================
      // Lazo externo ENU (azul)
      rect((0.1, 1.45), (5.35, 4.15), radius: 0.2, fill: outer-loop-bg, stroke: 1.15pt + outer-loop)
      content((3.15, 4.42), text(size: 7.3pt, weight: "bold", fill: outer-loop)[Lazo externo (posición) — Mundo $#frameW$])

      // Frontera de sustitución neuronal (línea vertical violeta discontinua)
      line((5.85, 0.75), (5.85, 4.65), stroke: (paint: ctrl-nn, thickness: 1.1pt, dash: "dashed"))
      rect((4.88, 4.68), (6.82, 5.12), radius: 0.1, fill: ctrl-nn-bg, stroke: 0.8pt + ctrl-nn)
      content((5.85, 4.90), text(size: 6.2pt, weight: "bold", fill: ctrl-nn)[Frontera neuronal])

      // Lazo interno FRD (teal)
      rect((8.55, 1.45), (13.35, 4.15), radius: 0.2, fill: frame-body-bg, stroke: 1.15pt + frame-body)
      content((10.95, 4.42), text(size: 7.8pt, weight: "bold", fill: frame-body)[Lazo interno (actitud) — Cuerpo $#frameB$ (FRD)])

      // ======================================================================
      // CADENA DIRECTA (y = 2.8)
      // ======================================================================
      let yc = 2.8

      // Sumador posición
      circle((0.7, yc), radius: 0.28, fill: white, stroke: 1pt + ink)
      content((0.7, yc), text(size: 9pt, weight: "bold")[$+$])
      content((0.7, 4.78), text(size: 6.6pt, fill: ink)[Ref. $bold(p)_r, bold(v)_r$])
      line((0.7, 4.55), (0.7, yc + 0.28), stroke: 0.9pt + plant, mark: (end: "stealth", fill: plant, scale: 0.45))

      // PD de Posición con mini-curva de respuesta amortiguada
      rect((1.55, 1.85), (4.05, 3.75), radius: 0.15, fill: white, stroke: 1.1pt + ctrl-pd)
      content((2.8, 3.48), text(size: 7.2pt, weight: "bold", fill: ctrl-pd)[PD de posición])
      content((2.8, 3.05), text(size: 6.6pt, fill: ink)[$#Kpp dot.o #ep + #Kdp dot.o #ev$])
      // Mini gráfica de respuesta amortiguada (referencia punteada + curva azul)
      let px = 2.15
      let py = 2.02
      line((px, py + 0.62), (px + 1.3, py + 0.62), stroke: (paint: muted, thickness: 0.6pt, dash: "dashed"))
      line((px, py), (px + 1.3, py), stroke: 0.5pt + border)
      let resp = ()
      for j in range(0, 21) {
        let u = j / 20.0
        let val = 0.62 * (1.0 - calc.exp(-4.5 * u) * (calc.cos(6.0 * u) + 0.4 * calc.sin(6.0 * u)))
        resp.push((px + u * 1.3, py + val))
      }
      line(..resp, stroke: 1.2pt + ctrl-pd)

      // Sumador aceleración / gravedad
      circle((4.85, yc), radius: 0.28, fill: white, stroke: 1pt + ink)
      content((4.85, yc), text(size: 9pt, weight: "bold")[$+$])
      content((4.85, 3.88), text(size: 6.3pt, fill: ink)[Prealim. $bold(a)_r$])
      line((4.85, 3.68), (4.85, yc + 0.28), stroke: 0.85pt + plant, mark: (end: "stealth", fill: plant, scale: 0.42))
      content((4.85, 1.05), text(size: 6.3pt, fill: ink)[Comp. $-m bold(g)$])
      line((4.85, 1.26), (4.85, yc - 0.28), stroke: 0.85pt + plant, mark: (end: "stealth", fill: plant, scale: 0.42))

      // Flechas lazo externo
      line((0.98, yc), (1.55, yc), stroke: 0.95pt + plant, mark: (end: "stealth", fill: plant, scale: 0.45))
      content((1.26, yc + 0.28), text(size: 6.2pt)[$#ep, #ev$])
      line((4.05, yc), (4.57, yc), stroke: 0.95pt + plant, mark: (end: "stealth", fill: plant, scale: 0.45))

      // Señal clave F_{d,W} cruzando la frontera neuronal
      line((5.13, yc), (6.35, yc), stroke: 1.45pt + outer-loop, mark: (end: "stealth", fill: outer-loop, scale: 0.52))
      content((5.85, yc + 0.34), text(size: 6.8pt, weight: "bold", fill: outer-loop)[$#FdW$ [N]])

      // Conversión Fuerza–Actitud (ámbar)
      rect((6.35, 1.9), (8.25, 3.7), radius: 0.15, fill: disturbance-bg, stroke: 1.05pt + disturbance)
      content((7.3, 3.40), text(size: 6.9pt, weight: "bold", fill: disturbance)[Conversión])
      content((7.3, 3.04), text(size: 6.9pt, weight: "bold", fill: disturbance)[fuerza--actitud])
      content((7.3, 2.38), text(size: 5.8pt, fill: ink)[$#FdW arrow (T, #quatWBd)$])
      content((7.3, 4.32), text(size: 6.4pt, fill: ink)[Guiñada $psi_r$])
      line((7.3, 4.12), (7.3, 3.7), stroke: 0.85pt + plant, mark: (end: "stealth", fill: plant, scale: 0.42))

      // Flecha Conversión -> Sumador actitud
      line((8.25, yc), (8.92, yc), stroke: 0.95pt + plant, mark: (end: "stealth", fill: plant, scale: 0.45))
      content((8.58, yc + 0.30), text(size: 6.2pt)[$#quatWBd$])

      // Sumador actitud
      circle((9.2, yc), radius: 0.28, fill: white, stroke: 1pt + ink)
      content((9.2, yc), text(size: 9pt, weight: "bold")[$+$])

      // PD de Actitud (FRD)
      rect((9.90, 2.0), (12.20, 3.6), radius: 0.15, fill: white, stroke: 1.05pt + frame-body)
      content((11.05, 3.22), text(size: 7.1pt, weight: "bold", fill: frame-body)[PD de actitud])
      content((11.05, 2.55), text(size: 5.9pt, fill: ink)[$#Kpa dot.o #eq - #Kda dot.o #omegaB$])

      // Sumador giroscópico
      circle((12.85, yc), radius: 0.28, fill: white, stroke: 1pt + ink)
      content((12.85, yc), text(size: 9pt, weight: "bold")[$+$])
      content((12.85, 3.88), text(size: 6.1pt, fill: ink)[$#omegaB times #IB #omegaB$])
      line((12.85, 3.68), (12.85, yc + 0.28), stroke: 0.85pt + plant, mark: (end: "stealth", fill: plant, scale: 0.42))
      content((12.85, 1.05), text(size: 6.2pt, fill: disturbance)[Sat. $bold(tau)_max$])
      line((12.85, yc - 0.28), (12.85, 1.25), stroke: (paint: disturbance, thickness: 0.85pt, dash: "dashed"), mark: (end: "stealth", fill: disturbance, scale: 0.42))

      // Flechas lazo interno
      line((9.48, yc), (9.95, yc), stroke: 0.95pt + plant, mark: (end: "stealth", fill: plant, scale: 0.45))
      content((9.72, yc + 0.28), text(size: 6.2pt)[$#eq$])
      line((12.15, yc), (12.57, yc), stroke: 0.95pt + plant, mark: (end: "stealth", fill: plant, scale: 0.45))

      // Mixer
      rect((13.95, 2.0), (15.35, 3.6), radius: 0.15, fill: plant-bg, stroke: 1pt + plant)
      content((14.65, 3.12), text(size: 7.1pt, weight: "bold", fill: ink)[Mixer])
      content((14.65, 2.52), text(size: 6.2pt, fill: muted)[Rotores])
      line((13.13, yc), (13.95, yc), stroke: 0.95pt + plant, mark: (end: "stealth", fill: plant, scale: 0.45))
      content((13.55, yc + 0.30), text(size: 6.2pt)[$#tauB$])

      // Planta 6DOF con SILUETA VECTORIAL DEL CUADRICÓPTERO (gemela de FIG-006)
      rect((16.05, 1.55), (18.45, 4.05), radius: 0.18, fill: rgb("#e2e8f0"), stroke: 1.2pt + plant)
      content((17.25, 3.78), text(size: 7.2pt, weight: "bold", fill: ink)[Planta 6DOF])
      let dx = 17.25
      let dy = 2.72
      line((dx - 0.65, dy - 0.20), (dx + 0.65, dy + 0.20), stroke: 2.1pt + plant)
      rect((dx - 0.20, dy - 0.09), (dx + 0.20, dy + 0.09), radius: 0.04, fill: plant, stroke: none)
      line((dx - 0.85, dy - 0.10), (dx - 0.48, dy + 0.01), stroke: 1.3pt + frame-body)
      line((dx + 0.48, dy + 0.26), (dx + 0.85, dy + 0.37), stroke: 1.3pt + frame-body)
      line((dx, dy), (dx - 0.24, dy + 0.72), stroke: 1.35pt + outer-loop, mark: (end: "stealth", fill: outer-loop, scale: 0.45))
      content((dx - 0.42, dy + 0.58), text(size: 6.5pt, weight: "bold", fill: outer-loop)[$T$])
      line((dx, dy), (dx, dy - 0.58), stroke: 1.05pt + alert, mark: (end: "stealth", fill: alert, scale: 0.42))
      content((dx + 0.32, dy - 0.44), text(size: 6.1pt, fill: alert)[$m bold(g)$])
      content((17.25, 1.80), text(size: 6.0pt, fill: muted)[RK4 • Física])

      line((15.35, yc), (16.05, yc), stroke: 0.95pt + plant, mark: (end: "stealth", fill: plant, scale: 0.45))
      content((15.70, yc + 0.30), text(size: 6.1pt)[$bold(omega)_"req"$])

      // ======================================================================
      // EMPUJE COLECTIVO Y REALIMENTACIONES
      // ======================================================================
      // Empuje colectivo T: Conversión -> Mixer
      line((7.3, 1.9), (7.3, 0.55), (14.65, 0.55), (14.65, 2.0),
        stroke: 1pt + disturbance, mark: (end: "stealth", fill: disturbance, scale: 0.48))
      content((10.95, 0.76), text(size: 6.6pt, weight: "bold", fill: disturbance)[Empuje colectivo $T$ [N]])

      // Realimentación actitud (superior, bucle corto FRD)
      line((17.25, 4.05), (17.25, 5.45), (9.2, 5.45), (9.2, yc + 0.28),
        stroke: (paint: frame-body, thickness: 1pt, dash: "dashed"), mark: (end: "stealth", fill: frame-body, scale: 0.48))
      content((13.2, 5.66), text(size: 6.7pt, fill: frame-body)[Actitud $#quatWB$, velocidad angular $#omegaB$])

      // Realimentación posición (inferior, bucle largo ENU)
      line((17.25, 1.55), (17.25, -0.05), (0.7, -0.05), (0.7, yc - 0.28),
        stroke: (paint: outer-loop, thickness: 1pt, dash: "dashed"), mark: (end: "stealth", fill: outer-loop, scale: 0.48))
      content((9.0, -0.28), text(size: 6.7pt, fill: outer-loop)[Posición $#posW$, velocidad $#velW$])
    })
  )
}
