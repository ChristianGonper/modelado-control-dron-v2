#import "../template/ule-tfg.typ": show-chrome, unnumbered-section

#pagebreak(weak: true)
#show-chrome.update(true)
#unnumbered-section[Declaración de uso de IA generativa]

Declaro de forma explícita que durante este Trabajo de Fin de Grado he usado
herramientas de inteligencia artificial generativa. La IA ha formado parte de mi manera
de trabajar en este proyecto, siempre como herramienta auxiliar y bajo mi
responsabilidad, pero de una forma bastante más profunda que la de copiar un texto en
un chat y aceptar una respuesta, como hace la gran mayoría de compañeros que conozco y
el uso común que se observa. Es por esto que me quiero extender en esta sección.

Mi relación con estas herramientas empezó mucho antes de este trabajo. En 2021 y 2022
ya seguía con interés los primeros avances en modelos generativos de texto e
imagen. Recuerdo generar imágenes en Google Colab, ver resultados todavía
imperfectos, pero suficientemente buenos como para intuir que esto era el comienzo
de algo mucho más grande y que iba a tener un impacto rompedor. Me fascinaba ver
unas dunas, algo parecido a un coche abstracto o una escena todavía rara, pero
generada por un ordenador. También conocí modelos de texto como GPT-2, que visto
desde ahora era limitado y fallaba mucho, pero ya dejaba ver que podía venir
algo importante después.

Después llegaron herramientas más accesibles de texto e imagen, como ChatGPT a
finales de 2022. Yo lo viví como uno más, porque llevaba ya tiempo metido en este
campo, pero no fue uno más sino que marcó el primer punto de inflexión. A
partir de ahí cambió la forma en que mucha gente iba a escribir, buscar,
programar, aprender y organizar trabajo. En imágenes ocurrió algo parecido, cada
pocos meses aparecían mejoras palpables, hasta el punto en que una imagen creada con
IA, pedida con criterio, no puede distinguirse fácilmente de una imagen producida por
otros medios. También por eso considero importante que existan mecanismos de
identificación digital, como el SynthID de Google e implementado por otras empresas como
OpenAI, para mantener la trazabilidad de lo generado y separar en internet el contenido
real del generado con IA generativa.

En 2023, 2024 y 2025 seguí viendo cómo la IA generativa dejaba de ser una
curiosidad y empezaba a convertirse en una herramienta informática factible. Usaba
ChatGPT, Google Bard y después Gemini, Mixtral y otros modelos que iban
apareciendo, también algunos modelos chinos que empezaron a demostrar que con
optimización se podían lograr capacidades muy serias. Aun así, durante bastante
tiempo lo seguí viendo como una herramienta más dentro de mi interés general por
la tecnología, igual que podía interesarme por procesadores, tarjetas gráficas,
ordenadores o cualquier avance técnico nuevo.

El cambio de visión llegó al final del curso 2024--2025, después de una charla en
la Escuela de Ingenierías que me hizo dejar de verlo solo como algo que seguía por
gusto. Ahí entendí que tenía que formarme de verdad, porque no era una moda
pasajera, sino una competencia que iba a formar parte del trabajo de ingeniería.
En junio de 2025 tomé la decisión de aprender a usar estas herramientas con
criterio y también de aprender sobre ellas. Mientras empezaba a pensar en este
Trabajo de Fin de Grado, hice cursos introductorios de inteligencia artificial y redes
neuronales, varios de ellos de Google, básicos pero muy útiles para fijar fundamentos.
Esa formación influyó en el tema del TFG y en la idea del control por imitación.

En ese momento las herramientas de programación con IA todavía estaban en una
fase muy temprana. Claude Code había aparecido en febrero de 2025 junto con
Claude 3.7 Sonnet, pero todavía era algo minoritario, usado por poca
gente y más cerca de completar o ayudar con código que de llevar un flujo completo.
Los modelos de la familia Claude Sonnet 3, y después Sonnet 3.5 y 3.7,
empezaban a ser interesantes para programar, pero todavía no tenían la capacidad
de poder convertirse en un compañero de trabajo completo. Codex también empezó
a ganar presencia en 2025, primero como agente de código y después con mejoras para
programación agéntica y tareas del mundo real. Mientras tanto, yo iba aprendiendo
cómo hablar con estas herramientas, cómo pedirles cosas, cómo corregirlas y
cómo convertir una idea mía en trabajo verificable.

