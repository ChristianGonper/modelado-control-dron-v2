== Conclusiones

Este trabajo se ha desarrollado en un entorno reproducible y trazable para comparar
control clásico y neuronal por imitación en el seguimiento de trayectorias de un
cuadricóptero. La aportación consiste en una cadena completa desde un simulador
6DOF completamente modular hasta la generación de métricas comparativas pasando
por la creación de escenarios de prueba, sintonización de PD especializados, entrenamiento
de redes MLP, GRU y LSTM y su ejecución en bucle cerrado.

La hipótesis inicial se cumple de forma parcial y con matices. Las arquitecturas de
carácter neuronal entrenadas para la predicción de fuerza deseada del lazo externo
son viables en familias conocidas durante su entrenamiento y pueden sustituir al conjunto
de controladores PD en varios casos y completar de forma exitosa su objetivo. Sin embargo,
no se observa una superioridad global de las redes neuronales. En condiciones fuera
de distribución emergen fallos, diferencias notables entre arquitecturas y una clara
dependencia de la geometría y el nivel de exigencia dinámica de la trayectoria
de referencia.

La primera conclusión aborda la especialización del control clásico. Algunos PD
transferidos funcionan mejor que el PD especializado para la familia concreta, mientras
que otros pierden prácticamente la totalidad del rendimiento al salir de su trayectoria
de sintonización. Esto confirma que la transferencia clásica es desigual y que por tanto
este conjunto de PD especializados supone una referencia necesaria para valorar la imitación
neuronal. También muestra que el proceso de sintonización de los PD se podría refinar en
futuras versiones, de manera más señalizada en familias en que el controlador especializado
no es el mejor en sus propias trayectorias o que se comportan mejor en transferencia que en
modo nativo.

La segunda conclusión trata sobre la comparación entre fidelidad supervisada y seguimiento
en bucle cerrado. GRU y LSTM aproximan mejor la fuerza del PD especializado en la
evaluación supervisada, pero no dominan de forma sistemática el RMSE de posición.
MLP, pese a no usar memoria temporal explícita, obtiene resultados muy competitivos
en varias familias ID y en OOD mixto. Por lo tanto, si bien la fidelidad supervisada es
necesaria, no es suficiente para predecir la calidad del seguimiento dinámico.

La tercera conclusión se desarrolla en torno a la memoria recurrente, dado que no
aporta una mejora automática. GRU ofrece un resultado sólido en varias simulaciones,
mientras que la LSTM presenta fallos graves en trayectorias geométricamente exigentes y más
rápidas que las que conoció en el entrenamiento. Esto sugiere que la historia puede aportar
valor en ciertos estados, pero también puede introducir una sensibilidad a estados menos
representados, retardos mayores y desviaciones acumuladas. En consecuencia, la elección
de la arquitectura se debería analizar junto al tipo de trayectoria y sus características
concretas.

La cuarta conclusión gira en torno a la seguridad en las simulaciones, ya que pertenece al
control en su conjunto, no solamente a la red neuronal. El lazo interno clásico, el
mixer, la saturación de actuadores y los recortes de fuerza condicionan el
comportamiento final. Esta decisión de diseño fue adecuada porque ha permitido estudiar
el comportamiento de la red neuronal manteniendo controlabilidad sobre el resto del
sistema, si bien ha obligado a efectuar un mayor análisis antes de atribuir observaciones
a la parte neuronal.

En conjunto, el trabajo cumple su objetivo de comparar la sustitución de un conjunto de PD
por una implementación neuronal de fuerza deseada, todo ello en un entorno de experimentación
trazable, reproducible y de alcance coherente. Los resultados muestran que la imitación
neuronal es prometedora en condiciones conocidas durante el entrenamiento y en ciertas
variaciones OOD, si bien la generalización no se puede dar por supuesta.

== Alcance y limitaciones

