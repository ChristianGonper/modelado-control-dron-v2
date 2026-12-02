// ============================================================================
// Paleta semántica única y convenciones visuales para todo el TFG
// Todos los diagramas (FIG-001 .. FIG-015) y componentes importan este archivo
// para garantizar coherencia de colores y estilos en toda la memoria.
// ============================================================================

// --- Colores base del documento ---
#let ink = rgb("#111827")
#let text-body = rgb("#1f2937")
#let muted = rgb("#4b5563")
#let border = rgb("#cbd5e1")
#let border-strong = rgb("#334155")
#let surface = rgb("#f8fafc")
#let table-header-bg = rgb("#edf1f5")
#let link-blue = rgb("#1d4ed8")

// --- Colores semánticos para diagramas y figuras del TFG ---
// 1. Sistemas de referencia
#let frame-world = rgb("#1d4ed8")       // Marco Mundo W (ENU)
#let frame-world-bg = rgb("#eff6ff")
#let frame-body = rgb("#0f766e")        // Marco Cuerpo B (FRD)
#let frame-body-bg = rgb("#f0fdfa")

// 2. Arquitectura de control en cascada
#let outer-loop = rgb("#2563eb")        // Lazo externo (posición -> fuerza deseada)
#let outer-loop-bg = rgb("#eff6ff")
#let inner-loop = rgb("#475569")        // Lazo interno (actitud + mixer -> rotores)
#let inner-loop-bg = rgb("#f1f5f9")

// 3. Familias de controladores
#let ctrl-pd = rgb("#0369a1")           // Control clásico PD
#let ctrl-pd-bg = rgb("#f0f9ff")
#let ctrl-nn = rgb("#6d28d9")           // Control neuronal (MLP / GRU / LSTM)
#let ctrl-nn-bg = rgb("#f5f3ff")
#let ctrl-mlp = rgb("#7c3aed")          // Serie MLP
#let ctrl-gru = rgb("#0d9488")          // Serie GRU
#let ctrl-lstm = rgb("#d97706")         // Serie LSTM

// 4. Planta física, actuación y perturbaciones
#let plant = rgb("#334155")             // Dinámica 6DOF / actuadores / rotores
#let plant-bg = rgb("#f8fafc")
#let disturbance = rgb("#b45309")       // Viento, drag, saturación, retardos
#let disturbance-bg = rgb("#fffbeb")
#let alert = rgb("#b91c1c")             // Fallo, degradación, límite excedido
#let alert-bg = rgb("#fef2f2")
#let ok = rgb("#15803d")                // Nominal, verificado
#let ok-bg = rgb("#f0fdf4")

// --- Colores para bloques de código (coherentes con preamble.sty) ---
#let code-bg = rgb("#f7f8fa")
#let code-border = rgb("#aab2bd")
#let code-line-num = rgb("#68707a")

// --- Utilidad para ajustar diagramas vectoriales exactamente al ancho útil ---
#let fit-width(body) = layout(size => {
  let m = measure(body)
  if m.width > size.width and m.width > 0pt {
    let ratio = (size.width / m.width) * 100%
    align(center, scale(x: ratio, y: ratio, reflow: true, body))
  } else {
    align(center, body)
  }
})