También empecé a aprender todo el ecosistema que se estaba formando alrededor de
los agentes. Aparecieron las _Agent skills_, que son como pequeños
prompts o instrucciones reutilizables para reproducir formas de trabajar. Empecé
a entender los MCP, _Model Context Protocol_, que permiten conectar una IA
con herramientas externas, documentación, búsquedas, repositorios o sistemas
locales. También aparecieron más integraciones con editores, sistemas de _hooks_
y formas de poner límites al comportamiento de los agentes. Con todas estas herramientas
puedes darle contexto, reglas y puertas de control a una IA que actúa de forma libre en una
carpeta de tu ordenador.

Durante el curso 2025--2026 fui usando cada trabajo y cada práctica como una oportunidad
para aprender a trabajar mejor con IA. Mejoré mi forma de escribir instrucciones,
de explicar intención, de pedir revisiones y de distinguir cuándo una respuesta
era útil y cuándo simplemente sonaba convincente. También vi mejorar mucho las
capacidades de estas herramientas en diseño web, SVG, diagramas y figuras. Esto fue
muy relevante para el TFG, ya que todas las figuras son código reproducible (TikZ/Typst o Python),
que puede ser modificado, compilado o ejecutado y revisado.

El segundo gran punto de inflexión para mí llegó entre octubre y diciembre
de 2025. El uso avanzado ya no eran chatbots, sino agentes capaces de
planificar, editar archivos, ejecutar comandos, probar, fallar, corregir y
volver a intentar. Google Antigravity apareció en noviembre de 2025 como un
entorno de desarrollo desde el inicio para trabajar con agentes; OpenAI
siguió empujando Codex como una herramienta de trabajo agéntico; Claude
Code y los modelos Opus se convirtieron en una referencia clara en código;
y alrededor fueron apareciendo herramientas para conectar de forma más profunda
los agentes con los programas de un ordenador. En 2026 se sumaron también
herramientas del ecosistema de xAI, como Grok Build, usadas también en el TFG.

Con todo ese recorrido llegué al desarrollo de este TFG convencido de que iba a
usar estas herramientas. No como una forma de escaquearme del trabajo, sino porque
era la forma de trabajar para lograr resultados de una calidad y alcance mucho mayor.
Igual que no tendría sentido hacer un trabajo en la década de 2010 buscando todo en una
enciclopedia en papel y evitando Internet, tampoco me parecía razonable ignorar
herramientas que permiten programar, documentar, revisar y experimentar con una
velocidad mucho mayor. La clave era construir el proyecto de manera que la IA tuviese
contexto, documentación, reglas y una trazabilidad constante.

Por eso este trabajo se desarrolló en mi ordenador, con editores y
herramientas preparadas para agentes. He usado Google Antigravity como
editor de código con modelos de Gemini integrados, OpenAI Codex y Grok
Build, NotebookLM como apoyo para organizar y consultar documentación,
chatbots normales como herramienta de búsqueda con esteroides y las
herramientas del ecosistema de agentes y código mencionadas previamente.
También he usado MCPs para extender las capacidades de la IA, siendo el
más relevante Context7 para contar con documentación actualizada de librerías de código.

Lo que quiero dejar claro es el flujo de trabajo, no es «pregunto algo a un chatbot»
y lo pego sino «le doy a un agente un objetivo, contexto, reglas, pruebas y una forma
de verificar si lo que ha hecho tiene sentido». Cuando la IA solo recibe un
fragmento de código copiado en un chat, no entiende bien el proyecto, no conoce
las decisiones anteriores y no puede mantener una trazabilidad. En este
TFG he trabajado de otra forma, con un repositorio montado para que la IA tuviese
contexto desde el momento uno y actuar como mi compañera de trabajo.

