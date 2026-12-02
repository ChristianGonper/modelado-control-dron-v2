#import "../template/ule-tfg.typ": show-chrome, unnumbered-section
#import "../template/palette.typ": ink

#pagebreak(weak: true)
#show-chrome.update(false)

#{
  show link: set text(fill: ink)
  set par(first-line-indent: 0pt)

  outline(
    title: [
      #text(size: 24pt, weight: "bold")[Índice general]
      #v(0.8cm)
    ],
    depth: 3,
    indent: auto,
  )

  pagebreak()
  heading(level: 1, numbering: none, outlined: true)[Índice de figuras]
  v(0.3cm)
  outline(
    title: none,
    target: figure.where(kind: image),
  )

  pagebreak()
  heading(level: 1, numbering: none, outlined: true)[Índice de tablas]
  v(0.3cm)
  outline(
    title: none,
    target: figure.where(kind: table),
  )
}
