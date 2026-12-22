# Revisión de aventura, interacción y comodidad

[Auditoría C0 y diseño jugable C1 de la campaña](campana_c0.md)

## C2 · Tras las huellas

La [orilla](../scenes/worlds/world1/exploracion1_orilla_isla.tscn) permite caminar con
WASD, flechas o clic. Las huellas del palmar y la arena rodean la piedra. La concha
es opcional. Al apartar el tronco, el viento acerca la hoja si sigue en la playa.
Una partida lineal con el tronco abierto recupera la hoja pendiente al cargar.
La salida sigue siendo el primer encuentro con los animales.

El nodo Vegetacion contiene el terreno por capas, los caminos, las casas y la flora.
Los rectángulos de paso bloqueado se editan en la raíz y siguen a Piedra e Islote.
Conservar los nombres de Spots para reanudar partidas. El suelo anterior queda
oculto como referencia de límites de cámara. Probar con validate_island_shore y
validate_learning_flow en el ejecutor del proyecto.

## C2.1 · Vida en la orilla

El [ambiente de la playa](../scripts/worlds/world1/shore_life.gd) usa la cámara
para separar islas, aves, reflejos y hojas cercanas. Ajustar depth en Life para
cambiar la intensidad. El suelo, las dos rutas y los objetos interactivos
conservan sus coordenadas. El cangrejo se refugia al acercarse y las mariposas
se apartan. Ninguno cuenta para los descubrimientos. Examinar la concha produce
un anillo visible. Las pisadas sobre arena dejan marcas que se borran.

El mar sigue en el catálogo de audio. Wind y Birds pertenecen al bus Ambiente
y se atenúan por distancia. Movimiento reducido detiene la brisa, la fauna y
las capas adicionales. El modo de captura de validate_island_shore informa
la media y el percentil 95 del tiempo entre fotogramas en reposo.

## C3 · Ayudas en los caminos

Las [pistas del tablero](../scripts/features/grid_paths/trail_clues.gd) se consultan
antes de empezar a trazar, con clic o con el cursor y la tecla de aceptar.

| Lugar | Acción del jugador | Resultado |
|---|---|---|
| Aldea | Tocar una casa | Un aro identifica al animal que busca esa casa. |
| Bosque | Tocar una casilla libre | Deja una marca de planificación. Tocar de nuevo la elimina. La cuarta sustituye a la más antigua. |
| Monte | Tocar el suelo después de Listo | Se abre una ventana en la niebla que incluye las cuatro casillas vecinas ortogonales. |
| Costa | Tocar una casa después de Listo | Se lee el destino hasta elegir otra casa o empezar a trazar. |

Las pistas son temporales. El guardado conserva los caminos y la variante.
Al dejar una ruta en el bosque se comprueba si todavía existe una salida
individual para cada animal pendiente. Esto puede detectar callejones sin
salida, aunque no garantiza que todas las rutas restantes sean compatibles.

Para la primera visita se eligen variantes con 2 giros en la solución de referencia
del primer tablero, 15–16 en el bosque y 20–21 en el monte. La costa añade
el puente. Son criterios de selección, nunca condiciones para aceptar el trazo.
La repetición vuelve a usar el catálogo completo. Las variantes guardadas,
los tableros de autor y las invitaciones de Aldea 2.0 conservan su propio flujo.
Comprobar con validate_campaign_clues, validate_adventure y validate_replayability.

## C4 · Prototipo de casa habitable

Al acertar una palabra en Casa, tocar el objeto y después su destino o arrastrarlo.
El clic atraviesa las partes transparentes y selecciona el dibujo visible más alto.
El botón Mover selecciona un objeto. Cambiar recorre los disponibles. Con teclado,
entrar en Mover, ajustar con flechas y confirmar con Intro. Escape o botón
derecho cancela. Continuar conserva la última colocación confirmada. Se puede
seguir con los ejercicios sin decorar. La vista de edición se oculta durante
la escritura y no aparece en la práctica libre.

Tras los cinco aciertos aparece la misma visita para todos. Kalin camina con
flechas, WASD o clic en el suelo. Tocar un objeto permite repasar su nombre.
Seguir abre la escritura con el mismo espacio de respuesta. Taller y Comida
también continúan sin ofrecer paseos entre bloques. Se mantienen los encargos
obligatorios en sus respectivas misiones.

El [editor de muebles](../scripts/features/exercises/room_arranger.gd) reserva
el acceso a la puerta y comprueba el apoyo de los objetos. El plato y la comida
acompañan a la mesa hasta que se colocan por separado. El checkpoint opcional
room_layout de world2_level1 asocia la palabra a un par de coordenadas locales
confirmadas. Al cargar partidas sin él se usa el acomodo original.

## C4.5 · Rincones para compartir

En world2_mission1 hay tres encargos obligatorios que pueden atenderse en
cualquier orden. La posición del vecino fija la modalidad aunque cambien los
animales y las palabras. El primer vecino pide el objeto en español. El segundo
describe una necesidad sin nombrar el objeto. En ambos casos hay que ir al
taller, escribir en maya y transportar la creación.

