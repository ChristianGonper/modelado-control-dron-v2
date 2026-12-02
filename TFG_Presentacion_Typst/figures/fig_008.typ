// ============================================================================
// FIG-008: Clasificación de niveles de evaluación y generalización (ID -> OOD)
// Paleta unificada progresiva: ok -> ctrl-pd -> disturbance -> ctrl-nn
// ============================================================================
#import "../template/palette.typ": *

#let fig-008() = {
  set text(font: "Segoe UI", size: 8.2pt, fill: ink)
  set par(first-line-indent: 0pt, justify: false, leading: 0.55em)

  let level-card(num, title, subtitle, items, footer, tint, bg) = {
    box(
      width: 100%,
      height: 5.4cm,
      fill: bg,
      stroke: 1.1pt + tint,
      radius: 6pt,
      inset: 7pt,
    )[
      #grid(
        rows: (auto, 1fr, auto),
        row-gutter: 6pt,
        align: center,
        [
          #box(
            fill: tint,
            radius: 3pt,
            inset: (x: 6pt, y: 2pt),
          )[#text(size: 7pt, weight: "bold", fill: white)[NIVEL #num]]
          #v(3pt)
          #text(size: 8.8pt, weight: "bold", fill: tint)[#title]
        ],
        box(
          width: 100%,
          height: 100%,
          fill: white,
          stroke: 0.7pt + tint.lighten(45%),
          radius: 4pt,
          inset: 6pt,
        )[
          #align(center + horizon)[
            #text(size: 7.8pt, weight: "bold", fill: ink)[#subtitle]
            #v(3pt)
            #text(size: 7.3pt, fill: text-body)[#items]
          ]
        ],
        text(size: 7.2pt, weight: "semibold", fill: tint)[#footer],
      )
    ]
  }

  let bullet-list(..items) = {
    align(left)[
      #set list(indent: 4pt, body-indent: 4pt, spacing: 3.5pt)
      #for item in items.pos() [
        - #item
      ]
    ]
  }

  block(width: 100%)[
    #grid(
      columns: (1fr, 1fr, 1fr, 1fr),
      column-gutter: 8pt,
      level-card(
        "1",
        "Variación ID",
        "Familias nominales",
        [
          #bullet-list([`hold`], [`circle`], [`lissajous`], [`waypoint`])
          #v(3pt)
          #text(size: 6.8pt, fill: muted)[(_split_ de prueba)]
        ],
        [Mismo escenario\ y parámetros],
        ok,
        ok-bg,
      ),
      level-card(
        "2",
        "Transferencia",
        "Evaluación cruzada",
        [Aplicar el PD nativo de una familia a otra distinta sin reajuste\ #text(size: 6.8pt, fill: muted)[(p. ej., PD `circle` en `waypoint`)]],
        [Robustez clásica\ cruzada],
        ctrl-pd,
        ctrl-pd-bg,
      ),
      level-card(
        "3",
        "Composiciones",
        "Rutas compuestas",
        [Trayectorias hiladas secuencialmente y hélices\ #text(size: 6.8pt, fill: muted)[(`hold` → `circle` → `waypoint`)]],
        [Generalización\ OOD mixta],
        disturbance,
        disturbance-bg,
      ),
      level-card(
        "4",
        "Geometrías OOD",
        "Geometrías nuevas",
        [
          #bullet-list([Lemniscatas 3D], [Lissajous complejas y rápidas], [Perturbaciones combinadas])
        ],
        [Generalización\ OOD absoluta],
        ctrl-nn,
        ctrl-nn-bg,
      ),
    )

    #v(7pt)
    // Barra inferior de dificultad / novedad creciente
    #grid(
      columns: (1fr, auto),
      align: horizon,
      line(length: 100%, stroke: 1.8pt + plant),
      polygon(fill: plant, (0pt, 0pt), (8pt, 3.8pt), (0pt, 7.6pt)),
    )
    #v(-2pt)
    #align(center)[
      #text(size: 8pt, weight: "bold", fill: muted)[Grado de novedad y exigencia creciente]
    ]
  ]
}
