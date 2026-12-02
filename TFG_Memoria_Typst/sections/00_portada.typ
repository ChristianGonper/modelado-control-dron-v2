#import "../template/ule-tfg.typ": tfg-meta, show-chrome, blank-page

#show-chrome.update(false)

// Cabecera de escudos
#grid(
  columns: (1fr, auto),
  align: (left + horizon, right + horizon),
  image("../assets/ule.jpg", width: 35%),
  image("../assets/escudo-ingenierias.png", height: 2.5cm),
)

#v(1.8cm)

#align(center)[
  #set par(first-line-indent: 0pt, justify: false, leading: 0.55em)
  #text(size: 21pt, weight: "bold")[
    #tfg-meta.escuela-l1 \
    #tfg-meta.escuela-l2
  ]

  #v(1.7cm)
  #text(size: 16pt, weight: "bold")[#upper(tfg-meta.grado)]

  #v(1.2cm)
  #text(size: 14pt)[Trabajo de Fin de Grado]

  #v(0.9cm)
  #text(size: 14pt, weight: "bold")[#tfg-meta.titulo]

  #v(0.5cm)
  #text(size: 13.5pt)[#tfg-meta.titulo-en]
]

#v(1.4cm)

#align(right)[
  #set text(size: 12pt)
  #set par(leading: 0.55em)
  #grid(
    columns: (auto, auto),
    column-gutter: 8pt,
    row-gutter: 6pt,
    align: (left, left),
    [Autor:], [#tfg-meta.autor],
    [Tutores:], [#tfg-meta.tutores.at(0)],
    [], [#tfg-meta.tutores.at(1)],
  )
]

#v(1.3cm)

#align(center)[
  #text(size: 20pt)[#tfg-meta.convocatoria]
]

#blank-page()
