// ============================================================================
// Tema creativo "Aeroespacial ULE" sobre Touying (16:9)
// Comparte la misma paleta semántica de TFG_Memoria_Typst/template/palette.typ
// ============================================================================
#import "@preview/touying:0.6.1": *
#import "palette.typ": *

#let navy = rgb("#0f172a")
#let navy-mid = rgb("#1e293b")
#let sky = rgb("#38bdf8")

// --- Componentes reutilizables para diapositivas de alto impacto ---
#let kicker(txt, color: outer-loop) = {
  text(size: 10.5pt, weight: "bold", fill: color, tracking: 1.1pt)[#upper(txt)]
}

#let bottom-banner(body, tint: navy, bg: surface) = {
  v(1fr)
  box(
    width: 100%,
    fill: bg,
    stroke: (left: 3.5pt + tint, rest: 0.6pt + border),
    radius: (right: 5pt),
    inset: (x: 14pt, y: 8pt),
  )[
    #set text(size: 13pt, fill: ink)
    #body
  ]
}

#let pill(txt, tint: outer-loop, bg: outer-loop-bg) = {
  box(
    fill: bg,
    stroke: 0.8pt + tint.lighten(30%),
    radius: 12pt,
    inset: (x: 10pt, y: 4pt),
  )[#text(size: 10.5pt, weight: "semibold", fill: tint)[#txt]]
}

#let callout-card(title, body, tint: ctrl-pd, bg: ctrl-pd-bg) = {
  box(
    width: 100%,
    fill: bg,
    stroke: (left: 3pt + tint, rest: 0.6pt + tint.lighten(55%)),
    radius: 5pt,
    inset: (x: 11pt, y: 8pt),
  )[
    #text(size: 11.5pt, weight: "bold", fill: tint)[#title]
    #v(2pt)
    #text(size: 10.5pt, fill: text-body)[#body]
  ]
}

// --- Diapositiva estándar de contenido ---
#let aero-slide(title: none, subtitle: none, backup: false, ..args) = touying-slide-wrapper(self => {
  let header(self) = {
    set align(top)
    // Barra superior de progreso sutil
    let progress = context {
      let cur = utils.slide-counter.get().first()
      let tot = utils.slide-counter.final().first()
      let pct = if tot > 0 { calc.min(100%, (cur / tot) * 100%) } else { 0% }
      box(width: 100%, height: 3pt, fill: border.lighten(40%))[
        #box(width: pct, height: 3pt, fill: if backup { disturbance } else { outer-loop })
      ]
    }
    progress
    pad(x: 1.4cm, top: 0.42cm)[
      #grid(
        columns: (1fr, auto),
        align: (left + bottom, right + bottom),
        [
          #if backup {
            box(fill: disturbance-bg, stroke: 0.7pt + disturbance, radius: 3pt, inset: (x: 6pt, y: 2pt))[
              #text(size: 8.5pt, weight: "bold", fill: disturbance)[RESPALDO]
            ]
            h(8pt)
          }
          #if title != none {
            text(size: 21pt, weight: "bold", fill: navy)[#title]
          }
          #if subtitle != none {
            linebreak()
            text(size: 10.5pt, fill: muted)[#subtitle]
          }
        ],
        image("../assets/branding/ule-transparent.png", height: 0.85cm),
      )
      #v(-4pt)
      #line(length: 100%, stroke: 0.6pt + border)
    ]
  }

  let footer(self) = {
    set align(bottom)
    pad(x: 1.4cm, bottom: 0.38cm)[
      #line(length: 100%, stroke: 0.5pt + border)
      #v(-4pt)
      #set text(size: 8.8pt, fill: muted)
      #grid(
        columns: (1fr, auto, auto),
        column-gutter: 14pt,
        align: (left, right, right),
        [Christian González Pérez • TFG Ingeniería Aeroespacial (ULE)],
        [#self.info.short-title],
        [*#context utils.slide-counter.display()* / #context utils.last-slide-number],
      )
    ]
  }

  let self = utils.merge-dicts(
    self,
    config-page(
      header: header,
      footer: footer,
      margin: (top: 2.35cm, bottom: 1.35cm, x: 1.4cm),
      fill: white,
    ),
  )
  touying-slide(self: self, ..args)
})

// --- Diapositiva oscura (Portada / Cierre / Separador) ---
#let dark-slide(..args) = touying-slide-wrapper(self => {
  let self = utils.merge-dicts(
    self,
    config-page(
      header: none,
      footer: none,
      margin: (x: 1.8cm, y: 1.3cm),
      fill: navy,
    ),
  )
  touying-slide(self: self, ..args)
})

// --- Inicialización del tema ---
#let aero-theme(
  aspect-ratio: "16-9",
  short-title: "Control híbrido en cascada de un cuadricóptero",
  body,
) = {
  set text(font: "Segoe UI", size: 12pt, fill: ink, lang: "es")
  set par(leading: 0.6em)

  show: touying-slides.with(
    config-page(paper: "presentation-" + aspect-ratio),
    config-common(slide-fn: aero-slide),
    config-info(short-title: short-title),
  )

  body
}