El tercero pide una palabra en maya. La casa se abre al terminar el primer
diálogo. Si se cancela, basta volver a hablarle para entrar. Las pistas clave
se subrayan en la petición y en el taller. Tocar el mueble o usar Cambiar y
confirmar con Recoger. La selección solo ilumina el dibujo. Pista repite el
pedido, explica la utilidad, reduce la búsqueda a dos objetos y finalmente
traduce. Volver cancela. Al recoger, Kalin sale junto al taller y debe regresar
al vecino. La distribución de la casa queda intacta.

La partida conserva los encargos, las ayudas usadas, los errores y el objeto
transportado. Salir durante la búsqueda permite reabrirla desde el exterior.
La entrega de casa registra reconocimiento y uso sin premiar de nuevo ni
acreditar escritura. Se respetan las entregas y los objetos que ya llevaba
Kalin en partidas anteriores. Ver validate_room_arranger, validate_adventure
y validate_revision_outcomes.

## C5 · La mesa de Áak y el Taller

Ejecutar historia6_objetos_a_la_medida.tscn. Tras la presentación de Áak se
puede tocar el plato, arrastrarlo al tablero o usar Poner el plato. Los cuatro
adjetivos cambian la mesa. Comparar el ancho disponible con el de los dos platos
determina si caben. Solo se registra la elección cuando el segundo plato queda
colocado. Se guarda la última cualidad y se respetan partidas ya resueltas.

En level3_hechizos_adjetivos.tscn las tarjetas guiadas plantean una necesidad
para cada combinación de mobiliario y comida del capítulo. Tras un error se
muestra el objetivo directo. La escritura conserva su consigna original.
Validar con validate_narrative_continuity y validate_revision_outcomes.

## C5 y C6 · Ensayos en Taller y Comida

Al combinar dos tarjetas, comparar el objeto original con la propuesta antes de
crear o servir. Quitar cualidad conserva el sustantivo. Una mezcla fuera del
catálogo pide probar otra. El ensayo no consulta la respuesta correcta, no
registra evidencia y no otorga puntos. Se oculta al escribir o confirmar.
En el Taller, combina una silla y una cualidad y pulsa «Probar peso».
Cambia la cualidad con la calabaza encima para comparar la estabilidad.
Con la hamaca, pulsa «Colgar» y luego «Separar» o «Acercar» para comparar
su longitud con la distancia entre los árboles. Solo «Crear» confirma el intento.
Los pedidos nuevos incluyen ambos retos. Se respetan las listas ya guardadas.

El plato pequeño recibe una naranja y el grande tres. Las flores acompañan
la cualidad de belleza y el aroma aparece sobre la comida deliciosa.
Los planes nuevos incluyen un turno en la cocina por cada pedido, incluso con
vocabulario aprendido. Los planes guardados conservan su secuencia.
En los turnos guiados de la cocina, Kalin camina con WASD o flechas y usa E
en el puesto resaltado. Un clic en un puesto lo lleva hasta allí y lo activa.
El pasillo de la despensa permite situarse frente a cada ingrediente.
Tras dos segundos quieto junto a una estación aparece E. La flecha del plato
indica cuándo emplatar. Ayuda pausa el recorrido y permite consultar seis
pasos sin cambiar el pedido. Con movimiento reducido las pistas quedan fijas.
El pedido distingue ingredientes enteros, cortados y mezclados. La tabla
requiere dos trazos hacia abajo y el tazón dos vueltas siguiendo las flechas.
Se puede tomar el plato antes del ingrediente o después. Se conserva al
cortar, mezclar y cambiar de alimento sólido, incluso al reanudar el pedido.
El agua se lleva en su vaso y deja el plato en el puesto.
También se aceptan las teclas indicadas. La franja inferior cambia la cualidad.
Salvo el agua, los alimentos se emplatan antes de entregarlos al vecino.
El guardado conserva alimento, cualidad, preparación y emplatado. Un gesto
a medias se reinicia. La escritura mantiene la práctica asistida con tarjetas.

En la práctica con tarjetas del mercado, seleccionar un alimento de la milpa muestra su origen y la
porción. Con una cualidad válida, «Emplatar» permite revisar la presentación.
La tabla permite cortar fruta, rebanar plátano, partir calabaza o mezclar
la comida. La cualidad puede cambiarse sin repetir el corte. «Deshacer»
restaura el ingrediente entero y «Retirar» vuelve a la comparación. Cambiar el ingrediente descarta el montaje.
El ensayo es temporal y solo «Servir» evalúa el pedido. En los aciertos
se entrega la presentación elegida. El agua, los pedidos sin cualidad
y el recuerdo escrito conservan la entrega directa.

Probar con validate_revision_outcomes en las dos dimensiones de pantalla.

## Continuidad narrativa vigente

El portal lleva a Kalin desde su cuarto hasta una isla durante un huracán. Sólo
la tormenta dispersa las páginas y apaga sus palabras; también daña los caminos y
los hogares. Kalin conserva la cubierta y recoge una primera página en la orilla.
Los vecinos encuentran hojas físicas al reabrir los senderos; en el reencuentro
reúnen también las que aún están apagadas. Comprender y usar sus palabras devuelve
la tinta y la luz. El libro conserva los caminos vividos, incluido el de vuelta;
Miis propone esa posibilidad al observar la marca de la cubierta, antes de que
Kalin pueda comprobarla. Las páginas no aparecen como pago de un encargo.
Su magia básica puede apartar una palmera, pero crear objetos y darles cualidades
requiere las palabras del libro. Son reglas de esta ficción, no afirmaciones sobre
las prácticas culturales o la lengua maya.