El alcance físico del trabajo queda definido por el simulador 6DOF descrito en
la sección @subsec:modelo-simulador. El vehículo se representa como un cuerpo rígido, la posición y la velocidad se expresan en el sistema mundo East--North--Up
(ENU), mientras que la velocidad angular, los momentos y la geometría de rotores
emplean el sistema cuerpo Forward--Right--Down (FRD). La actitud se propaga
mediante cuaterniones y la dinámica mediante ecuaciones de Newton--Euler
integradas con RK4 de paso fijo. El modelo incluye gravedad, drag lineal
simplificado, viento constante, ruido gaussiano para observación de posición
y velocidad, ley cuadrática de rotores, retardo, dinámica de primer orden y saturación de actuadores.

Estas elecciones son hipótesis en la fase de modelado. Se suponen masa, geometría, inercia y parámetros de rotor constantes. No se modelan flexibilidad estructural, efecto suelo, interferencia entre rotores, _flapping_ de rotores, aerodinámica no lineal, turbulencia, descarga de batería ni variación de empuje con tensión. El viento se trata como una perturbación de carácter constante y el drag lineal como un término disipativo
simplificado. La observación incorpora ruido sintético en posición y velocidad; no se incluye la variabilidad esperada de una IMU, receptor GNSS o retardos
específicos de sensores reales.

El alcance de los experimentos también queda acotado. El conjunto de datos
dentro de distribución contiene 150 episodios distribuidos entre `hold`, `circle`, `lissajous` y `waypoint`, con 105 episodios de
entrenamiento, 22 de validación y 23 de prueba. En este entorno se evalúan las
familias ID, transferencia de PD entre familias y una serie OOD separada de diez
escenarios con composiciones, variaciones, hélices y lemniscatas. El resumen en la @tab:cobertura-ejecucion reúne 184 ejecuciones en `test` y 80
ejecuciones OOD, suficientes para contrastar la hipótesis, si bien no para cubrir
de manera exhaustiva todas las geometrías, perfiles de velocidad, acciones verticales, perturbaciones
o maniobras que aparecerían en un vuelo real.

La comparación de controladores se limita a los PD especializados con parámetros
fijados y a tres arquitecturas de redes neuronales para predecir fuerza externa:
MLP, GRU y LSTM. Las redes se entrenan por clonación supervisada de la fuerza deseada
calculada por PD especializados y se conserva el lazo interno clásico de actitud, el mixer,
las saturaciones y los límites de fuerza e inclinación. Por ello, no se evalúa un procedimiento
neuronal completo ni un controlador entrenado para minimizar por refuerzo el error de posición
en bucle cerrado. La implementación neuronal de predicción de fuerza puede heredar sesgos de los PD y
de la cobertura limitada del conjunto de entrenamiento. Además, el PD que se emplea como referencia
en los escenarios OOD es una aproximación por similitud geométrica, no un controlador optimizado
para estas geometrías.

El estudio paramétrico se ha mantenido limitado. Los PD se sintonizan por medio de
un procedimiento reproducible y después se fijan sus parámetros, pero no se ejecuta
una búsqueda global en el espacio de ganancias posibles ni una optimización multiobjetivo
exhaustiva. De forma análoga, MLP, GRU y LSTM comparten la configuración de entradas, método de
normalización, cantidad de unidades ocultas, tamaño de lote, tasa de aprendizaje, criterio de
parada temprana y semilla para aislar el efecto de la arquitectura. Se han ejecutado pruebas de
sensibilidad sobre el número de unidades ocultas, tamaño de ventana y algunas semillas, pero no
un barrido completo de hiperparámetros, regularización, tamaño de _dataset_ o criterios para selección
de _checkpoint_. Tampoco se ha realizado un barrido sobre parámetros físicos del vehículo, niveles de
retardo y saturación, ruido o viento.

La validez a nivel estadístico de los resultados se toma con cautela. Las ejecuciones son deterministas
para un escenario y semilla dados, favoreciendo la reproducibilidad, pero no se cuenta con intervalos
de confianza ni estimación sobre la variabilidad entre semillas.

Finalmente, los límites de actitud, saturación persistente, límites de fuerza e inclinación delimitan
la región de validez de las ejecuciones. Estas limitaciones son necesarias para el análisis de las
simulaciones pero condicionan la interpretación: parte del comportamiento proviene de la arquitectura
de control completa y no solo de la red neuronal.

== Trabajo futuro