Además, he usado herramientas de reconocimiento de voz para verbalizar ideas y
convertirlas en texto, ya que la forma más natural de explicar una intención no
es escribirla desde cero, sino hablarla primero y después ordenarla.

En este trabajo la IA se ha usado principalmente para traducir intención
a código y documentación. Esto incluye código Python, archivos de configuración,
documentación Markdown, pruebas, comandos, scripts auxiliares, LaTeX, TikZ, Typst,
diagramas y figuras. El código no es solo Python, hay código en una figura hecha
con TikZ o Typst, en una plantilla, un archivo YAML o un registro JSON de telemetría.
En todos esos casos la IA ha servido para acelerar la ejecución de decisiones que yo
tomaba, revisaba y corregía.

La metodología seguida no ha sido pedir «Hola, hazme el TFG». El repositorio se pensó
desde el primer documento para trabajar con la IA como compañera con especificaciones, planes,
revisiones, documentación actualizada, trazabilidad de requisitos, pruebas y registro de decisiones.
La técnica que he seguido se conoce como _Spec Driven Development_, antes de realizar
una implementación se define una especificación de lo que se quiere conseguir, se discute, se revisan
los casos límite y se convierte la intención inicial en un conjunto de requisitos concretos.

La parte de las preguntas y respuestas con el modelo ha sido central. El proceso partía de
una idea mía, extensa, pero incompleta. El agente me hacía preguntas, yo respondía, se corregían
supuestos, matizaba mis intenciones, y así cuadrando la intención hasta una especificación y plan
claros. Así quedaba registrado qué idea se iba a ejecutar, cuáles eran los límites y qué decisiones se
tomaron. Tras la implementación he revisado el resultado, comparado salidas, pedido revisiones adicionales
y corregido lo que no encajaba. Gracias a la IA se ha iterado más rápido, pero las decisiones del
alcance del trabajo, la extensión y criterio físicos, la interpretación de resultados y la dirección
general han sido mías.

En el repositorio público se puede observar toda la documentación de soporte que se fue generando para
entender qué se estaba haciendo. Hay planes, especificaciones, revisiones, documentación del simulador,
tablas de trazabilidad, requisitos, instrucciones de mantenimiento, principios de trabajo y
archivos `AGENTS.md` que explican a los agentes cómo deben comportarse dentro del proyecto.
Siempre se dice que hay que dar contexto a la IA, pero nunca leo sobre gente que obligue a la IA
a una trazabilidad experimental completa.

La primera iteración del simulador fue el ejemplo más claro de la metodología. Yo no partía de
«haz un simulador para el TFG», sino de una intención concreta: cómo quería que
estuvieran organizados los módulos, qué opciones debía tener el programa, qué
tipo de escenarios quería, qué datos debían generarse y cómo quería estructurar
la ejecución. La IA ayudó a convertir esa intención, expresada en lenguaje
natural, en código Python y en archivos de configuración como JSON,
YAML o TOML.

Después de esa primera versión no se aceptó lo generado y ya está. Hubo muchos
_refinement_ para ajustar casos, cambiar parámetros, detectar fallos,
mejorar escenarios, revisar salidas, ejecutar pruebas, rehacer partes y volver a
comprobar. Se dejaba al agente trabajar en el ordenador: editar archivos,
lanzar comandos, ejecutar tests, leer errores y proponer la siguiente corrección.
La IA no contestaba en un chat, estaba controlando el entorno de desarrollo para cumplir
con un objetivo verificable.

Se creó documentación actualizada del simulador sobre arquitectura, uso, escenarios,
telemetría, validación, requisitos, pruebas y estado de cada parte. Esa
documentación servía para mí, para cualquier persona que pudiera consultar el
proyecto en GitHub y también para la propia IA, porque le daba contexto sobre el
proyecto. Si había una duda sobre un módulo, un escenario, una métrica o una
decisión de diseño, la respuesta dependía de la documentación escrita previamente
en el repositorio. Así se avanzó de manera ordenada, mediante múltiples iteraciones entre varios agentes, diferenciando entre implementación y revisión, algo que habría sido imposible sin ese contexto.