Kalin deja un dibujo de casa sin terminar antes de cruzar por curiosidad. Primero
busca regresar, decide abrir el camino con los vecinos y después extraña su cuarto
mientras encuentra un lugar entre sus amigos. Al final vacila antes de despedirse.
Peek' confía el cuidado de los caminos a otros para acompañarlo; Miis invita a su
rincón; Kaax pide ayuda; Áak observa el espacio que necesitan dos platos. Los
habitantes aportan conocimiento, trabajo y semillas: el regreso se consigue con
su ayuda recíproca.

El reencuentro tras reparar los caminos recupera las visitas; la casa ofrece
refugio; las cualidades permiten que todos tengan sitio; la comida necesita
escuchar peticiones y el tianguis organiza el reparto. El último encargo,
**Un lugar para volver**, nace del deseo de Kalin de dejar un espacio para las
reuniones futuras. El portal primero señala un camino, después abre el paso al
reunir lo aprendido y sólo se cruza tras la despedida. Contar registra las semillas;
al confirmar una cantidad, una bandeja muestra el resultado. No cambia los números,
la tablilla ni la evidencia educativa. Reanudar muestra la cantidad confirmada sin
volver a animar su llegada ni registrar otro reparto.

Tras dos rondas guiadas, el patio muestra una vez el paso de 19 a 20 y 21. Elige
el orden de la milpa, el jardín y la plaza. Cada espacio recibe dos repartos.
En las rondas 4 y 7 se interpreta la tablilla, y en las rondas 5 y 8 se
completa una canasta leyendo la meta solo en maya. Cada vecino siembra en su parcela. Las demás conservan la escritura. Camina con WASD y
pulsa E frente al vecino cuando aparezca la pista. También puedes hacer clic en el animal, el cultivo o el letrero. El crecimiento de las plantas
refleja los repartos completados. La integración física del patio y la cocina
en la aldea del postjuego queda para la ampliación del mapa.

En el Sak Beh, Kalin puede caminar en dos ejes y apartar las zarzas para
seguir hasta el portal. Cada expresión de cortesía descubierta enciende una
luz del arco. Las cuatro son necesarias para entrar. «Buscar luz» conduce a Kalin
hacia un elemento pendiente. El sol desciende detrás de las colinas. La noche avanza según el punto más lejano alcanzado y se
conserva al volver atrás o reanudar la partida.

El santuario reparte las ocho páginas entre los amigos y el altar del libro.
La cámara sigue a Kalin. Las partículas y el halo dorado indican la estación
activa. Acércate con WASD o flechas y pulsa E, o toca el halo para
caminar hasta ella. Cada respuesta recupera una página del anillo. Los objetos
creados se exhiben en pedestales. Con ocho páginas, vuelve al centro para abrir
el portal. En el libro, deduce qué cualidad aplicar y qué pedir usando la imagen
y la situación. Ayuda o un primer error muestran el encargo explícito. Lleva
la petición al libro antes de continuar. En las cuatro conversaciones finales,
elige la expresión de cortesía en maya. Al abrir el umbral, las páginas
encienden el camino de vuelta en 8,4 segundos. La cámara se acerca al umbral. El movimiento reducido acorta la secuencia.
La partida recuerda si estabas caminando o resolviendo un reto.

Al abrir el portal se elige a uno de los doce amigos en el propio santuario.
El libro muestra la última entrega confirmada para ese animal o su retrato si no
hay una entrega registrada. La preferencia se puede cambiar antes de cruzar,
se guarda sin añadir evidencia educativa y reaparece en el cuarto y el álbum.
Los doce amigos se reúnen en el último plano nocturno mientras Kalin se aleja. En el cuarto, arrastra
desde la casa hasta el amigo del recuerdo o usa **Trazar** para completar el camino.
Si ya terminaste el trazo, se conserva al volver a la escena.

El regreso reconoce algo vivido; el cierre no presenta la aventura como un sueño.

Las cinemáticas esperan **Continuar** de manera predeterminada. **A tu ritmo**
permite activar su avance automático; cambiar esa preferencia conserva el momento
actual. La preferencia vive con los ajustes de comodidad, fuera de la partida.
Las poses de proteger el libro, pensar en casa y despedirse mantienen el estilo de
recortes. Kalin intenta retener la hoja que arranca el viento; sostiene el libro
con la mirada baja al extrañar casa; vacila durante la frase de despedida y saluda
después. Kalin cruza una sola vez, en el santuario. El epílogo empieza en el cuarto. La mesa se ensancha sobre el mismo
suelo y Áak baja el segundo plato desde su mano al nuevo espacio. Al restaurar,
la transformación ya presentada queda resuelta; el movimiento reducido conserva
el resultado y la pausa detiene el trabajo de presentación.

