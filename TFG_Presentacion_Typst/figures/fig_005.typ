// ============================================================================
// FIG-005 (Versión creativa ilustrada CeTZ): Optimización progresiva de PD
// Combina el flujo de 5 fases con mini-visualizaciones reales:
// (1) nube log-uniforme de 32 candidatos (descartes rojos vs. 16 supervivientes),
// (2) refinamiento local tipo simplex sobre curvas de nivel de J.
// ============================================================================
#import "@preview/cetz:0.4.2"
#import "../template/palette.typ": *

#let fig-005() = {
  set text(font: "Segoe UI", size: 7.4pt, fill: ink)

  fit-width(
    cetz.canvas(length: 1.0cm, {
      import cetz.draw: *

      // ======================================================================
      // FILA SUPERIOR: FASE 1 (DIAGNÓSTICO BASE) + ATAJO DIRECTO
      // ======================================================================
      rect((0.2, 6.2), (5.3, 7.65), radius: 0.16, fill: plant-bg, stroke: 1pt + plant)
      content((2.75, 7.30), text(size: 7.5pt, weight: "bold", fill: ink)[Fase 1: Diagnóstico base])
      content((2.75, 6.82), text(size: 6.2pt, fill: muted)[Evaluar ganancias iniciales en 6 escenarios])
      content((2.75, 6.45), text(size: 6.3pt, fill: ctrl-pd)[¿RMSE $<$ umbral y sin fallos?])

      // Flecha SÍ -> atajo directo a YAML final (arriba a la derecha)
      line((5.3, 7.22), (12.85, 7.22), (12.85, 3.85),
        stroke: (paint: ok, thickness: 1.1pt, dash: "dashed"), mark: (end: "stealth", fill: ok, scale: 0.5))
      content((9.05, 7.46), text(size: 6.8pt, weight: "bold", fill: ok)[SÍ — conservar ganancias base sin reajuste])

      // Flecha NO -> Fase 2+3
      line((2.75, 6.2), (2.75, 5.45), stroke: 1.1pt + alert, mark: (end: "stealth", fill: alert, scale: 0.5))
      content((4.05, 5.82), text(size: 6.7pt, weight: "bold", fill: alert)[NO (requiere ajuste)])

      // ======================================================================
      // BLOQUE CENTRAL IZQUIERDO: FASES 2 y 3 (NUBE DE 32 CANDIDATOS + FILTROS)
      // ======================================================================
      rect((0.2, 0.5), (5.3, 5.45), radius: 0.18, fill: surface, stroke: 1.1pt + ctrl-pd)
      content((2.75, 5.15), text(size: 7.6pt, weight: "bold", fill: ctrl-pd)[Fases 2 y 3: Búsqueda global y filtros])
      content((2.75, 4.78), text(size: 6.4pt, fill: muted)[32 candidatos log-uniformes en $[0.5, 2.0]$])

      // Plano 2D de espacio de multiplicadores de ganancias
      let gx0 = 0.85
      let gy0 = 1.85
      let gw = 3.95
      let gh = 2.65
      rect((gx0, gy0), (gx0 + gw, gy0 + gh), radius: 0.08, fill: white, stroke: 0.8pt + border)
      // Región segura sombreada
      circle((gx0 + 2.25, gy0 + 1.45), radius: (1.25, 0.88), fill: ok-bg, stroke: (paint: ok.lighten(30%), thickness: 0.8pt, dash: "dashed"))
      content((gx0 + gw / 2, gy0 - 0.24), text(size: 6.2pt, fill: muted)[Multiplicador lazo externo ($K_(p,p), K_(d,p)$)])
      content((gx0 - 0.34, gy0 + gh / 2), angle: 90deg, text(size: 6.0pt, fill: muted)[Lazo interno])

      // Candidatos descartados (rojos ×) fuera de región segura
      let bad-pts = (
        (0.35, 0.35), (0.65, 2.25), (1.05, 0.45), (3.55, 2.35), (3.65, 0.55),
        (0.45, 1.45), (3.70, 1.55), (1.45, 2.40), (2.95, 0.32), (0.82, 1.95),
        (3.40, 2.15), (0.50, 0.90),
      )
      for (bx, by) in bad-pts {
        let px = gx0 + bx
        let py = gy0 + by
        line((px - 0.07, py - 0.07), (px + 0.07, py + 0.07), stroke: 1.1pt + alert)
        line((px - 0.07, py + 0.07), (px + 0.07, py - 0.07), stroke: 1.1pt + alert)
      }
      // Candidatos supervivientes (verdes ●) dentro de región segura
      let good-pts = (
        (1.65, 1.25), (1.95, 1.68), (2.15, 1.15), (2.35, 1.55), (2.65, 1.38),
        (2.45, 1.85), (1.85, 1.42), (2.82, 1.62), (2.25, 1.35), (2.55, 1.12),
        (2.05, 1.82), (2.95, 1.22),
      )
      for (sx, sy) in good-pts {
        circle((gx0 + sx, gy0 + sy), radius: 0.075, fill: ok, stroke: 0.6pt + white)
      }
      // Mini leyenda filtros debajo del scatter
      content((2.75, 1.15), text(size: 6.1pt, fill: alert)[$times$ Descarte: caídas, NaN, saturación $> 2$ s])
      content((2.75, 0.80), text(size: 6.1pt, weight: "bold", fill: ok)[● Supervivientes: hasta 16 mejores])

      // Flecha Fases 2-3 -> Fase 4
      line((5.3, 3.15), (6.05, 3.15), stroke: 1.15pt + ok, mark: (end: "stealth", fill: ok, scale: 0.5))

      // ======================================================================
      // BLOQUE CENTRAL DERECHO: FASE 4 (REFINAMIENTO LOCAL SIMPLEX)
      // ======================================================================
      rect((6.05, 0.5), (10.55, 5.45), radius: 0.18, fill: surface, stroke: 1.1pt + ctrl-pd)
      content((8.3, 5.15), text(size: 7.6pt, weight: "bold", fill: ctrl-pd)[Fase 4: Refinamiento local])
      content((8.3, 4.78), text(size: 6.1pt, fill: muted)[16 perturbaciones tipo simplex (Nelder--Mead)])

      // Mini mapa de curvas de nivel de la puntuación J
      let cx0 = 6.55
      let cy0 = 1.85
      let cw = 3.50
      let ch = 2.65
      rect((cx0, cy0), (cx0 + cw, cy0 + ch), radius: 0.08, fill: white, stroke: 0.8pt + border)

      let ox = cx0 + 2.25
      let oy = cy0 + 1.50
      // Curvas de nivel elípticas decrecientes de J
      circle((ox, oy), radius: (1.35, 0.95), fill: ctrl-pd-bg, stroke: 0.6pt + ctrl-pd.lighten(45%))
      circle((ox, oy), radius: (0.95, 0.65), fill: ctrl-pd.lighten(82%), stroke: 0.65pt + ctrl-pd.lighten(30%))
      circle((ox, oy), radius: (0.55, 0.38), fill: ctrl-pd.lighten(70%), stroke: 0.75pt + ctrl-pd.lighten(10%))
      content((cx0 + 0.62, cy0 + 2.38), text(size: 6.2pt, style: "italic", fill: muted)[Curvas $J$])

      // Triángulos simplex convergiendo al mínimo
      line((cx0 + 0.55, cy0 + 0.55), (cx0 + 1.35, cy0 + 0.75), (cx0 + 0.95, cy0 + 1.35), close: true,
        stroke: (paint: disturbance, thickness: 0.85pt, dash: "dashed"))
      line((cx0 + 1.35, cy0 + 0.75), (cx0 + 1.95, cy0 + 1.15), (cx0 + 1.45, cy0 + 1.65), close: true,
        stroke: 0.95pt + disturbance)
      line((cx0 + 1.95, cy0 + 1.15), (ox, oy), stroke: 1.1pt + ctrl-pd, mark: (end: "stealth", fill: ctrl-pd, scale: 0.45))

      // Óptimo local encontrado
      circle((ox, oy), radius: 0.11, fill: ctrl-pd, stroke: 1pt + white)
      content((ox + 0.48, oy + 0.16), text(size: 6.2pt, weight: "bold", fill: ctrl-pd)[$min J$])

      content((8.3, 1.25), text(size: 6.3pt, fill: ink)[Total: 49 evaluaciones por familia])
      content((8.3, 0.85), text(size: 5.6pt, fill: muted)[$J = e_"rms" + 0.5 e_max + 0.2 e_"att" + 0.1 u + 2 s + 2 d$])

      // Flecha Fase 4 -> Fase 5 / Resultado
      line((10.55, 3.15), (11.25, 3.15), stroke: 1.15pt + ctrl-pd, mark: (end: "stealth", fill: ctrl-pd, scale: 0.5))

      // ======================================================================
      // COLUMNA DERECHA: FASE 5 (SELECCIÓN MULTICRITERIO -> YAML FIJADO)
      // ======================================================================
      rect((11.25, 1.05), (14.55, 3.85), radius: 0.18, fill: ctrl-pd-bg, stroke: 1.25pt + ctrl-pd)
      content((12.9, 3.52), text(size: 7.5pt, weight: "bold", fill: ctrl-pd)[Fase 5: Desempate])
      content((11.45, 2.98), anchor: "west", text(size: 6.4pt, fill: ink)[1\. Menor puntuación $J$])
      content((11.45, 2.60), anchor: "west", text(size: 6.4pt, fill: ink)[2\. Margen 5 % → menor $u$])
      content((11.45, 2.22), anchor: "west", text(size: 6.4pt, fill: ink)[3\. Más cercano a base])

      line((11.55, 1.92), (14.25, 1.92), stroke: 0.7pt + ctrl-pd.lighten(40%))
      content((12.9, 1.62), text(size: 7.2pt, weight: "bold", fill: ink)[YAML fijado])
      content((12.9, 1.28), text(size: 6.2pt, fill: ctrl-pd)[`pid_<familia>_v1.yaml`])
    })
  )
}
