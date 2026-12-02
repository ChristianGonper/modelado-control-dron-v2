// ============================================================================
// Memoria TFG (Typst) — Punto de entrada principal
// Universidad de León — Grado en Ingeniería Aeroespacial
// ============================================================================
#import "template/ule-tfg.typ": ule-tfg, tfg-meta, show-chrome, doc-phase, ule-appendix

#show: ule-tfg.with(meta: tfg-meta)

// --- 1. Portada (sin numeración) ---
#set page(numbering: none)
#include "sections/00_portada.typ"

// --- 2. Preliminares (numeración romana) ---
#doc-phase.update("front")
#counter(page).update(1)
#set page(numbering: "i")

#include "sections/00_agradecimientos.typ"
#include "sections/00_resumen.typ"
#include "sections/00_indices.typ"
#include "sections/00_abreviaturas.typ"
#include "sections/00_simbolos_unidades.typ"
#include "sections/00_declaracion_ia.typ"
#metadata("last-roman") <last-roman-page>

// --- 3. Cuerpo principal (numeración arábiga) ---
#pagebreak()
#doc-phase.update("body")
#show-chrome.update(true)
#counter(page).update(1)
#set page(numbering: "1")

= Introducción <sec:introduccion>
#include "sections/01_introduccion.typ"

= Estado del arte <sec:estado-arte>
#include "sections/02_estado_arte.typ"

= Metodología <sec:metodologia>
#include "sections/03_modelo_fisico.typ"
#include "sections/04_control_clasico.typ"
#include "sections/05_control_neuronal.typ"
#include "sections/06_metodologia.typ"

= Resultados experimentales <sec:resultados>
#include "sections/07_resultados.typ"
#include "sections/08_discusion.typ"

= Conclusiones y trabajo futuro <sec:conclusiones>
#include "sections/09_conclusiones.typ"

// --- 4. Bibliografía (IEEE) ---
#pagebreak()
#bibliography("refs.bib", title: [Bibliografía], style: "ieee")

// --- 5. Anejos ---
#doc-phase.update("appendix")

#ule-appendix("Comandos y trazabilidad experimental", lbl: <anejo:comandos>)
#include "appendices/a_comandos.typ"

#ule-appendix("Arquitectura del código y fragmentos relevantes", lbl: <anejo:codigo>)
#include "appendices/b_codigo.typ"

#ule-appendix("Evidencias visuales de simulación", lbl: <anejo:telemetria>)
#include "appendices/c_telemetria.typ"

// --- 5. Anejos (Fase 3) ---
// #ule-appendix("Comandos y trazabilidad experimental", lbl: <anejo:comandos>)
// #ule-appendix("Arquitectura del código y fragmentos relevantes", lbl: <anejo:codigo>)
// #ule-appendix("Evidencias visuales de simulación", lbl: <anejo:telemetria>)