Los puntos del jardín guardan diseños para construir copias libremente. No compran
el conocimiento de las palabras ni condicionan la magia de la campaña. La
despedida utiliza el sonido de pasar página, sin anunciar una respuesta correcta.

Se conserva el orden de escenas, los índices de momentos y el formato de partida 9.
Los apartados fechados siguientes describen ampliaciones anteriores; este apartado
define la continuidad actual. La revisión con hablantes y las sesiones con niños
siguen pendientes: las pruebas automáticas no certifican su comprensión ni su recepción.

## Ampliación del 24 de octubre de 2026

El objetivo es aumentar las decisiones y las consecuencias dentro del mundo,
conservar el estilo de recortes y los saltitos al caminar, y facilitar la
interacción en teléfono horizontal. La comprensión y el ritmo con niños quedan
pendientes hasta que el equipo pueda realizar esas sesiones.

### Recorrido

- Casa → paseo → **Rincones para compartir** → historia 6. Tres entregas entre
  seis necesidades para preparar lugares de descanso, vigilancia y merienda.
- Taller → paseo → **Una fiesta a la medida** → historia 7. Tres entregas con
  combinaciones de objeto y cualidad que ya existen en los ejercicios.
- Comida → historia 8 → encargos de la aldea → repaso del portal → **Recuerdo del santuario** → despedida narrativa → regreso a casa.
- Tras contar en el tianguis, Kalin ve el sendero en el libro. La flecha de la aldea conduce al Sak Beh. Elige un retrato en el santuario y confirma el cruce. El último trazo conduce al amigo elegido.
- **Mis encargos** permite consultar las peticiones conocidas y seleccionar cuál
  preparar. No revela palabras mayas. Las entregas conservan una pose de uso:
  descansar en la hamaca, sentarse, utilizar una mesa o compartir comida.

Las partidas en curso conservan su punto de continuación. Para revisar los tramos
nuevos sin reiniciar la partida, se pueden abrir sus escenas directamente con F6
o repetir el nivel anterior desde el mapa.

### Recordar, reconstruir y escribir

`RecallPanel` comienza por escritura libre en cada ronda de recuerdo y encargo.
El primer error activa huecos sobre las partes pendientes. Una respuesta que añade al menos una corrección válida mantiene los huecos; una respuesta sin correcciones nuevas activa Bloques. No hay selector ni
botón de tarjetas durante el recuerdo. Se conservan las partes correctas de una
frase. Una respuesta vacía o unas casillas incompletas no consumen un intento.
El libro continúa disponible, y consultarlo mantiene la marca de apoyo.
Los fallos al escribir un encargo se conservan al cerrar el taller y se incorporan
a la evidencia de la entrega, junto con los apoyos utilizados.

Los bloques usan piezas y casillas de igual tamaño, sin campos de texto visibles.
Conservan fondo y borde durante el arrastre y después de colocarse. Se pueden
intercambiar, mover entre palabras o devolver al banco. Con toques o teclado se
selecciona una casilla y luego el destino. Las piezas colocadas conservan una referencia
atenuada en su posición del banco: tocarla o arrastrar la pieza hasta el banco la devuelve.
La vista previa queda centrada bajo el cursor. Deshacer restaura la última disposición. El guardado conserva
las casillas vacías, el orden, el apoyo alcanzado y hasta veinte acciones de historial;
los borradores del formato vigente conservan el tablero.

Completar y Bloques registran reconstrucción apoyada. Las escrituras correctas
sin ayuda se cuentan aparte; sólo recuperaciones en situaciones semánticas
diferentes pueden aumentar el número de situaciones del libro. Las cifras de
reconstrucción y escritura se incluyen en la descripción del estado del libro.
Los bloques son fragmentos gráficos, no una segmentación lingüística en sílabas.
Las teclas adicionales de acentos y cierre glotal conservan la decisión del autor.

### Presentación y teléfonos

- Durante la escritura de Taller y Yo quiero sólo aparecen los campos editables,
  sin repetir las respuestas en tablillas. Las tarjetas usan destinos contenidos;
  confirmar el acierto muestra el resultado ilustrado.
- Se mantiene el diseño 1280 × 720 con escalado proporcional. La ventana de
  escritorio admite 640 × 360 a 1920 × 1080. La exportación móvil usa horizontal
  con giro entre sus dos orientaciones horizontales.
- `ScreenLayout` y los perfiles editables de `data/layouts/` activan una composición
  compacta hasta 1024 píxeles de ancho y en dispositivos táctiles/móviles. Aumentan
  texto y controles, reorganizan el mapa y reducen indicaciones duplicadas.
- Durante la escritura del taller y comida se utiliza un único panel: desaparecen
  los huecos de construcción que repetían los campos. El contador de comida usa
  siempre el total de la actividad.
- Al acertar, ese panel muestra una ilustración amplia, la frase maya y su significado.
  Se mantiene hasta Continuar y se restaura al reanudar. La casa también utiliza el
  total completo de peticiones en su celebración.
- Los paseos conservan la petición en una tarjeta visible durante la elección. Las
  tres opciones quedan dentro de pantalla incluso en los extremos de la cámara.
  La ayuda busca la respuesta correcta en el orden barajado. Kalin, los animales y
  los objetos entregados usan capas coherentes: el personaje pasa delante del conjunto.
