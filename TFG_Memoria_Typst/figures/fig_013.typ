// ============================================================================
// FIG-013 (Versión creativa CeTZ): Señal temporal real + ventana deslizante
// móvil (L = 20, 0.40 s) + proyección a tensor 3D [1, 20, 9] -> GRU/LSTM.
// ============================================================================
#import "@preview/cetz:0.4.2"
#import "../template/palette.typ": *
#import "../template/notation.typ": *

#let fig-013() = {
  set text(font: "Segoe UI", size: 7.4pt, fill: ink)

  fit-width(
    cetz.canvas(length: 1.0cm, {
      import cetz.draw: *

      // ======================================================================
      // PANEL SUPERIOR: SEÑAL TEMPORAL REAL CON VENTANA DESLIZANTE (L = 20)
      // ======================================================================
      rect((0.0, 3.3), (14.8, 7.6), radius: 0.2, fill: surface, stroke: 0.8pt + border)
      content((7.4, 7.28), text(size: 8.5pt, weight: "bold", fill: outer-loop)[Ventana temporal deslizante sobre entradas normalizadas ($L = 20$ muestras, $0.40 #h(0.15em) upright("s")$)])

      // Eje temporal
      let sx0 = 1.0
      let sx1 = 13.8
      let sy0 = 4.25
      line((sx0, sy0), (sx1, sy0), stroke: 0.8pt + muted, mark: (end: "stealth", fill: muted, scale: 0.5))
      content((14.25, sy0), text(size: 7pt, fill: muted)[$k$])

      // Ventana anterior (k - 1) en contorno discontinuo tenue
      let w-prev-l = 4.1
      let w-prev-r = 10.6
      rect((w-prev-l, 4.05), (w-prev-r, 6.75), radius: 0.14, fill: none, stroke: (paint: muted.lighten(30%), thickness: 0.8pt, dash: "dashed"))
      content((w-prev-l + 0.55, 6.95), text(size: 6.3pt, style: "italic", fill: muted)[Ventana en $k-1$])

      // Ventana activa actual (k): de k-19 a k
      let w-cur-l = 4.75
      let w-cur-r = 11.25
      rect((w-cur-l, 4.05), (w-cur-r, 6.75), radius: 0.14, fill: rgb("#2563eb14"), stroke: 1.3pt + outer-loop)
      content((8.55, 6.95), text(size: 7.1pt, weight: "bold", fill: outer-loop)[Ventana activa en $k$: $[bold(x)_(k-19), dots, bold(x)_k]$])

      // 3 curvas de canales representativos (e_p, e_v, a_r)
      let c1 = ()
      let c2 = ()
      let c3 = ()
      for j in range(0, 61) {
        let x = sx0 + 0.3 + j * 0.2
        let u = j * 0.16
        c1.push((x, 5.55 + 0.72 * calc.sin(u * 0.85) + 0.18 * calc.cos(u * 2.0)))
        c2.push((x, 5.35 + 0.52 * calc.cos(u * 0.75 + 0.6)))
        c3.push((x, 5.05 + 0.38 * calc.sin(u * 1.15 - 0.5)))
      }
      line(..c3, stroke: 0.9pt + disturbance.lighten(25%))
      line(..c2, stroke: 1.0pt + frame-body.lighten(15%))
      line(..c1, stroke: 1.5pt + outer-loop)

      // Leyenda mini de canales arriba a la derecha
      content((12.95, 6.55), text(size: 6.4pt, fill: outer-loop)[— $bold(e)_p$])
      content((12.95, 6.22), text(size: 6.4pt, fill: frame-body)[— $bold(e)_v$])
      content((12.95, 5.89), text(size: 6.4pt, fill: disturbance)[— $bold(a)_r$])

      // Muestra descartada (k-20) en rojo sobrio
      let x-drop = 4.35
      let y-drop = 5.55 + 0.72 * calc.sin(((x-drop - 1.3) / 0.2) * 0.16 * 0.85) + 0.18 * calc.cos(((x-drop - 1.3) / 0.2) * 0.16 * 2.0)
      circle((x-drop, y-drop), radius: 0.11, fill: alert-bg, stroke: 1.2pt + alert)
      line((x-drop, 4.05), (x-drop, 3.68), stroke: 1pt + alert, mark: (end: "stealth", fill: alert, scale: 0.45))
      content((x-drop, 3.50), text(size: 6.6pt, weight: "bold", fill: alert)[Descarte FIFO ($bold(x)_(k-20)$)])

      // Nueva muestra (k) en azul brillante
      let x-new = 11.15
      let y-new = 5.55 + 0.72 * calc.sin(((x-new - 1.3) / 0.2) * 0.16 * 0.85) + 0.18 * calc.cos(((x-new - 1.3) / 0.2) * 0.16 * 2.0)
      circle((x-new, y-new), radius: 0.11, fill: outer-loop, stroke: 0.8pt + white)
      line((x-new, 3.62), (x-new, 4.05), stroke: 1pt + outer-loop, mark: (end: "stealth", fill: outer-loop, scale: 0.45))
      content((x-new + 0.3, 3.48), text(size: 6.6pt, weight: "bold", fill: outer-loop)[Nueva muestra $bold(x)_k$])

      // Mini-callout de arranque (k = 0) a la izquierda
      rect((0.35, 4.55), (3.45, 6.45), radius: 0.14, fill: disturbance-bg, stroke: (paint: disturbance, thickness: 0.9pt, dash: "dashed"))
      content((1.9, 6.18), text(size: 6.8pt, weight: "bold", fill: disturbance)[Arranque ($k = 0$)])
      content((1.9, 5.45), align(center)[#text(size: 6.3pt, fill: text-body)[Sin historial previo:\ relleno izquierdo con\ 20 réplicas de $bold(x)_0$]])
      // Mini barras de padding
      for p in range(0, 5) {
        rect((0.68 + p * 0.48, 4.72), (1.06 + p * 0.48, 5.02), radius: 0.05, fill: white, stroke: 0.7pt + disturbance)
        content((0.87 + p * 0.48, 4.87), text(size: 5.8pt, fill: disturbance)[$x_0$])
      }

      // ======================================================================
      // CONO DE PROYECCIÓN: VENTANA -> TENSOR 3D [1, 20, 9]
      // ======================================================================
      line((w-cur-l, 4.05), (3.1, 2.35), stroke: (paint: ctrl-nn.lighten(25%), thickness: 0.85pt, dash: "dashed"))
      line((w-cur-r, 4.05), (5.55, 2.35), stroke: (paint: ctrl-nn.lighten(25%), thickness: 0.85pt, dash: "dashed"))

      // ======================================================================
      // PANEL INFERIOR: TENSOR 3D -> MODELO GRU/LSTM -> FUERZA PREDICHA
      // ======================================================================
      // 1. Tensor 3D isométrico [B=1, L=20, D=9]
      let tx = 3.1
      let ty = 0.7
      let tw = 2.45
      let th = 1.45
      let ox = 0.48
      let oy = 0.38
      // Cara superior
      line((tx, ty + th), (tx + ox, ty + th + oy), (tx + tw + ox, ty + th + oy), (tx + tw, ty + th), close: true, fill: ctrl-nn-bg, stroke: 0.9pt + ctrl-nn)
      // Cara derecha
      line((tx + tw, ty), (tx + tw + ox, ty + oy), (tx + tw + ox, ty + th + oy), (tx + tw, ty + th), close: true, fill: ctrl-nn.lighten(75%), stroke: 0.9pt + ctrl-nn)
      // Cara frontal con rejilla de pasos
      rect((tx, ty), (tx + tw, ty + th), fill: white, stroke: 1.1pt + ctrl-nn)
      for s in range(1, 5) {
        line((tx + s * (tw / 5.0), ty), (tx + s * (tw / 5.0), ty + th), stroke: 0.4pt + ctrl-nn.lighten(60%))
      }
      content((tx + tw / 2, ty + th / 2 + 0.18), text(size: 7.3pt, weight: "bold", fill: ctrl-nn)[Tensor FIFO])
      content((tx + tw / 2, ty + th / 2 - 0.22), text(size: 7pt, fill: ink)[$[1, 20, 9]$])
      content((tx + tw / 2, ty - 0.28), text(size: 6.4pt, fill: muted)[$L = 20$ pasos])
      content((tx - 0.45, ty + th / 2), text(size: 6.4pt, fill: muted)[$D = 9$])

      // Flecha Tensor -> Modelo
      line((tx + tw + ox + 0.15, 1.45), (7.15, 1.45), stroke: 1.2pt + ctrl-nn, mark: (end: "stealth", fill: ctrl-nn, scale: 0.55))

      // 2. Bloque Modelo GRU / LSTM con mini icono de celdas encadenadas
      rect((7.2, 0.55), (10.85, 2.35), radius: 0.18, fill: ctrl-nn-bg, stroke: 1.2pt + ctrl-nn)
      content((9.02, 2.05), text(size: 7.8pt, weight: "bold", fill: ctrl-nn)[Modelo GRU / LSTM])
      // Mini celdas recurrentes internas
      for c in range(0, 3) {
        let cx = 7.75 + c * 1.05
        rect((cx, 1.15), (cx + 0.68, 1.72), radius: 0.08, fill: white, stroke: 0.9pt + ctrl-nn)
        content((cx + 0.34, 1.43), text(size: 6.2pt, weight: "bold", fill: ctrl-nn)[$h$])
        if c < 2 {
          line((cx + 0.68, 1.43), (cx + 1.05, 1.43), stroke: 0.8pt + ctrl-nn, mark: (end: "stealth", fill: ctrl-nn, scale: 0.35))
        }
      }
      content((9.02, 0.82), text(size: 6.3pt, fill: muted)[Salida del último paso ($k$)])

      // Flecha Modelo -> Salida
      line((10.9, 1.45), (11.75, 1.45), stroke: 1.2pt + outer-loop, mark: (end: "stealth", fill: outer-loop, scale: 0.55))

      // 3. Bloque Salida desnormalizada
      rect((11.8, 0.72), (14.65, 2.18), radius: 0.18, fill: outer-loop-bg, stroke: 1.1pt + outer-loop)
      content((13.22, 1.78), text(size: 7.5pt, weight: "bold", fill: outer-loop)[Fuerza predicha])
      content((13.22, 1.32), text(size: 8.2pt, fill: ink)[$#FdWhat in RR^3$])
      content((13.22, 0.95), text(size: 6.3pt, fill: muted)[Desnormalizada (ENU)])
    })
  )
}