Una primera línea de trabajo consiste en adaptar el simulador a un vehículo
concreto. Esto requiere identificar masa, inercia, geometría de rotores, límites
de los actuadores, curva de empuje, retardos, saturaciones y parámetros de los
sensores a partir de ensayos o documentación técnica precisa. Una vez cerrada la
identificación, los resultados observados en las simulaciones supondrían una relación
más directa con la capacidad de un cuadricóptero real.

La segunda línea es aumentar la fidelidad física del modelo. El simulador actual
incluye un conjunto acotado de fenómenos, suficiente para realizar esta comparación,
pero se pueden incorporar modelos más avanzados de aerodinámica, efecto suelo, turbulencia,
interferencia entre rotores, efecto de descarga de baterías, variación del empuje con la
tensión y restricciones de carácter térmico, eléctrico y espacial flexible. Estas ampliaciones
permitirían estudiar si los controladores mantienen un comportamiento estable cuando la respuesta
de la actuación varía durante una simulación de manera no predecible o cuando aparecen
efectos que ahora se estiman de forma simplificada.

También resulta necesario ampliar y refinar el conjunto de trayectorias. En el trabajo se
han usado pocas familias representativas, pero una implementación orientada
al vuelo debería aumentar el número de familias, la diversidad geométrica dentro de ellas,
las velocidades, los perfiles verticales y las transiciones entre diversas trayectorias.
Este refinamiento debe ir acompañado de una revisión de los límites de finalización, empuje,
inclinación y saturación, de manera que reflejen la exigencia real de un tipo de vehículo.

Otra línea de gran relevancia es el estudio sistemático de arquitecturas neuronales. En
este trabajo MLP, GRU y LSTM se comparan bajo una serie de configuraciones comunes para
aislar el efecto de la arquitectura. En una fase posterior el objetivo sería buscar la
mejor configuración para el seguimiento de trayectorias, explorando anchura, profundidad,
longitud de ventana, normalización, selección de entradas, regularización, semillas,
tamaño del conjunto de entrenamiento y criterios de selección de _checkpoints_. Es factible
que cada arquitectura requiera un tamaño y una ventana distintos, así como tener fortalezas
distintas, aspecto que se deja entrever en los resultados discutidos.

Dentro de esa línea también debería estudiarse el método de inferencia de las redes recurrentes.
Actualmente se reconstruye y procesa una ventana de 20 muestras en cada ciclo de control,
sin reutilizar directamente los estados ocultos calculados en el ciclo anterior. Una alternativa
sería conservar estos estados entre pasos para tanto reducir el recálculo como aproximarse
a una inferencia más _stateful_. Sin embargo, esta modificación alteraría la relación de la
red con su funcionamiento, ya que la salida pasaría a depender de un estado propagado entre
ciclos internos y no solo de una ventana de muestras calculada en cada paso.

Asimismo, conviene hacer un estudio de correlación para conocer qué subconjuntos de datos
aportan capacidad de generalización. No basta con añadir más trayectorias, sino que se
debe analizar qué familias, parámetros y perturbaciones enriquecen realmente la distribución
de entrenamiento. Esta línea permitiría distinguir si los fallos OOD provienen de una
limitación geométrica, falta de estados con alta aceleración, de límites de actuación demasiado
restrictivos o de una arquitectura incapaz de representar la relación entre observación, referencia
y fuerza deseada en ese tipo de trayectorias.

El paso natural posterior es trasladar el enfoque a un vehículo real. Para ello no basta con cargar
la red entrenada en una simulación, sino que se requiere una portabilidad a otro lenguaje de
programación de más bajo nivel; además de garantizar que el cuadricóptero real ofrece las variables
necesarias de estado, referencia y actuación. También habría que alinear las frecuencias de control,
telemetría y reloj entre el simulador y vehículo, definir un procedimiento de pruebas progresivas y
establecer límites seguros de operación.

Finalmente, una línea de cierre consiste en emplear el simulador como plataforma de
validación antes del vuelo. Esto permitiría probar trayectorias nuevas, detectar regímenes
donde el controlador demanda fuerzas excesivas, ajustar los límites de protección y
acotar el riesgo para ensayos reales. De esta forma, el trabajo desarrollado serviría como
una base para transicionar de una simulación para realizar comparativas a una evaluación
experimental sobre hardware.
