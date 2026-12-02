// ============================================================================
// Notación matemática centralizada del TFG
// Equivalente a las macros definidas en preamble.sty y 00_simbolos_unidades.tex
// ============================================================================

// Sistemas de referencia
#let frameW = $cal(W)$
#let frameB = $cal(B)$

// Estado y cinemática
#let posW = $bold(p)_frameW$
#let velW = $bold(v)_frameW$
#let forceW = $bold(F)_frameW$
#let omegaB = $bold(omega)_frameB$
#let quatWB = $bold(q)_(frameW frameB)$
#let quatWBd = $bold(q)_(W B, d)$
#let Rwb = $bold(R)_(W B)$
#let Rwbd = $bold(R)_(W B, d)$

// Dinámica, fuerzas y momentos
#let IB = $bold(I)_B$
#let DB = $bold(D)_B$
#let FB = $bold(F)_B$
#let FdW = $bold(F)_(d, W)$
#let FdWhat = $hat(bold(F))_(d, W)$
#let tauB = $bold(tau)_B$

// Control clásico
#let ep = $bold(e)_p$
#let ev = $bold(e)_v$
#let eq = $bold(e)_q$
#let Kpp = $bold(K)_(p, p)$
#let Kdp = $bold(K)_(d, p)$
#let Kpa = $bold(K)_(p, a)$
#let Kda = $bold(K)_(d, a)$

// Operadores y utilidades
#let vnorm(x) = $norm(#x)$
#let qty(val, unit) = $#val #h(0.2em) #text(style: "normal")[#unit]$
#let si(unit) = text(style: "normal")[#unit]