- Paseos y encargos seleccionan sus tres necesidades en conjunto para evitar repetir
  objetos. Al continuar se conservan las peticiones conocidas o resueltas; si un checkpoint dañado
  repite objetos, sólo se cambian las necesidades que todavía no se han presentado.
- En teléfono, el libro muestra una entrada amplia por página. Conserva categorías,
  navegación, ejemplo y significado. En escritorio mantiene las dos páginas.
- El teclado virtual tiene controles de confirmar y cerrar y se procura mantener
  visible el campo activo. Este comportamiento debe verificarse en los dispositivos
  y exportaciones finales; las capturas de escritorio no certifican un teléfono real.

### Correcciones y consolidación

- La aldea utiliza los doce animales ya presentados: tres destinatarios variables
  y tres vecinos adicionales con conversaciones breves. Cada especie tiene su propia
  casa SVG. La selección se guarda y se conserva al reanudar; los encargos ya iniciados
  mantienen sus dueños. El vocabulario futuro queda fuera del reparto.
- Los fondos nuevos conservan el paisaje y retiran las casas incrustadas de los
  destinatarios. Paseos, misiones y visita libre comparten la instalación
  de viviendas mediante `VillageResidents`. Los encargos se duplican antes de cambiar
  de destinatario para respetar los recursos de autor.
- Los muebles entregados usan una composición física independiente de los ejemplos
  didácticos. Ya no muestran la copia tenue utilizada para comparar tamaños. La pose
  se ajusta al rectángulo real de la imagen, incluida la hamaca pequeña; la celebración
  conserva la escala del mueble y su ocupante.
- El contexto de aprendizaje utiliza actividad, destinatario y contenido; la semilla
  identifica sólo el intento. Reordenar una petición deja de simular otra situación.
- Guardado versión 6: conserva páginas, práctica, encargos y progreso del contrato
  vigente. Los formatos retirados se rechazan sin convertir sus datos.
- Reducir movimiento retira los rebotes de llegada y de diálogo, las sacudidas y los
  pulsos de los controles afectados. La caminata habitual mantiene sus saltitos.
- `LearningContext` define la identidad de los intentos. `ExerciseRecallFlow`
  comparte modalidades, presentación y tipo de resultado entre ejercicios. `VillageUseMotion` comparte las acciones de uso.
- Los borradores se guardan tras 350 ms sin escribir. Cambiar de escena, pausar o
  salir sigue produciendo un checkpoint inmediato.

### Verificación

`tools/validate.ps1` descubre las suites, incluidas `validate_game_expansion.gd`,
`validate_debug_answer.gd`, `validate_block_interactions.gd`, `validate_village_life.gd`,
`validate_village_dialogue.gd` y `validate_village_composition.gd`.
La prueba nueva comprueba el contexto semántico, reconstrucción con arrastre,
restauración desde JSON, encargos, páginas parciales del portal, movimiento y
controles dentro de pantalla. El recorrido completo incluye las misiones nuevas.
La suite de vida en la aldea comprueba composición sin respuestas, restauración del
borrador, ajuste de las hamacas para los doce animales, casas, diversidad del reparto
y persistencia de habitantes y conversaciones.
La suite de diálogos recorre las 444 combinaciones de animal y pedido, comprueba
las tres peticiones y dos agradecimientos, los quince saludos y diez comentarios tras
ayudar por animal, sus ciclos sin repeticiones y la reanudación de conversaciones
con vecinos y amigos ayudados, también desde el segundo globo.

### Voces de los habitantes

`data/dialogue/village_dialogue.json` es la fuente revisada del catálogo generado
`scripts/features/village/data/village_dialogue_catalog.gd`. Contiene 2.520 textos españoles
para la aldea: 1.332 peticiones, 888 agradecimientos, 180 saludos y 120 comentarios tras
ayudar. Cada combinación
de los doce animales con los 37 tipos de pedido tiene sus propios textos. Se
personalizan las copias de los encargos después de elegir sus destinatarios; sus
respuestas mayas y sus cualidades no cambian. El caparazón sólo aparece en la voz
de Áak. Kay prepara los muebles para sus visitas de la orilla.

Cada pedido contiene los bancos `requests` (tres peticiones) y `thanks` (dos
agradecimientos). Se eligen por separado según la semilla, la escena, el habitante
y el pedido; las seis parejas de textos pueden aparecer. Ambas variantes permanecen
estables durante la visita y al reanudar, también en las opciones, las tarjetas del taller, la
mesa y los avisos de error. No se modifican las respuestas ni el formato de guardado.
Los vecinos y los amigos ya
ayudados rotan quince saludos propios sin repetir hasta completar el banco. Los
amigos ayudados añaden uno de sus diez comentarios sobre la ayuda y su vida en
la aldea, en lugar de repetir el agradecimiento de entrega. Los vecinos no usan
estos comentarios, pues no han recibido un encargo. La conversación avanza su
contador al terminar, no al abrirla, y guarda su posición
en el campo opcional `greeting_visits` del formato vigente. Al continuar un diálogo
abierto se conserva la frase y la línea, incluso tras saludar varias veces.

### Revisión de las 444 composiciones de resultados