El código resultante está estructurado de forma modular y con buenas prácticas de
software, pero sin ofuscar la parte importante del trabajo, física, aeroespacial y
control. Las funciones relacionadas con la dinámica, los sistemas de referencia, la
integración, el control o el entrenamiento de redes se han documentado con nombres
claros, comentarios y explicaciones.

La IA también se utilizó para crear herramientas auxiliares que no son el núcleo
del simulador, pero que facilitan trabajar con él: scripts, comandos, utilidades
de análisis, generación de resultados, revisión de documentación y apoyo a la
reproducibilidad.

También he usado IA en la memoria para el apoyo de tareas esencialmente de programación.
La redacción, es decir, la intención de lo que se quiere decir y defender, es enteramente
mía. Pero el sistema de composición tipográfica es código, y se escribe en el mismo editor que Python. Por eso la IA ha
trabajado con los preámbulos, parámetros de tablas y figuras, referencias, maquetación y
trabajo general con las figuras.

Estas últimas son un caso especialmente importante. Ninguna es una imagen generada con IA
generativa de imagen, sino diagramas hechos con código vectorial y Python, código que se modifica
y ejecuta como cualquier otro. He usado Codex y Gemini para generación, ajuste y refinamiento
de esas figuras, *siempre* partiendo de una intención mía. Qué debía mostrar el diagrama,
qué elementos había de contener, una propuesta de colocación y paleta de colores. Todas las figuras
tienen una ficha en Markdown que recoge la intención, convenciones y forma de trazabilidad.

Sin estas herramientas no habría podido hacer figuras con ese nivel de calidad y flexibilidad. La
IA entiende bien este tipo de código tipográfico y vectorial. Así, he podido disponer de figuras
hechas a medida en el trabajo en vez de imágenes genéricas. Esto, a mi juicio, muestra el potencial
real. Permitir que cualquiera, incluidos todos los investigadores y científicos, puedan usarlas para
artefactos que, de otra manera, no harían. El experto define el qué y el por qué; la IA rellena el cómo.

Otro aspecto relevante del trabajo ha sido la verbalización. A menudo he usado el habla como
interfaz principal para explicar ideas, ya que es la forma más natural de comunicar intención.
Esto no es exactamente IA generativa, sino reconocimiento de voz y flujo de trabajo,
pero ha sido importante para este TFG. He usado herramientas locales propias, como Voice Stall,
para pasar voz a texto y expresar ideas largas antes de convertirlas en planes o instrucciones
para agentes.

Como cierre, sí, he usado IA generativa para programación, documentación, consulta de información,
coherencia lingüística, generación y ajuste de figuras, revisión de código, análisis del repositorio,
escritura de scripts, labores de composición tipográfica, _refinement_ de especificaciones con planes y ejecución de
flujos de trabajo agénticos. Asumo plenamente la responsabilidad sobre la originalidad, veracidad, rigor y autoría de este
documento. A mi juicio, este uso ha sido parte de mi aprendizaje como próximo Ingeniero Técnico Aeroespacial y
una competencia profesional que será muy demandada. Gracias a usarla así durante el curso
puedo explicar qué herramientas empleo, procedimientos, límites, revisión y cómo se puede usar la IA sin
renunciar a la originalidad humana. Puedo enseñar este repositorio y no solo afirmar que usé IA, sino cómo;
y lograr confianza de terceras personas para compartir el conocimiento.

Igual que no tendría sentido hacer en 2015 un trabajo ignorando Internet y buscando
enciclopedias en papel, tampoco me parece razonable ignorar herramientas que ya
forman parte real del trabajo de ingeniería en múltiples empresas, de forma más acusada en Estados Unidos.
La diferencia está en el uso, sustituto o multiplicador de capacidades. En este TFG la he usado para
lo segundo. Para mí este es el camino. No prohibir o demonizar a la IA generativa, sino
usarla de forma responsable para aumentar la complejidad de lo que se puede alcanzar,
programar mejor con menos experiencia y producir material de calidad.
