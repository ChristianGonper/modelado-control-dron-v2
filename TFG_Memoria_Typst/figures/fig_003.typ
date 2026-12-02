// ============================================================================
// FIG-003 (Versión creativa CeTZ): Cronograma multirate real (100 / 50 / 10 Hz)
// + flujo cerrado sincronizado de datos.
// ============================================================================
#import "@preview/cetz:0.4.2"
#import "../template/palette.typ": *
#import "../template/notation.typ": *

#let fig-003() = {
  set text(font: "Segoe UI", size: 7.4pt, fill: ink)

  fit-width(
    cetz.canvas(length: 1.0cm, {
      import cetz.draw: *

      // ======================================================================
      // PARTE SUPERIOR: CRONOGRAMA DE SEÑALES MULTIRATE (t = 0.00 -> 0.10 s)
      // ======================================================================
      let x0 = 3.2
      let x1 = 14.2
      let dx = (x1 - x0) / 10.0   // 1.1 cm por cada 0.01 s

      // Título del cronograma
      content((8.7, 7.65), text(size: 8.6pt, weight: "bold", fill: ink)[Sincronización temporal multirate en una ventana de $0.10 #h(0.15em) upright("s")$ (relación 10 : 5 : 1)])

      // Fondos de las 3 bandas temporales
      rect((0.0, 5.45), (14.6, 7.2), radius: 0.18, fill: outer-loop-bg, stroke: 0.8pt + outer-loop.lighten(35%))
      rect((0.0, 3.45), (14.6, 5.2), radius: 0.18, fill: frame-body-bg, stroke: 0.8pt + frame-body.lighten(35%))
      rect((0.0, 1.95), (14.6, 3.2), radius: 0.18, fill: disturbance-bg, stroke: 0.8pt + disturbance.lighten(35%))

      // Rejilla vertical cada 0.01 s (10 pasos de física)
      for i in range(0, 11) {
        let xi = x0 + i * dx
        let is-tel = (i == 0 or i == 10)
        let is-ctrl = (calc.rem(i, 2) == 0)
        let st = if is-tel {
          (paint: disturbance.lighten(25%), thickness: 0.7pt, dash: "dashed")
        } else if is-ctrl {
          (paint: outer-loop.lighten(50%), thickness: 0.5pt, dash: "dotted")
        } else {
          (paint: border, thickness: 0.4pt, dash: "dotted")
        }
        line((xi, 1.95), (xi, 7.2), stroke: st)
        // Etiqueta de tiempo en el eje inferior del cronograma
        let t-lbl = if i == 0 { "0.00" } else if i == 10 { "0.10" } else { "0.0" + str(i) }
        content((xi, 1.68), text(size: 6.4pt, fill: muted)[#t-lbl])
      }
      content((14.45, 1.68), anchor: "west", text(size: 6.6pt, weight: "bold", fill: muted)[$t$ [s]])

      // --- BANDA 1: CONTROL 50 Hz (Escalón ZOH real) ---
      content((0.22, 6.65), anchor: "west", text(size: 7.6pt, weight: "bold", fill: outer-loop)[Control (ZOH)])
      content((0.22, 6.22), anchor: "west", text(size: 6.8pt, fill: muted)[$f_"ctrl" = 50 #h(0.15em) upright("Hz")$])
      content((0.22, 5.82), anchor: "west", text(size: 6.8pt, fill: muted)[$T_c = 0.02 #h(0.15em) upright("s")$])

      // Señal escalonada ZOH (5 escalones de 0.02 s)
      let zoh-vals = (5.85, 6.42, 6.82, 6.52, 6.08, 6.32)
      for k in range(0, 5) {
        let xa = x0 + (2 * k) * dx
        let xb = x0 + (2 * k + 2) * dx
        let ya = zoh-vals.at(k)
        let yb = zoh-vals.at(k + 1)
        // Meseta ZOH en rojo sobrio (consigna retenida)
        line((xa, ya), (xb, ya), stroke: 1.7pt + alert)
        // Salto vertical al nuevo cálculo de control
        line((xb, ya), (xb, yb), stroke: (paint: alert, thickness: 1pt, dash: "dashed"))
        // Punto de actualización de control
        circle((xa, ya), radius: 0.09, fill: outer-loop, stroke: 0.8pt + white)
      }
      circle((x1, zoh-vals.at(5)), radius: 0.09, fill: outer-loop, stroke: 0.8pt + white)
      content((x0 + 3.0 * dx, 7.0), text(size: 6.4pt, weight: "bold", fill: alert)[Consigna $bold(omega)_"req"$ retenida (ZOH)])

      // --- BANDA 2: FÍSICA 100 Hz (Curva suave + pasos RK4) ---
      content((0.22, 4.65), anchor: "west", text(size: 7.6pt, weight: "bold", fill: frame-body)[Física (RK4)])
      content((0.22, 4.22), anchor: "west", text(size: 6.8pt, fill: muted)[$f_"phys" = 100 #h(0.15em) upright("Hz")$])
      content((0.22, 3.82), anchor: "west", text(size: 6.8pt, fill: muted)[$T_p = 0.01 #h(0.15em) upright("s")$])

      // Curva suave continua de estado físico (20 puntos interpolados)
      let phys-pts = ()
      for j in range(0, 41) {
        let u = j / 4.0 // 0 .. 10
        let xp = x0 + u * dx
        let yp = 4.25 + 0.58 * calc.sin(u * 0.58) - 0.14 * calc.cos(u * 1.15)
        phys-pts.push((xp, yp))
      }
      line(..phys-pts, stroke: 1.6pt + frame-body)

      // Puntos discretos RK4 cada 0.01 s
      for i in range(0, 11) {
        let xp = x0 + i * dx
        let yp = 4.25 + 0.58 * calc.sin(i * 0.58) - 0.14 * calc.cos(i * 1.15)
        circle((xp, yp), radius: 0.075, fill: white, stroke: 1.2pt + frame-body)
      }
      content((x0 + 7.2 * dx, 4.92), text(size: 6.4pt, style: "italic", fill: frame-body)[Integración de cuerpo rígido + lag de rotores])

      // --- BANDA 3: TELEMETRÍA 10 Hz (Impulsos de muestreo) ---
      content((0.22, 2.82), anchor: "west", text(size: 7.6pt, weight: "bold", fill: disturbance)[Telemetría])
      content((0.22, 2.35), anchor: "west", text(size: 6.8pt, fill: muted)[$f_"tel" = 10 #h(0.15em) upright("Hz"), #h(0.2em) T_t = 0.1 #h(0.15em) upright("s")$])

      line((x0, 2.25), (x1, 2.25), stroke: 0.7pt + disturbance.lighten(30%))
      for idx in (0, 10) {
        let xt = x0 + idx * dx
        line((xt, 2.25), (xt, 2.9), stroke: 1.6pt + disturbance)
        circle((xt, 2.9), radius: 0.10, fill: disturbance, stroke: 0.8pt + white)
      }
      content((x0 + 5.0 * dx, 2.62), text(size: 6.6pt, fill: disturbance)[Instantánea guardada en `telemetry.json` cada 10 pasos físicos (5 de control)])

      // ======================================================================
      // PARTE INFERIOR: FLUJO DE DATOS EN BUCLE CERRADO
      // ======================================================================
      let yb = 0.35
      let h = 0.95
      let draw-blk(cx, w, title, sub, stroke-c, fill-c) = {
        rect((cx - w / 2, yb - h / 2), (cx + w / 2, yb + h / 2), radius: 0.14, fill: fill-c, stroke: 1pt + stroke-c)
        content((cx, yb + 0.17), text(size: 7.1pt, weight: "bold", fill: ink)[#title])
        content((cx, yb - 0.18), text(size: 6.3pt, fill: muted)[#sub])
      }

      draw-blk(1.5, 2.8, "Ref. + Observación", [$bold(p)_r, bold(v)_r$ + ruido], outer-loop, outer-loop-bg)
      draw-blk(5.0, 2.9, "Controlador (50 Hz)", [PD o Neuronal → $T, #tauB$], outer-loop, white)
      draw-blk(8.4, 2.5, "Mixer + ZOH", [$bold(omega)_"req"$ retenida], alert, alert-bg)
      draw-blk(11.6, 2.7, "Planta RK4 (100 Hz)", [Rotores + 6DOF], frame-body, frame-body-bg)
      draw-blk(13.9, 1.4, "Log", [10 Hz], disturbance, disturbance-bg)

      // Flechas de la cadena inferior
      line((2.9, yb), (3.55, yb), stroke: 1pt + plant, mark: (end: "stealth", fill: plant, scale: 0.5))
      line((6.45, yb), (7.15, yb), stroke: 1pt + plant, mark: (end: "stealth", fill: plant, scale: 0.5))
      line((9.65, yb), (10.25, yb), stroke: 1.1pt + alert, mark: (end: "stealth", fill: alert, scale: 0.5))
      line((12.95, yb), (13.2, yb), stroke: (paint: disturbance, thickness: 1pt, dash: "dashed"), mark: (end: "stealth", fill: disturbance, scale: 0.45))

      // Realimentación de estado real (Planta -> Observación)
      line((11.6, yb - h / 2), (11.6, -0.58), (1.5, -0.58), (1.5, yb - h / 2),
        stroke: (paint: outer-loop, thickness: 0.95pt, dash: "dashed"),
        mark: (end: "stealth", fill: outer-loop, scale: 0.5))
      content((6.55, -0.78), text(size: 6.6pt, style: "italic", fill: outer-loop)[Realimentación de estado real $#posW, #velW, #quatWB, #omegaB$])
    })
  )
}