Se generó y revisó un atlas de 37 resultados por doce habitantes. Las sillas
quedan detrás del animal, las mesas y alimentos a su lado y la hamaca utiliza
postes traseros y tejido frontal independientes. Los tamaños mantienen su
diferencia; los adornos, refuerzos y aroma identifican las cualidades del pedido.
Los platos, comida y agua descansan sobre un petate. Kay permanece junto al agua
y recibe el mobiliario para sus visitas, como indican sus diálogos.

`VillageUseArt` reúne 33 SVG de uso en el escenario, derivados sin modificar las
ilustraciones originales. Se retiraron las sombras pegadas a los personajes para
que no giren con ellos dentro de la hamaca. El punto de apoyo de cada animal usa
los píxeles visibles de su ilustración. Las capas son: casas 0, muebles 1, animales
2, tejido de hamaca 3, Kalin 4 y opciones 6. El rótulo de transporte sólo aparece
cuando se lleva un objeto y se sitúa sobre el paisaje, debajo de la cabecera.

`validate_village_composition.gd` comprueba las 444 combinaciones en tres posiciones
de la animación, profundidad, caras despejadas, cualidades visibles y reanudación
en los seis paseos/misiones. Con renderer real exporta el atlas y capturas dentro
de la aldea, incluyendo escritorio y teléfono horizontal:

```powershell
.\tools\validate.ps1 -GodotPath $env:GODOT_BIN -Suite validate_village_composition -CaptureDirectory "C:/ruta/a/capturas"
```

Las nueve variantes SVG añadidas al catálogo ampliado se regeneran con `python tools/build_combination_art.py`; los demás SVG permanecen editables en `Arte/aldea/uso/`.

Para generar capturas actuales con un renderizador real:

```powershell
.\tools\validate.ps1 -GodotPath $env:GODOT_BIN -Suite validate_game_expansion -CaptureDirectory "C:/ruta/a/capturas"
```

Se revisan composiciones a 1920 × 1080, 1280 × 720, 960 × 540 y 640 × 360.
Se realizó un testeo exploratorio en InnovaFest de Mérida, principalmente con participantes de finales de preparatoria e inicios de universidad, en una laptop y una partida compartida. Aporta observaciones de usabilidad, no evidencia de aprendizaje individual ni de aceptación infantil. Siguen pendientes las pruebas con el público infantil y la exportación móvil en hardware objetivo.

## Registro anterior

Implementación del 22 de octubre de 2026. Las decisiones de ritmo y comprensión
son hipótesis de diseño: todavía no se han observado sesiones con niños.

## Paseos jugables

- **La casa cobra vida**, después del Mundo 2: visitar a Miis, Kaax y Peek',
  interpretar para qué necesitan un objeto y elegir un hechizo sobre el escenario.
- **Una aldea a su medida**, después del Mundo 3: resolver necesidades de espacio,
  resistencia y decoración con las cualidades ya practicadas.
- Cada paseo tiene tres encuentros opcionales. Se puede seguir el sendero hasta
  la salida sin resolverlos todos. Una elección distinta permite volver a intentar;
  al resolverla, el objeto queda junto al personaje y se guarda.
- Los hechizos muestran palabras e ilustraciones: se registran como **práctica
  apoyada**, nunca como recuerdo libre ni como una prueba de retención.
- En el descanso entre práctica y recuerdo de casa, taller y comida aparece
  **Salir a caminar por la aldea**. Al volver se conserva la petición pendiente.
- La salida posterior a un nivel vuelve a su capítulo correspondiente, incluso
  si antes se usó ese mismo paseo como descanso.

Los encuentros se editan desde recursos `VillageEncounter` y `VillageTask` en
las dos escenas de paseo. El contenido no introduce nuevas frases en maya.

## Volver a practicar

Tras completar el Mundo 4, el mapa ofrece **Visitar la aldea**. Abre una visita
independiente con tres encargos, seleccionados con el criterio de evidencia que
ya utiliza la misión. Conserva sus entregas y borradores al interrumpirla.
Volver al mapa recupera el destino de la aventura principal. Una visita terminada
permite iniciar otra, conservando los descubrimientos y la evidencia existente.

Esto no equivale a un sistema de repetición espaciada entre días: no se afirma
que dos usos durante una partida demuestren retención a largo plazo.

## Correcciones

- Los cuatro tableros empiezan sin el panel de escritura superpuesto.
- Pedir práctica antes de que exista una pregunta no muestra una respuesta ajena.
- El taller conserva borradores por destinatario, tanto escritos como con tarjetas,
  y restaura el panel abierto al continuar desde el archivo de progreso.
- La ayuda diferida de exploración no transforma un borrador restaurado en tarjetas.
- `Esc` cierra primero el taller o las elecciones del paseo; después permite pausar.
- Volver a tarjetas actualiza las etiquetas y guarda el cambio de modalidad.
- El resultado del taller utiliza el total de peticiones, sin mezclarlo con bloques de tres.
- Los errores al guardar tienen un aviso visible y una acción de reintento. Si la
  partida no pudo leerse, reintentar vuelve a leerla y no escribe datos vacíos encima.

