// ============================================================================
// Plantilla oficial TFG — Universidad de León (ULE)
// Escuela de Ingenierías Industrial, Informática y Aeroespacial
// ============================================================================
#import "@preview/codly:1.3.0": *
#import "@preview/codly-languages:0.1.10": *
#import "palette.typ": *

// --- Estados globales de control de cabecera/pie y modo de sección ---
#let show-chrome = state("ule-show-chrome", false)
#let doc-phase = state("ule-doc-phase", "front") // "front" | "body" | "appendix"
#let appendix-counter = counter("ule-appendix")

// --- Metadatos por defecto del TFG ---
#let tfg-meta = (
  universidad: "Universidad de León",
  escuela-l1: "Escuela de Ingenierías",
  escuela-l2: "Industrial, Informática y Aeroespacial",
  grado: "Grado en Ingeniería Aeroespacial",
  titulo: "Control híbrido en cascada de un cuadricóptero: sustitución neuronal de controladores especializados del lazo externo",
  titulo-en: "Cascaded hybrid control of a quadcopter: neural replacement of specialized outer-loop controllers",
  autor: "Christian González Pérez",
  tutores: (
    "José Ramón Rodríguez Ossorio",
    "Guzmán González Mateos",
  ),
  convocatoria: "Junio, 2026",
)

// --- Página intencionadamente en blanco (sin cabecera ni pie) ---
#let blank-page() = {
  pagebreak(weak: true)
  show-chrome.update(false)
  align(center + horizon)[
    #text(style: "italic", size: 11pt, fill: muted)[This page intentionally left blank.]
  ]
  pagebreak()
}

// --- Sección sin numerar incluida en el índice (preliminares) ---
#let unnumbered-section(title) = {
  pagebreak(weak: true)
  heading(level: 1, numbering: none, outlined: true)[#title]
}

// --- Portada y apertura de Anejo (equivalente a \myappendix) ---
#let ule-appendix(title, lbl: none) = {
  show-chrome.update(false)
  pagebreak(weak: true)
  appendix-counter.step()
  // Página separadora centrada del anejo
  align(center + horizon)[
    #block(width: 90%)[
      #set text(size: 24pt, weight: "bold", fill: ink)
      #context [Anejo #appendix-counter.display(). #title]
    ]
  ]
  // Activar cabecera/pie antes de saltar a la página de contenido
  show-chrome.update(true)
  pagebreak()
  let h = context {
    heading(level: 1, numbering: none, outlined: true)[Anejo #appendix-counter.display(): #title]
  }
  if lbl != none {
    [#h #lbl]
  } else {
    h
  }
}

// --- Tabla estilizada booktabs reutilizable ---
#let ule-table(columns: auto, align: left, inset: 6pt, ..args) = {
  table(
    columns: columns,
    align: align,
    inset: inset,
    stroke: (_, y) => (
      top: if y == 0 { 1pt + ink } else if y == 1 { 0.7pt + ink } else { 0pt },
      bottom: 0.4pt + border,
    ),
    fill: (_, y) => if y == 0 { table-header-bg } else { none },
    ..args,
  )
}

