#import "../template/ule-tfg.typ": show-chrome, unnumbered-section, ule-table
#import "../template/notation.typ": *

#show-chrome.update(false)
#unnumbered-section[Símbolos y unidades]

#{
  set par(first-line-indent: 0pt, leading: 0.6em)

  [Salvo indicación contraria, las magnitudes vectoriales de posición, velocidad, aceleración y fuerza se expresan en el sistema mundo ENU, y las magnitudes de actitud, giro, momento e inercia se expresan en el sistema cuerpo FRD.]

  let sym-block(title, rows) = {
    v(0.7em)
    text(weight: "bold", size: 10.5pt)[#title]
    v(0.25em)
    set text(size: 8.8pt)
    ule-table(
      columns: (23%, 1fr, 17%),
      inset: 4.5pt,
      [*Símbolo*], [*Significado*], [*Unidad*],
      ..rows.flatten(),
    )
  }

  sym-block("Sistemas de referencia y estado", (
    ([$#frameW$], [Sistema de referencia mundo, con convención ENU.], [--]),
    ([$#frameB$], [Sistema de referencia cuerpo, con convención FRD.], [--]),
    ([$x_W, y_W, z_W$], [Ejes del sistema mundo: este, norte y arriba.], [--]),
    ([$x_B, y_B, z_B$], [Ejes del sistema cuerpo: delante, derecha y abajo.], [--]),
    ([$bold(x)$], [Estado del vehículo en la simulación.], [--]),
    ([$#posW$, $bold(p)$], [Posición del centro de masas en el sistema mundo.], [m]),
    ([$#velW$, $bold(v)$], [Velocidad lineal en el sistema mundo.], [m/s]),
    ([$bold(p)_r$, $bold(v)_r$], [Posición y velocidad de referencia.], [m; m/s]),
    ([$bold(a)$, $bold(a)_r$], [Aceleración y aceleración de referencia.], [m/s#super[2]]),
    ([$bold(a)_"cmd"$], [Aceleración comandada por el lazo externo.], [m/s#super[2]]),
    ([$bold(v)_(w,W)$], [Velocidad del viento constante en el sistema mundo.], [m/s]),
    ([$bold(v)_(r,B)$], [Velocidad relativa respecto al viento expresada en cuerpo.], [m/s]),
  ))

  sym-block("Actitud, orientación y rotación", (
    ([$#quatWB$], [Cuaternión de actitud que relaciona cuerpo y mundo.], [--]),
    ([$#quatWBd$], [Cuaternión de actitud deseada usado por el lazo interno.], [--]),
    ([$q_0, q_1, q_2, q_3$], [Componentes del cuaternión de actitud.], [--]),
    ([$bold(q)_e$, $bold(q)_(e,v)$], [Cuaternión de error y parte vectorial del error de actitud.], [--]),
    ([$#omegaB$], [Velocidad angular del vehículo en el sistema cuerpo.], [rad/s]),
    ([$#Rwb$], [Matriz de rotación de cuerpo FRD a mundo ENU.], [--]),
    ([$#Rwbd$], [Matriz de rotación deseada de cuerpo FRD a mundo ENU.], [--]),
    ([$bold(x)_C$], [Vector auxiliar horizontal construido a partir de la guiñada de referencia.], [--]),
    ([$bold(x)_(B,d), bold(y)_(B,d), bold(z)_(B,d)$], [Ejes deseados del sistema cuerpo usados para construir la actitud de referencia.], [--]),
    ([$psi_r$], [Guiñada de referencia.], [rad]),
    ([$times.o$], [Producto de cuaterniones.], [--]),
  ))

  pagebreak()

  sym-block("Vehículo y parámetros físicos", (
    ([$m$], [Masa del vehículo.], [kg]),
    ([$g$], [Aceleración de la gravedad.], [m/s#super[2]]),
    ([$#IB$], [Matriz de inercia respecto al centro de masas.], [kg m#super[2]]),
    ([$bold(r)_(i,B)$], [Posición del rotor $i$ respecto al centro de masas.], [m]),
    ([$x_i, y_i$], [Coordenadas del rotor $i$ en el sistema cuerpo.], [m]),
    ([$s_i$], [Signo del par de reacción de guiñada del rotor $i$.], [--]),
    ([$tau$], [Constante de tiempo del lag de primer orden del actuador.], [s]),
    ([$bold(M)$], [Matriz de asignación entre empujes de rotores y mando colectivo/momentos.], [--]),
    ([$#DB$], [Matriz de drag lineal expresada en cuerpo.], [N/(m/s)]),
  ))

  sym-block("Fuerzas, momentos y actuación", (
    ([$#FB$], [Fuerza aplicada expresada en cuerpo.], [N]),
    ([$bold(F)_(i,B)$], [Fuerza generada por el rotor $i$ expresada en cuerpo.], [N]),
    ([$#FdW$], [Fuerza con subíndice $d$ en mundo: fuerza deseada en el lazo de control o fuerza de drag en el modelo de perturbaciones, según el contexto.], [N]),
    ([$#FdWhat$], [Fuerza deseada predicha por el controlador neuronal.], [N]),
    ([$T$], [Empuje colectivo total.], [N]),
    ([$T_i$], [Empuje generado por el rotor $i$.], [N]),
    ([$T_min$, $T_max$], [Límites inferior y superior del empuje individual de rotor.], [N]),
    ([$T_("req", i)$], [Empuje requerido para el rotor $i$ tras el mixer.], [N]),
    ([$T_"target"$], [Empuje medio objetivo usado en la ruta saturada del mixer.], [N]),
    ([$T_"thrust_part"$], [Contribución de empuje colectivo antes de aplicar momentos.], [N]),
    ([$T_"moment_part"$], [Contribución de momentos antes de aplicar límites de rotor.], [N]),
    ([$omega_i$], [Velocidad angular del rotor $i$.], [rad/s]),
    ([$omega_max$], [Velocidad angular máxima de rotor usada en los escenarios.], [rad/s]),
    ([$upright("rpm")$], [Revoluciones por minuto, unidad auxiliar de lectura para velocidades de rotor en telemetría.], [rev/min]),
    ([$k_f$], [Coeficiente cuadrático de empuje del rotor.], [N s#super[2] rad#super[−2]]),
    ([$k_m$], [Coeficiente cuadrático de par de reacción del rotor.], [N m s#super[2]/rad#super[2]]),
    ([$Q_i$], [Par de reacción del rotor $i$.], [N m]),
    ([$#tauB$], [Momento aplicado en el sistema cuerpo.], [N m]),
    ([$tau_x, tau_y, tau_z$], [Componentes de momento de alabeo, cabeceo y guiñada.], [N m]),
    ([$delta_min, delta_max, delta$], [Límites y desplazamiento de holgura del empuje colectivo en el mixer.], [N]),
    ([$times$], [Producto vectorial.], [--]),
  ))

  pagebreak()

  sym-block("Control clásico y métricas", (
    ([$#ep$, $#ev$], [Errores de posición y velocidad.], [m; m/s]),
    ([$#eq$], [Error de actitud usado por el lazo interno.], [--]),
    ([$#Kpp$, $#Kdp$], [Ganancias proporcional y derivativa del lazo de posición.], [s#super[−2]; s#super[−1]]),
    ([$#Kpa$, $#Kda$], [Ganancias proporcional y derivativa del lazo de actitud.], [N m; N m s]),
    ([$J$], [Puntuación usada para seleccionar controladores PD.], [--]),
    ([$e_k$], [Error escalar de seguimiento en la muestra $k$.], [m]),
    ([$e_"RMSE"$, $e_"rms"$], [Raíz del error cuadrático medio de posición.], [m]),
    ([$e_"MAE"$], [Error absoluto medio de posición.], [m]),
    ([$e_max$], [Error máximo de posición.], [m]),
    ([$e_"att"$], [RMS de los ángulos de actitud en la puntuación de ajuste.], [rad]),
    ([$u$], [Esfuerzo de control normalizado usado en la puntuación.], [--]),
    ([$s$, $d$], [Fracciones de muestras con saturación y degradación del mando.], [--]),
    ([$overline(T)$], [Empuje medio usado en el término de esfuerzo de control.], [N]),
    ([$N$], [Número de muestras usadas en una métrica.], [--]),
  ))

  sym-block("Tiempo, muestreo y trayectorias", (
    ([$t$], [Tiempo continuo usado en trayectorias y referencias.], [s]),
    ([$k$], [Índice temporal discreto de una muestra.], [--]),
    ([$Delta t$], [Periodo de integración, control o muestreo indicado en cada contexto.], [s]),
    ([$f_"phys"$, $f_"ctrl"$, $f_"tel"$], [Frecuencias de física, control y telemetría.], [Hz]),
    ([$T_p$, $T_c$, $T_t$], [Periodos asociados a física, control y telemetría.], [s]),
    ([$L$], [Longitud de ventana temporal usada por modelos recurrentes; en perfiles de waypoint puede indicar longitud escalar de tramo cuando se especifica en una figura.], [muestras; m]),
    ([$c_x, c_y, c_z$], [Coordenadas del centro de una trayectoria Lissajous.], [m]),
    ([$A_x, A_y, A_z$], [Amplitudes espaciales de una trayectoria Lissajous.], [m]),
    ([$omega_x, omega_y, omega_z$], [Frecuencias angulares por eje en una trayectoria Lissajous.], [rad/s]),
    ([$s(t)$], [Coordenada escalar de avance usada para generar perfiles entre waypoints.], [m]),
  ))

  pagebreak()

  sym-block("Redes neuronales y optimización", (
    ([$B$], [Tamaño del lote de entrenamiento o inferencia.], [muestras]),
    ([$bold(x)_k$], [Vector de entrada de la red en el instante $k$.], [norm.]),
    ([$bold(y)_k$], [Salida de una red recurrente en el instante $k$.], [norm.]),
    ([$theta$], [Conjunto de parámetros entrenables de una red neuronal.], [--]),
    ([$cal(L)(theta)$], [Función de pérdida dependiente de los parámetros entrenables.], [--]),
    ([$n$], [Índice de iteración en descenso por gradiente.], [--]),
    ([$eta$], [Tasa de aprendizaje en descenso por gradiente.], [--]),
    ([$nabla_theta$], [Gradiente respecto a los parámetros de la red.], [--]),
    ([$bold(W)$, $bold(b)$], [Pesos y sesgos de una capa neuronal, incluidas matrices y sesgos específicos de capas o compuertas recurrentes.], [norm.]),
    ([$bold(z)^((ell))$, $bold(a)^((ell))$], [Pre-activación y activación de la capa $ell$.], [norm.]),
    ([$ell$], [Índice de capa neuronal.], [--]),
    ([$bold(h)_k$], [Estado oculto de una red recurrente en el instante $k$.], [--]),
    ([$bold(c)_k$], [Estado de celda de una LSTM en el instante $k$.], [--]),
    ([$bold(f)_k, bold(i)_k, bold(o)_k$], [Compuertas de olvido, entrada y salida de una LSTM.], [--]),
    ([$tilde(bold(c))_k$], [Estado candidato de celda de una LSTM.], [--]),
    ([$bold(z)_k$, $bold(r)_k$], [Compuertas de actualización y reinicio de una GRU.], [--]),
    ([$tilde(bold(h))_k$], [Estado oculto candidato de una GRU.], [--]),
    ([$phi, sigma, tanh$], [Activación no lineal genérica, sigmoide y tangente hiperbólica; $phi$ también puede denotar el ángulo de alabeo cuando el contexto es actitud.], [--]),
    ([$dot.o$], [Producto componente a componente.], [--]),
    ([$RR^n$], [Espacio vectorial real de dimensión $n$.], [--]),
    ([$norm(dot)$], [Norma vectorial.], [--]),
  ))
}