Las teclas de vocales acentuadas y apóstrofo permanecen visibles tras la decisión del autor basada en el testeo exploratorio. La inserción conserva la posición y el foco de escritura.

## Presentación y comodidad

- Caminata con la ilustración original, saltitos y balanceo de recorte, conservando
  la identidad visual elegida por el autor. Reducir movimiento suaviza estos saltitos.
- Fondos de aldea de 5120 × 720, con margen después del sendero, cielo ampliado y
  límites de cámara calculados desde el dibujo para evitar cortes en los extremos.
- El paseo final tiene un claro al atardecer, plataforma de piedra y un portal
  luminoso propio. Las visitas de práctica conservan la salida al mapa junto a las casas.
- Menos partículas sobre Kalin para mantener visibles su cara y los objetos.
- Menú nuevo sin la acción de reinicio cuando aún no existe progreso.
- **A tu ritmo**, accesible desde el mapa y la pausa: reducir movimiento,
  evitar destellos de pantalla y mostrar el texto completo. Las preferencias se
  conservan aparte de la partida. Reducir movimiento elimina el vuelo del libro,
  el balanceo de exploración y la sacudida de pantalla; ralentiza las viñetas.
- Renderer Compatibility para este proyecto 2D, comprobado con OpenGL en el equipo
  de desarrollo. No se atribuye una mejora de rendimiento sin mediciones comparables.

## Gestos de las ayudas

- Los objetos de exploración, caminar, personajes, respuestas y botones muestran
  una pulsación en el lugar, con un pequeño anillo y sin recorrido de arrastre.
- Las tarjetas de objeto, cualidad, alimento y tamaño se arrastran desde la tarjeta
  hasta el hueco que acepta su categoría. Los extremos siguen a los controles.
- En los tableros, la manita recorre casillas adyacentes y evita rocas, fichas y
  caminos ocupados. Los niveles avanzados muestran sólo dos pasos; un camino
  parcial se retoma desde su punta. Si no hay ruta, se invita a rehacer el camino.
- Las ayudas siguen las transformaciones de la cámara y se retiran al ocultar
  el objetivo o salir de las elecciones del paseo.

## Verificación

`tools/validate.ps1` incluye una suite adicional,
`tests/validate_adventure_polish.gd`, con pulsaciones, clics y escritura mediante
eventos de entrada. Comprueba paseos y consecuencias, retorno desde descansos,
borradores desde JSON, tarjetas, visita independiente, preferencias y cobertura del
paisaje en los extremos de cinco exploraciones. Puede generar
capturas con renderer real:

```powershell
.\tools\validate.ps1 -GodotPath $env:GODOT_BIN -Suite validate_adventure_polish -CaptureDirectory "C:/ruta/a/capturas"
```

`tests/validate_tutorial_gestures.gd` comprueba clics sin desplazamiento, posiciones
con cámara, trayectorias y caminos parciales de los cuatro tableros, los cuatro
tipos de tarjeta, personajes y acciones de continuar. Admite el mismo argumento
`--capture` y forma parte de las suites descubiertas por `tools/validate.ps1`.

La variación desde la primera partida, los bancos de preguntas y los 48 tableros
con solución comprobada se documentan en [docs/replayability.md](replayability.md).

## Pendiente de validar o decidir

- Comprensión y duración real de las actividades con el público objetivo.
- Revisión de enunciados y contexto cultural con personas hablantes.
- Tamaño de texto ajustable: requiere recomponer y comprobar las pantallas actuales.
- Exportaciones finales y mediciones en dispositivos objetivo; el equipo no tiene
  instalada la plantilla de exportación de Godot 4.6.3.
- Ampliar gradualmente las situaciones del mundo y las animaciones de uso de cada
  objeto. Las pantallas de práctica y recuerdo siguen disponibles.

## Plaza y cierre vigentes

Antes del regreso, la aldea permite invitar gratuitamente a Áak o Miis a una mesa del
patio. El jugador puede acercarse o pulsar la mesa; la visita breve termina sola y
admite otra invitación después. Los vecinos utilizan una representación anclada
al mueble, conservando su posición. Pausar o consultar paneles detiene el tiempo;
guardar y volver conserva la duración restante sin repetir la llegada.
Este incremento no añade premios educativos ni otra despedida a la campaña.
Tras vivir el regreso a casa, el menú anuncia **Un lugar para descansar**. El
jugador acepta la invitación de Áak y Miis cuando lo desee, prueba mesa, silla o
hamaca y confirma una preferencia. Los objetos de prueba son temporales y gratuitos;
la decoración permanente conserva sus diseños. Al confirmar queda una guirnalda
de bienvenida en el patio, con reacciones y conversación posterior según la
elección. La lectura y la prueba son reanudables; repetir no añade puntos.
La sala de retos representa pequeñas peticiones de encuentro, conversación y
preparación, sin mostrar la solución antes de confirmar. Las combinaciones conocidas
varían según el historial. Una aportación compatible permite llevar voluntariamente
el mueble elegido al proyecto pendiente, también con apoyo. Las otras prácticas
siguen teniendo su encuentro o resultado aunque el premio ya esté saturado.
Los proyectos posteriores al final y su introducción siguen el
[plan del posjuego](postgame_plan.md).