// --- Función principal de plantilla ---
#let ule-tfg(meta: tfg-meta, body) = {
  set document(
    title: meta.titulo,
    author: meta.autor,
  )

  set page(
    paper: "a4",
    margin: (left: 30mm, right: 25mm, top: 32mm, bottom: 25mm),
    header-ascent: 18%,
    footer-descent: 30%,
    header: context {
      if show-chrome.get() {
        let phase = doc-phase.get()
        let cur = counter(page).display()
        let total = if phase == "front" {
          let locs = query(<last-roman-page>)
          if locs.len() > 0 {
            counter(page).at(locs.first().location()).first()
          } else {
            counter(page).final().first()
          }
        } else {
          counter(page).final().first()
        }
        let total-str = if phase == "front" {
          numbering("i", total)
        } else {
          str(total)
        }
        set text(size: 9.5pt, fill: ink)
        grid(
          columns: (auto, 1fr, auto),
          align: (left + bottom, center + bottom, right + bottom),
          image("../assets/ule.jpg", height: 1.15cm),
          [#meta.escuela-l1 \ #meta.escuela-l2],
          [Página #cur de #total-str],
        )
        v(-2pt)
        line(length: 100%, stroke: 0.8pt + ink)
      }
    },
    footer: context {
      if show-chrome.get() {
        set text(size: 9.5pt, fill: ink)
        line(length: 100%, stroke: 0.8pt + ink)
        v(-4pt)
        grid(
          columns: (1fr, auto),
          align: (left + top, right + top),
          [#meta.autor],
          [#meta.grado],
        )
      }
    },
  )

  // Tipografía académica clásica (equivalente a lmodern 12pt + onehalfspacing)
  set text(
    font: "New Computer Modern",
    size: 11.5pt,
    fill: ink,
    lang: "es",
    region: "ES",
  )

  set par(
    justify: true,
    leading: 0.85em,
    first-line-indent: 0.5cm,
    spacing: 0.85em,
  )

  // Enlaces sobrios (azul académico en cuerpo; negro en índices)
  show link: set text(fill: link-blue)
  show ref: set text(fill: link-blue)

  // Encabezados según normativa ULE
  set heading(numbering: "1.1.")

  show heading.where(level: 1): it => {
    // Reiniciar contadores de ecuaciones, figuras y tablas por sección
    counter(math.equation).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(figure.where(kind: raw)).update(0)
    if it.numbering != none {
      pagebreak(weak: true)
    }
    block(above: 0pt, below: 14pt, sticky: true)[
      #set par(first-line-indent: 0pt, justify: false)
      #set text(size: 24pt, weight: "bold", fill: ink)
      #if it.numbering != none {
        counter(heading).display(it.numbering)
        h(0.45em)
      }
      #it.body
    ]
  }

  show heading.where(level: 2): it => {
    block(above: 18pt, below: 10pt, sticky: true)[
      #set par(first-line-indent: 0pt, justify: false)
      #set text(size: 13.5pt, weight: "bold", fill: ink)
      #if it.numbering != none {
        counter(heading).display(it.numbering)
        h(0.45em)
      }
      #upper(it.body)
    ]
  }

  show heading.where(level: 3): it => {
    block(above: 14pt, below: 8pt, sticky: true)[
      #set par(first-line-indent: 0pt, justify: false)
      #set text(size: 11.5pt, weight: "bold", fill: ink)
      #if it.numbering != none {
        counter(heading).display(it.numbering)
        h(0.45em)
      }
      #it.body
    ]
  }

  // Numeración por sección para ecuaciones, figuras y tablas
  set math.equation(
    numbering: n => context {
      let sec = counter(heading).get().first()
      numbering("(1.1)", sec, n)
    },
  )

  set figure(
    numbering: n => context {
      if doc-phase.get() == "appendix" {
        let a = appendix-counter.get().first()
        "A" + str(a) + "." + str(n)
      } else {
        let sec = counter(heading).get().first()
        numbering("1.1", sec, n)
      }
    },
  )
  show figure.where(kind: image): set figure(supplement: [Figura])
  show figure.where(kind: table): set figure(supplement: [Tabla])
  show figure.where(kind: raw): set figure(supplement: [Listing])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: it => {
    set text(size: 10.5pt, fill: ink)
    set par(first-line-indent: 0pt, leading: 0.65em)
    [*#it.supplement #context it.counter.display(it.numbering).* #it.body]
  }

  // Configuración de bloques de código con Codly
  show: codly-init.with()
  codly(
    languages: codly-languages,
    zebra-fill: code-bg,
    stroke: 0.7pt + code-border,
    radius: 4pt,
    number-format: n => text(fill: code-line-num, size: 8pt)[#n],
  )
  show raw.where(block: true): set text(font: "Cascadia Mono", size: 8.4pt, weight: "regular")
  show raw.where(block: false): set text(font: "Cascadia Mono", size: 1em, weight: "regular")

  // Índices (TOC, figuras, tablas)
  show outline.entry: it => {
    set text(fill: ink)
    it
  }

  body
}
