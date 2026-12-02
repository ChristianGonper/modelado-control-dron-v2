== Discusión de resultados y limitaciones <subsec:discusion-resultados>

#heading(level: 3, numbering: none, outlined: false)[Síntesis de los resultados]

Los resultados muestran que la comparación no puede reducirse a una única métrica.
La transferencia de los PD especializados depende de la familia de trayectoria:
algunas combinaciones mantienen errores bajos, mientras que otras se degradan de
forma clara con el cambio de geometría o requisitos de dinámica. En las redes, la
fidelidad supervisada tampoco predice por sí sola el comportamiento en bucle
cerrado. Aunque GRU y LSTM aproximan mejor la fuerza del PD especializado en entrenamiento,
MLP obtiene errores de seguimiento más favorables en varias familias dentro de
distribución, confirmando que imitar la acción del PD no equivale necesariamente
a mejorar la trayectoria resultante.

Fuera de distribución, se observa un mejor rendimiento en los casos moderados mientras que
los escenarios exigentes muestran limitaciones en los controladores. Las arquitecturas neuronales
son competitivas en varias recombinaciones próximas a las familias entrenadas, pero no superan de
forma global al PD representativo. Además, los fallos no proceden solo del error de posición;
las saturaciones, el _clipping_ y las protecciones del lazo interno condicionan la lectura de los resultados.
Así, el rendimiento depende de la interacción entre familia de trayectoria, arquitectura
neuronal, PD imitado y los límites del sistema.

#heading(level: 3, numbering: none, outlined: false)[Interpretación respecto a la hipótesis y los objetivos]

La evidencia expuesta apoya la hipótesis de que sustituir varios PD especializados
por una implementación neuronal común es viable en familias conocidas, pero no
conduce a un comportamiento homogéneo entre arquitecturas. En `test`,
MLP, GRU y LSTM completan las trayectorias y se mantienen en un rango de RMSE
comparable al PD especializado. En OOD, las redes resultan competitivas en
recombinaciones de dificultad moderada, mientras que las geometrías más nuevas,
rápidas o exigentes muestran que la generalización depende tanto de la novedad
geométrica como de los requisitos dinámicos.

No puede afirmarse una superioridad neuronal global. El éxito de simulación en OOD
(66.3 %) queda claramente por debajo del obtenido en `test`
(99.5 %), y los fallos no se explican solo por un aumento del error de
seguimiento sino que también aparecen límites de actitud, saturación persistente y
agotamiento de tiempo en trayectorias finitas.

#heading(level: 3, numbering: none, outlined: false)[Dependencia del PD especializado y del conjunto de datos]

Las redes imitan la fuerza deseada calculada por PD especializados, no se entrenan por
refuerzo ni optimizan directamente el error de posición. Por ello, su desempeño
está limitado por la calidad de los PD especializados, los filtros aplicados
a las simulaciones de entrada y la cobertura geométrica y dinámica del conjunto de datos.
Si el PD especializado produce acciones subóptimas para una región concreta, la red puede
reproducir tal limitación.

La comparación entre fidelidad supervisada y bucle cerrado muestra precisamente
esa limitación. GRU y LSTM presentan menor error de fuerza en el entrenamiento,
pero eso no se traslada de forma unánime al RMSE. Una interpretación plausible es que
MLP, al no depender de una ventana temporal explícita, puede responder de forma
más local a estados que se parecen a muestras vistas durante el entrenamiento,
mientras que las redes recurrentes pueden ser más sensibles cuando la historia
reciente se aleja de los patrones aprendidos.

#heading(level: 3, numbering: none, outlined: false)[Valor y límites del enfoque con lazo interno clásico]

Mantener el lazo interno clásico permite aislar la aportación de la red, de manera
que la red solo es responsable de la fuerza externa deseada mientras que el seguimiento de
actitud, el mixer y las limitaciones de actuación siguen un diseño clásico
interpretable.

La @fig:res-protections-ood muestra que la seguridad final depende de
esa combinación. Las terminaciones por saturación no indican una inestabilidad sino
que se solicitan fuerzas o cambios cinemáticos que exceden los límites fijados que, si
bien son necesarios, condicionan la lectura de los resultados.

#heading(level: 3, numbering: none, outlined: false)[Papel de la arquitectura neuronal]

Los resultados indican que la arquitectura, y en particular la presencia o no de
memoria temporal, afecta de forma sustancial al comportamiento. MLP obtiene
errores bajos en varias familias ID y se mantiene competitiva en OOD mixto,
pero es también la arquitectura que activa _clipping_ de fuerza e
inclinación con mayor claridad. Esto sugiere una respuesta más agresiva ante
errores instantáneos.

GRU ofrece un compromiso sólido entre fidelidad supervisada y comportamiento en
varios escenarios OOD, especialmente cuando se evalúa en familias no vistas de forma
directa. LSTM, en cambio, no supera de forma sistemática a GRU y presenta fallos
muy marcados en algunos escenarios rápidos o geométricamente exigentes, como el
caso representativo de la @fig:res-trajectory-lemniscate-mlp-lstm. La
memoria recurrente no se interpreta como una mejora directa, sino que aporta
el contexto temporal a la vez que añade sensibilidad ante datos poco representados
y acumulación de desviaciones.

#heading(level: 3, numbering: none, outlined: false)[Validez, limitaciones y reproducibilidad]

El simulador proporciona una plataforma válida para estudiar la comparación
planteada, si bien no sustituye una validación con hardware real. La serie OOD
incluye diez escenarios y contiene casos de alta exigencia.

La ejecución es determinista por escenario y semilla, por lo que no se ha
estimado incertidumbre estadística sobre múltiples repeticiones. Además, durante
el trabajo se exploraron otras formulaciones neuronales que no se incorporan a
la comparativa final. Tampoco se reentrenan las redes tras definir la serie OOD y
los _checkpoints_ permanecen fijos, de manera que se evalúa una transferencia directa
y no un proceso de adaptación recurrente.

Otra limitación procede de la elección del PD representativo en OOD. Para
lemniscatas, Lissajous y trayectorias compuestas se usa el PD de
`lissajous` y para hélices se usa el PD de `waypoint`. Esta
decisión es razonable por la similitud geométrica entre las trayectorias, pero
no deja de ser una aproximación. Las curvas comparten algunos rasgos y las trayectorias
compuestas dependen del tramo que suponga una mayor dificultad. Finalmente, si bien
se probaron diversas configuraciones de parámetros e hiperparámetros para defender
las decisiones finales, no se ejecutó una búsqueda exhaustiva de hiperparámetros ni
una evaluación del orden de miles de semillas.

La regeneración de escenarios, la ejecución de controladores y la generación de
figuras quedan recogidas en el repositorio de GitHub. Los comandos principales
se documentan en el #link(<anejo:comandos>)[Anejo 1],
de modo que las tablas y figuras del capítulo pueden reconstruirse.