La mesa de trazos permite guardar combinaciones conocidas como favoritos y comparar
dos ensayos ilustrados. Desde el resultado se puede pasar directamente a colocarlo
en el jardín del barrio visitado. Si faltan diseños, se muestran sus precios y una
confirmación explícita; cancelar conserva el saldo y el ensayo gratuito. Las copias
sólo se guardan al confirmar su colocación. Favoritos y diseños se conservan al
volver, sin añadir puntos ni resultados educativos por decorar.

Cada jardín admite un nombre propio. El proyecto de descanso habilita un letrero,
un borde de flores y la guirnalda de reunión, elegibles sin coste. Desde el editor
se guardan dos acomodos por parcela y se administran las copias del almacén y del
jardín. Eliminar una copia libera capacidad y permite deshacer durante la visita;
conserva el diseño comprado. Los acomodos reutilizan IDs y superficies, sin crear
muebles: una pieza faltante o un apoyo protegido conserva íntegro el jardín actual.

En la orilla, **Una merienda junto al estanque** permite invitar a Kay y Ch'íich',
elegir comida conocida y preparar una ración de cinco bocados por invitado con la
tablilla maya. Los apoyos permiten continuar sin coste. Al confirmar, Kay permanece
en agua y el ave usa su cuenco; la comida es temporal y el adorno elegido forma
parte de la reunión y de su recuerdo. Reanudar o repetir no compra ni fabrica muebles.

La sala permite elegir palabras, cantidades, caminos o una alternancia mixta.
Cada familia conserva su borrador y se puede dejar libremente. La numeración y el
trazado no se registran como aprendizaje de palabras. Consultar el libro conserva
la actividad y su pausa. Cantidades se habilita después del nivel de numeración.

Las misiones de Casa, Fiesta y Comida distribuyen los tres grupos en un recorrido
con profundidad, cámara y espacio entre aportes. Su orden es elegible. Las tarjetas
del taller reúnen los encargos; los habitantes y los letreros conservan la
interacción por toque, Tab y Enter.
Entregar coloca el objeto directamente en su lugar funcional, sin otro menú de
ubicación. El acomodo libre pertenece al jardín. Mirada, alcance y uso tienen
gestos específicos; la comida permanece en un recipiente apoyado, Ma’ax lleva
su porción con una mano visible, las aves alcanzan el recipiente con el pico y
Kay recibe desde el agua. La pausa y el movimiento reducido conservan los apoyos.

El formato vigente 9 conserva el recuerdo de despedida, la economía y el jardín.

Tras confirmar el descanso y la merienda, **La aldea que imaginamos** propone un
claro en la orilla. Ma'ax invita a probar descanso compartido y reunión de merienda;
Kalin elige el primer uso y uno o dos amigos entre Ma'ax, Áak y Miis. Inaugurar abre
un terreno seco conectado al barrio, con entrada, espacio decorable e interacción
propia. La elección cambia los objetos y la convivencia visibles. Kay conserva su
hábitat del estanque.

El mapa reconoce el claro dentro de la orilla. Se puede volver a pie, invitar a otro
grupo y cambiar el uso sin coste; el recuerdo de la inauguración conserva su grupo
y elección originales. Los objetos de reunión son temporales y no ocupan el almacén.
Las visitas posteriores no exigen preparar cantidades otra vez. Salir, consultar
el libro o cargar conserva las decisiones, sin nuevos premios ni evidencia de palabras.

Las invitaciones a la mesa y las reuniones de descanso, merienda y ampliación
ofrecen **Componer foto**. El jugador elige título, encuadre, pose y quién de los
invitados sale en la imagen. **Álbum** permite volver a ver hasta doce fotos,
sustituirlas o borrarlas con confirmación. Una foto conserva el rincón elegido
aunque después cambien sus adornos o se retire la mesa. El juego conserva por
separado el momento elegido en la despedida y el registro de aprendizaje.

Tras el regreso, los once vecinos terrestres conocidos pueden visitar la mesa del
patio. Kay se reúne con Kalin desde el estanque, incluso si la primera merienda se
compartió con Ch'íich'. Los saludos retoman invitaciones, entregas y reuniones
confirmadas según lo que vivió cada personaje. La entrada y el mapa señalan un
encuentro o proyecto que se puede seguir o dejar para otra visita. Pasear,
decorar y despedirse conserva el progreso.

Las mejoras del testeo exploratorio de InnovaFest incorporan tarjetas laterales
de encargos, borradores independientes y un solo objeto transportado. Los avisos
de teclado aparecen cerca de Kalin tras una pausa y respetan el movimiento reducido.
La escala de Kalin sigue la profundidad del suelo; las pantallas de cierre y descanso
quedan encima de las ilustraciones de objetos. Las teclas de acentos y apóstrofo
permanecen visibles. Las regresiones están en `tests/validate_festival_feedback.gd`.

El cierre permite elegir un momento en lugar de emparejar páginas idénticas.
`memory` guarda una preferencia personal validada, y no afecta a los contadores de
aprendizaje. Las comprobaciones y capturas de la continuación se registran en
[el plan vigente](development_plan.md#continuación-autónoma-acordada-después-de-p1).
