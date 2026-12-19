# Kalin y el Libro de los Portales · C0 y C1

Auditoría de campaña · 16 de diciembre de 2026 · Rama Deivee, base 47408ae con trabajo local de 4B.1. La auditoría C0 precede al [diseño jugable C1](#c1--diseño-jugable-de-la-campaña). Los cambios descritos son propuestas.

## Decisión de diseño

Conservar el viaje, el dibujo y el regreso. Cambiar primero lo que Kalin puede decidir en cada lugar. El jugador debería poder contar una anécdota distinta de cada capítulo, desde «seguí unas huellas y encontré a mis amigos» hasta «hice espacio para que pudiéramos comer juntos».

Hay dos problemas independientes. Los cuatro senderos repiten una misma forma de avanzar. Después de Caminos, varios episodios piden identificar o escribir una respuesta y ver cómo el juego realiza la acción interesante. Cambiar los senderos por mapas grandes dejaría intacto el segundo problema. Conviene probar por separado una decisión de orientación en la orilla y una decisión de uso en la casa.

## Recorrido actual y decisiones por escena

Orden de primera partida según el [catálogo](../scripts/core/content/game_content.gd), las transiciones de escenas y la [validación de aventura](../tests/validate_adventure.gd). Desde la entrada a la historia hasta el regreso hay 30 escenas principales y dos paseos opcionales. El menú, la introducción de interfaz y las plantillas compartidas quedan fuera del conteo. La columna de carga indica unidades de contenido, sin equivalencia directa en minutos. Un bloque narrativo puede incluir interacción.

### La isla y los doce amigos

| Orden | Clave | Acción actual y propósito | Decisión para C1 |
|---|---|---|---|
| 01 | world1_cine1 | 5 bloques. Dibujo inconcluso, curiosidad, portal y huracán. | Conservar la portada y las páginas dispersas como motivo del viaje. Respetar que el viaje ocurrió. |
| 02 | world1_explore1 | 6 puntos. Seguir huellas, descubrir una página y mover un tronco. | Transformar en una búsqueda corta con dos accesos al encuentro. Mostrar la pista antes de elegir. |
| 03 | world1_story1 | 7 bloques. Conocer a los animales, explorar y adivinar. Miis reconoce la portada. | Conservar el encuentro. Incorporar una reacción al hallazgo real del jugador. |
| 04 | world1_level1 | 3 parejas. Aprender a conectar a Peek’, Miis y Kaax con sus casas. | Conservar la demostración y dar pronto el control. Observar si se reconocen los nombres además de las imágenes. |
| 05 | world1_story2 | 6 bloques. Peek’ encuentra una hoja, se recuerda a Kaax y aparecen Kéej, K’éek’en y Ma’ax. | Conservar el hallazgo. Distinguir la hoja de Peek’ de la que pudo recoger Kalin. |
| 06 | world1_level2 | 3 parejas. Casas neutras, pistas en español y recuerdo en maya. | Conservar el cambio de pistas. Probar un trazado que obligue a planear el orden de conexión. |
| 07 | world1_story3 | 6 bloques. Recordar nombres y conocer a Báalam, Kuuts y T’u’ul entre la niebla. | Fusionar la última explicación con la aparición de la niebla en el tablero. |
| 08 | world1_level3 | 3 parejas. Observar las rocas antes de que se oculten. | Conservar la memoria espacial y ofrecer otra mirada como apoyo independiente de la ayuda lingüística. |
| 09 | world1_story4 | 6 bloques. Adivinar y conocer a Kay, Ch’íich’ y Áak. Las olas borran señales. | Recortar la presentación repetida. Usar el oleaje para explicar qué pistas se perdieron. |
| 10 | world1_level4 | 3 parejas. Recordar destinos con nombres ocultos. | Conservar la culminación. Ajustar cruces y puentes tras observar errores de ruta y de vocabulario por separado. |
| 11 | world1_story5 | 7 bloques con tres adivinanzas y una exploración. Las páginas siguen inactivas y hace falta refugio. | Recortar preguntas consecutivas que repitan aciertos recientes. Reservar un recuerdo para otro contexto. Mantener la reunión. |

### Del refugio a la fiesta

| Orden | Clave | Acción actual y propósito | Decisión para C1 |
|---|---|---|---|
| 12 | world1_explore2 | 7 puntos. Mesa, plato, ramas, hamaca, silla, fogón y casa. | Fusionar descubrimientos con preparar el refugio. Permitir conocer lo omitido dentro de casa. |
| 13 | world1_cine2 | 6 bloques. Descubrir la casa maya vacía. | Conservar la revelación y pasar el control al jugador para decidir por dónde empezar. |
| 14 | world2_level1 | 5 objetos en 10 rondas de reconocimiento y escritura. Aparecen en posiciones previstas. | Transformar en amueblar la casa. Conjurar y elegir un sitio útil para cada objeto. Separar en el tiempo la escritura y la primera exposición. |
| 15 | world2_mission1 | Elegir tres necesidades entre seis, crear, transportar y entregar. | Fusionar con el uso de los muebles. Que el vecino utilice el objeto colocado y ese uso confirme el encargo una sola vez. |
| 16 | world2_story1 | 8 bloques. Áak necesita espacio para dos platos. Explorar y elegir. | Conservar el problema como inicio jugable del Taller. Dejar que el jugador intente acomodarlos. |
| 17 | world3_level1 | 6 retos de objeto y cualidad, con ejemplos según dominio. Escribir los componentes. | Transformar en experimentar con propiedades. Ampliar una mesa y comprobar si caben los platos. Validar las combinaciones con el catálogo. |
| 18 | world3_mission1 | Tres entregas para preparar la fiesta. | Fusionar con las transformaciones del espacio. Mantener la elección de a quién ayudar y el último cambio visible en la fiesta. |
| 19 | world3_story1 | 7 bloques. Aparece el hambre y Kaax reparte tareas. | Conservar la motivación y permitir elegir la primera tarea de la comida. |
| 20 | world3_explore2 | 6 puntos. Cántaro, valla, plátano, canasta, calabaza y amigos. | Transformar la milpa en una pequeña búsqueda guiada por el pedido elegido. Dejar una vía de consulta para ingredientes desconocidos. |
| 21 | world4_level1 | 6 retos de alimento y atributo con guía condicional y entrega animada. | Transformar en un mercado tranquilo. Escuchar o leer, elegir, preparar y servir. Empezar con un pedido y añadir otro solo cuando se entienda el primero. |

### Del tianguis al regreso

| Orden | Clave | Acción actual y propósito | Decisión para C1 |
|---|---|---|---|
| 22 | world4_story2 | 6 bloques. Contar semillas y comprender la concha como cero. | Conservar la transición desde los alimentos. Usar las semillas para introducir la cantidad antes de exigirla en un pedido. |
| 23 | world4_level2 | 8 rondas, dos guiadas. Representar cantidades de 1 a 50 con puntos, barras, concha y pisos. | Conservar el tablero y su respuesta visual. Aplicar una cantidad a preparar una cesta. Observar especialmente el paso de 19 a 20. |
| 24 | world4_story1 | 7 bloques. Despierta el portal y surge el deseo de tener un lugar al cual volver. | Conservar la pausa emocional y enlazarla con una decisión sobre la plaza. |
| 25 | world4_mission1 | Tres entregas en la plaza. | Transformar en una obra comunitaria elegida por el jugador. Mostrar qué aportó cada amigo y conservar sus identidades para la despedida. |
| 26 | world4_explore1 | 6 puntos. Estela, zarzas, ofrenda, arco, piedra y portal. Cuatro expresiones de cortesía. | Fusionar el camino con la entrada al santuario. Usar las expresiones en encuentros y ofrecer allí las que se hayan omitido. |
| 27 | world5_level1 | 8 retos, cuatro de repaso y cuatro de cortesía. | Transformar en un santuario. Orientar una luz, ajustar un objeto y responder a un amigo. Distribuir la práctica restante en los encuentros cercanos. |
| 28 | world5_farewell | Recorrer libremente, elegir un recuerdo y recuperar una expresión con apoyo. | Conservar la elección y vincular los recuerdos a acciones realmente realizadas. Permitir despedirse sin calificación adicional. |
| 29 | world5_story1 | 7 bloques de despedida. | Recortar solo explicaciones que dupliquen la escena anterior. Dar tiempo a la respuesta de los amigos. |
| 30 | world5_cine1 | 6 bloques. Regreso al cuarto, dibujo terminado y recuerdo elegido. | Conservar el cierre del dibujo y verificar que respete la elección al cargar partida. |

### Desvíos voluntarios

| Orden | Clave | Acción actual y propósito | Decisión para C1 |
|---|---|---|---|
| A | world2_explore1 | Paseo de Casa durante una pausa del ejercicio. | Conservar el descanso y el regreso al punto pendiente. Si la casa se vuelve libre, integrar el paseo en el espacio habitable. |
| B | world3_explore1 | Paseo compartido por Taller y Yo quiero. | Conservar la opción y comprobar ambos retornos. Evitar que sea obligatorio para aprender una palabra o reunir puntos. |

## Ritmo y carga de práctica

Los 13 segmentos narrativos reúnen 84 bloques de guion, incluidas interacciones. La alternancia entre presentar animales y resolver un tablero se repite cuatro veces. La progresión de pistas en Caminos justifica conservar los tableros. Conviene probar primero una reducción de recordatorios entre ellos.

El [controlador de exploración](../scripts/features/exploration/exploration_scene.gd) restringe el movimiento de estos cuatro senderos al eje horizontal y calcula la altura sobre la curva. Hay 25 puntos, con un bloqueo y una meta por sendero. Los otros 17 merecen una revisión de qué sucede si el jugador pasa de largo. La marca de bloqueo por sí sola no demuestra que se haya aprendido una palabra.

| Trayecto | Primer punto y meta en píxeles X | Bloqueo | Tiempo teórico entre centros a 300 px/s |
|---|---|---|---|
| Orilla | 560 → 3360 | Tronco | 9,3 s |
| Casa | 620 → 3330 | Ramas | 9,0 s |
| Milpa | 650 → 3330 | Valla | 8,9 s |
| Portal | 700 → 3500 | Zarzas | 9,3 s |

Estos intervalos excluyen la aparición de Kalin, las pausas, los diálogos, la interacción y los desvíos. Ninguna duración de partida ha sido medida aquí. La semejanza entre los cuatro tramos hace más interesante variar su propósito que acortarlos por igual.

Caminos suma 12 conexiones. Casa presenta cinco objetos dos veces. Taller y Comida comparten la [sesión de frases](../scripts/features/exercises/domain/phrase_exercise_session.gd) con seis retos cada uno y ejemplos condicionados al conocimiento previo. Las tres misiones suman nueve entregas. El mayor riesgo de monotonía está en pedir la misma respuesta inmediatamente después de practicarla, aunque cambien el escenario y el destinatario.

**Ejemplo de redistribución.** Miis necesita una mesa. Kalin reconoce la palabra entre los objetos disponibles, la conjura con ayuda si la necesita y decide dónde colocarla. Miis se sienta y la petición queda atendida. Más tarde Áak trae dos platos. Ahora hay una razón para recordar cómo se escribe mesa y aplicar una cualidad. Si el jugador mueve el mueble, conserva el progreso. Si solo lo reconoce, queda pendiente la evidencia de escritura.

## Qué retirar y qué proteger

- Retirar de forma gradual los obstáculos cuya única función sea repetir el mismo gesto de despejar. Conservar el tronco para presentar la magia. Reemplazar las demás barreras por la necesidad propia del capítulo.
- Eliminar la segunda entrega cuando el uso del objeto ya resuelva el pedido. Antes de fusionar escenas, localizar el registro de uso, la recompensa, el guardado y el destino de regreso.
- Mantener por palabra la distinción entre reconocer, completar con ayuda y recordar de forma independiente. Conservar las tarjetas, Completar y Bloques, el tratamiento de acentos y apóstrofos y la prioridad de palabras menos recordadas. Revisar nuevas expresiones con docentes o hablantes de maya yucateco.
- Reservar los efectos comprobables para propiedades funcionales. Permitir elegir libremente qué resulta bonito. Acompañar el color de otra pista visual. Ofrecer repetición de audio y alternativa visual.
- Proteger las partidas existentes de versión 9, el mapa de niveles, la repetición sin premios duplicados, los puntos mágicos y las compras de Aldea 2.0. Mantener las claves actuales hasta diseñar la migración. Una fusión narrativa puede conservar dos puntos de reanudación.

## Orden de trabajo y condiciones para avanzar

| Fase | Entregable | Comprobación para avanzar |
|---|---|---|
| C1 | Mapa de capítulos con objetivo, decisión, palabra, apoyo y guardado por tramo. | Cada escena fusionada tiene destino y cada palabra conserva una oportunidad de práctica. |
| C2 | Orilla jugable con dos rutas cortas. | Ambas llegan al encuentro con ratón y teclado. Se puede volver sobre los pasos y omitir la concha. |
| C3 | Primer mundo con transiciones más breves y Caminos ajustado. | Los doce animales mantienen su presentación y hay una decisión espacial nueva por tablero. |
| C4 | Casa habitable, primero una mesa y luego los cinco objetos. | Colocar, mover, salir y volver conserva el uso del objeto y una sola recompensa. |
| C5 | Taller de transformaciones. | El jugador puede anticipar y comprobar el efecto de una propiedad y corregir sin perder recursos. |
| C6 | Mercado y milpa conectados. | Se puede completar un pedido sin cronómetro, consultar la solicitud y rectificar un ingrediente. |
| C7 | Numeración aplicada. | Se puede formar y usar una cantidad, incluyendo un caso de cero en el piso inferior. |
| C8 | Santuario, despedida y dibujo. | Se aplica lo aprendido con ayudas disponibles y el recuerdo elegido llega al final. |
| C9 | Prueba completa de comprensión, accesibilidad y reanudación. | Comparar con la versión inicial y corregir bloqueos antes de ampliar la aldea. |
| C10 | Adaptaciones rejugables para Aldea 2.0. | Cada variante comparte controles y aprendizaje con la campaña y respeta la economía común. |

### Primera prueba de diseño para C2

En la [orilla actual](../scenes/worlds/world1/exploracion1_orilla_isla.tscn), Kalin quiere seguir huellas. El punto de huellas está en X 2700, después del tronco en X 1500. La página en X 900 carece de la marca de bloqueo del tronco. Hay que probar qué ocurre al omitirla antes de asumir que Kalin la lleva consigo.

Probar unas huellas visibles desde la llegada. Por la playa, la concha y la espuma atraen hacia la página. Por la vegetación, unas pisadas conducen al otro lado del mismo claro. Las rutas se reúnen junto al tronco. Si falta la página, una ráfaga la deja a la vista junto a la portada. Si ya se recogió, reacciona dentro del libro. Una sola página y un solo encuentro en ambos casos. Evitar que el jugador tenga que recorrer las dos ramas.

Probar la ruta directa, la curiosa, el cambio de ruta a mitad del camino y la reanudación antes y después de recoger la hoja. Confirmar que la hoja posterior de Peek’ sigue teniendo sentido.

### Cómo medir el resultado

Registrar una línea por tramo y por intento, sin nombres. Empezar cuando se obtiene control y terminar al pasar al siguiente tramo. Separar el tiempo de lectura y ayuda del tiempo de desplazamiento. Anotar aparte el tiempo de las cinemáticas y los paseos opcionales.

| Versión y escena | Control | Tiempo total | Primera decisión libre | Lectura y ayuda | Desvíos o bloqueo | Palabra y apoyo | Efecto observado |
|---|---|---|---|---|---|---|---|
| | | | | | | | |

Comparar la orilla actual y el prototipo con niñas y niños de 10 a 12 años, alternando el orden cuando prueben ambas versiones. Observar primero sin indicar el camino. Preguntar después «¿Qué estabas buscando?» y «¿Cómo supiste por dónde ir?». En Casa y Taller comprobar más tarde si recuerdan la palabra en otra situación, anotando la ayuda utilizada.

Si exploran más tiempo por curiosidad y saben cómo continuar, conservar ese espacio. Si vuelven sobre sus pasos porque ignoran el objetivo, revisar las señales antes de ampliar el mapa. Si la acción se resuelve solo por la silueta y desaparece la práctica lingüística, ajustar la pista y volver a probar. Estas son condiciones de evaluación pendientes, no resultados de pruebas con jugadores.

## C1 · Diseño jugable de la campaña

Propuesta para prototipar. Los números remiten a las escenas de C0. Los capítulos describen la experiencia del jugador y conservan la numeración interna de los mundos. Un capítulo termina cuando se ve la consecuencia de la acción. El libro recuerda el próximo objetivo con una ilustración.

### Recorrido y ritmo

| Capítulo y escenas | Pregunta del jugador | Acción que cambia el mundo | Pausa y enlace | Minutos objetivo |
|---|---|---|---|---|
| 1. Tras las huellas · 01–03 | ¿Quién dejó estas marcas? | Elegir entre arena y vegetación, recuperar la hoja y abrir el paso con el libro. | Escuchar la concha si apetece. Miis reconoce la portada. | 3–5 |
| 2. Los caminos de la isla · 04–11 | ¿A quién conviene llevar primero? | Trazar rutas para doce amigos. Cada grupo vuelve a poblar el paisaje. | Descansar en la reunión. Faltan lugares para resguardarse. | 10–14 |
| 3. Una casa para todos · 12–15 y A | ¿Dónde se sentiría cómodo cada amigo? | Descubrir, invocar y colocar cinco elementos. Tres usos elegidos cuentan para la misión. | Pasear por la casa. Áak intenta poner dos platos. | 6–9 |
| 4. Una fiesta a la medida · 16–18 y B | ¿Qué tendría que cambiar para que funcione? | Modificar propiedades y probar el resultado. Tres mejoras cuentan para la fiesta. | Ver la mesa servida. Kaax reparte tareas. | 5–8 |
| 5. De la milpa al mercado · 19–21 y B | ¿Qué me pidió cada vecino? | Elegir qué buscar, preparar las cestas y servir seis pedidos en tres tandas. | Abrir el puesto sin prisa. Al repartir semillas surge la necesidad de contar. | 6–9 |
| 6. Piedras para la plaza · 22–25 | ¿Cuánto necesitamos para reunirnos aquí otra vez? | Representar cantidades y terminar una obra compartida en tres aportaciones. | Recorrer la plaza terminada y ver encenderse el portal. | 6–9 |
| 7. Una luz para volver · 26–30 | ¿Cómo abro el portal y qué me llevo de la isla? | Reunir a los amigos, preparar el umbral, conversar y elegir un recuerdo. | Despedida sin puntuación adicional y dibujo en el cuarto. | 5–8 |

**Objetivo inicial de 41–62 minutos** para completar el recorrido principal, incluida la historia a ritmo normal. Excluye los paseos opcionales, la práctica voluntaria y las pausas personales. Son hipótesis para las pruebas de C9. Permitir salidas entre acciones, incluso a mitad de capítulo. Si un tramo se alarga por lectura, revisar primero los diálogos redundantes y conservar el tiempo para pensar.

### Cómo se juega y cómo se aprende

**1 · Leer el entorno.** Conservar la apertura y probar la bifurcación descrita en C2 arriba. Reconocer huellas y usar el libro prepara el encuentro. El primer contacto con un nombre ofrece imagen y pronunciación disponible. Encontrar una hoja registra un hecho de la historia, sin conceder dominio lingüístico.

**2 · Planear antes de trazar.** Mantener tres parejas por tablero. El paisaje cambia al completar cada ruta. Enseñar una novedad por vez y permitir deshacer solo el trazo que estorba.

| Grupo | Palabras que se presentan o recuperan | Decisión y apoyo |
|---|---|---|
| Aldea | Peek', Miis, Kaax | Seguir una demostración breve y elegir la siguiente pareja. Consultar el retrato. |
| Bosque | Kéej, K'éek'en, Ma'ax | Reservar un paso estrecho antes de cerrar otra ruta. Consultar nombres si las casas neutras confunden. |
| Monte | Báalam, Kuuts, T'u'ul | Observar las rocas y elegir por dónde rodearlas. Volver a mirar el terreno cuenta como apoyo espacial. |
| Agua y cielo | Kay, Ch'íich', Áak | Decidir qué ruta usa el puente y recuperar nombres borrados. Permitir consultar una sola casa. |

Usar la presentación «In k'aaba'e' Peek'» como modelo y recuperarla en el umbral. Resolver un trazado por descarte acredita el rompecabezas. Acreditar el nombre solo cuando se haya pedido identificarlo o producirlo.

**3 · Amueblar.** En la llegada se puede seguir una pista de un amigo o explorar. El libro ofrece los elementos omitidos en el sendero. En la casa se elige una necesidad, se reconoce o escribe la palabra, aparece una silueta y se confirma el lugar. Mostrar zonas válidas con contorno e icono. Una colocación que tape la entrada vuelve a la vista previa. Permitir reubicar sin pagar.

| Palabra de [Casa](../data/exercises/world2.tres) | Primer uso visible | Recuperación posterior en [Taller](../data/exercises/world3.tres) |
|---|---|---|
| mayak | Miis usa la mesa. | mayak + nojoch permite poner dos platos. |
| lak | Kaax coloca el plato. | lak + Jats'uts permite elegir una decoración. |
| k'áan | Peek' descansa en la hamaca. | k'áan + mejen permite usar un hueco más corto. |
| k'áanche' | Áak prueba la silla. | k'áanche' + chich da estabilidad y Jats'uts permite personalizarla después. |
| janal | Kéej comparte comida. | janal + ki' provoca una reacción de disfrute y reaparece en el mercado. |

Presentar los cinco elementos. Reservar tres necesidades válidas del catálogo de misión para que el jugador elija qué usos acreditar. Si un uso ya ocurrió, reconocerlo al elegirlo. Conservar los demás encargos como opciones. La escritura pendiente reaparece al modificar el objeto. Antes de entrar al Taller desde una partida antigua o desde el mapa, ofrecer una mesa prestada si falta la propia. La mesa prestada sirve para la escena y nunca se añade a las compras.

**4 · Hacer y comprobar una predicción.** Áak intenta colocar el segundo plato y este queda fuera. El jugador puede acercar los platos, probar un atributo y ver una vista previa. Una elección inadecuada muestra por qué aún falta espacio y permite volver atrás. Tras la mesa, abrir las otras cinco combinaciones en orden flexible. Las tres contribuciones seleccionadas de la misión se confirman al usarlas. Para las dos decoraciones aceptar todos los diseños. Si el recurso propone variantes, comprobar que exista una consecuencia adecuada para cada combinación antes de habilitarla.

**5 · Atender sin presión.** Tomar los seis pedidos de [Yo quiero](../data/exercises/world4.tres) como primera secuencia. El vecino habla, el libro permite repetir o consultar y la cesta conserva su retrato. La milpa abastece el puesto una vez. Las siguientes tandas usan la despensa. Sin temporizador, pérdida de ingredientes ni obligación de memorizar dos pedidos a la vez.

| Tanda | Solicitudes | Decisión |
|---|---|---|
| Aprender el puesto | Peek' pide ja' y después Kaax pide ich. | Practicar «In k'a'at» con un ingrediente a la vez. |
| Entender el detalle | Miis pide ja'as mejen y Áak pide K'úum nojoch. | Comparar tamaños y corregir la cesta antes de servir. |
| Recordar | K'éek'en pide janal y Kéej pide ja'as. | Elegir el orden. Aceptar cualquier tamaño de plátano cuando el pedido omite la cualidad. |

Conservar la práctica de construir la frase. Primero se escucha o lee el pedido y después Kalin puede formularlo al pedir el ingrediente en el puesto. Si falta una palabra, ofrecer completar solo esa parte. Evitar que el retrato revele por sí solo qué alimento corresponde.

**6 · Dar valor a las cantidades.** Usar el plan de ocho rondas de [Numeración](../data/exercises/world4_counting.tres), incluidas las dos guiadas. Dar significado a las rondas finales mediante cestas de semillas para la plaza. Se puede elegir dónde colaborar primero. Al confirmar la tablilla se ve el reparto correspondiente. Para 20, mostrar una veintena arriba y la concha abajo. Probar también 19 y 21 en validación sin imponer una secuencia fija a la partida. Mantener la semilla y los errores al reanudar. Las tres aportaciones de la plaza conservan sus destinatarios y se visualizan en la obra común.

**7 · Despedirse haciendo.** Distribuir las ocho intervenciones de [Portal](../data/exercises/world5.tres) entre tres momentos. El saludo abre la conversación con Peek' y su presentación enciende la primera luz. Invocar la mesa y hacerla grande permite apoyar el libro y las páginas. Kalin pide agua y agradece la ayuda. Al salir se despide y escucha los buenos deseos de los amigos. Cada paso terminado queda iluminado. El recuerdo elegido llega al dibujo incluso si se vuelve a abrir la partida.

| Intención | Expresión del recurso | Apoyo |
|---|---|---|
| Saludar | Bix a beel | Gesto de bienvenida. |
| Agradecer | Yuum bo'otik | Recordar quién ayudó. |
| Despedirse | Tak ti' uláak' k'iin | Gesto de despedida. |
| Desear buen camino | Ka xi'ik tech jats'uts | Los amigos lo dicen a Kalin. |

Las grafías y equivalencias del juego requieren revisión lingüística antes de grabar o cambiar textos. Revisar en particular la pista «Buenos días» asociada a «Bix a beel» con un hablante o docente. No evaluar una traducción nueva a partir de esta propuesta.

### Continuidad y reanudación por escena

Mantener las claves de C0 como entradas compatibles durante el rediseño. La tabla especifica el último hecho confirmado que se debe respetar. Si la partida antigua carece de un detalle visual, reconstruir una disposición neutra y conservar el avance acreditado. Antes de escribir datos nuevos, comprobar qué admite el esquema 9 y diseñar una migración si hace falta.

| Escenas C0 | Destino y punto de retorno propuesto |
|---|---|
| 01–03 | Mantener la apertura y el encuentro. En 02 restaurar el lado seguro del tronco, la hoja y el paso abierto. Tras el encuentro entrar en 04. |
| 04–11 | Cada relato conserva su entrada. Las explicaciones fusionadas en 07 y 09 pasan a la primera vista de 08 y 10. Restaurar parejas confirmadas y visibilidad de pistas. Tras 11 ir a 12. |
| 12–15, A | 12 conserva descubrimientos y 13 revela la casa. 14 abre el espacio de colocación y 15 el mismo espacio con los encargos pendientes. A regresa a la actividad que lo abrió. Tras tres usos acreditados y cinco elementos presentados pasar a 16. |
| 16–18, B | 16 plantea el problema. 17 recupera las transformaciones y 18 abre la fiesta con las contribuciones restantes. B conserva el origen 17 o 21. Completados los retos y contribuciones, pasar a 19. |
| 19–21 | 19 presenta el pedido, 20 restaura la cesta y 21 el puesto con pedidos servidos y pendientes. Al terminar pasar a 22. |
| 22–25 | Mantener el orden tianguis, tablero, despertar y plaza. Conservar el plan numérico, la ronda y las aportaciones confirmadas. Pasar a 26. |
| 26–30 | 26 abre el acceso al santuario y 27 restaura las luces activas. En 28 conservar el recuerdo y usarlo en 29–30. Respetar el retorno vigente al terminar. |

**Reglas para implementar por fases**

- En C4 y C5, asociar cada contribución al identificador de la necesidad real. Confirmar el efecto, la evidencia educativa y el premio una sola vez. Si una combinación no coincide con la misión, ofrecer la necesidad pendiente en el mismo espacio. No bloquear una partida por una elección anterior.
- Mientras C5 siga pendiente, mantener en C4 la oportunidad de escribir cada palabra dentro de Casa. Tras habilitar Taller, trasladar allí la recuperación diferida y conservar una vía equivalente para quien repita solo Casa.
- Usar el registro de aprendizaje de la sesión. Una consulta espacial, una consulta de traducción y una escritura independiente aportan evidencias distintas. Permitir avanzar con ayudas. Nunca deducir dominio de una compra.
- Al cancelar una vista previa, conservar el último cambio confirmado. Probar salida, carga, repetición desde el mapa y fallo de guardado antes de sustituir cada escena. Respetar replay_run y la economía compartida.
- En C10 reutilizar tableros, gestos, controles y efectos de cada actividad. Variar destinatarios, distribución y encargos. Mantener separados los avances narrativos y la decoración permanente. La invitación de un vecino debe tener una función visible en la partida.

### Alcance cerrado para el prototipo C2

Trabajar solo en 02, conservando sus enlaces con 01 y 03. Reutilizar concha, hoja, tronco, piedra, huellas y salida. Preparar una escena editable con dos rutas cortas, una referencia visible común y espacio para rodear la piedra. El ratón debe respetar los obstáculos y el teclado permitir movimiento libre. La concha conserva una señal visual con el sonido desactivado.

Aceptar el prototipo cuando las dos rutas y el cambio de una a otra permitan llegar sin instrucciones externas, la hoja aparezca una sola vez, el tronco permanezca abierto al reanudar y el encuentro ocurra una vez. Verificar también una partida anterior, repetición sin premios extra y retorno al mapa. Probar con jugadores si entendieron por qué siguieron las huellas antes de extender la solución a otra zona.
