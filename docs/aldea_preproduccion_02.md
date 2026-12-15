# Kalin y el Libro de los Portales

## Aldea 2.0 · Segunda ronda de preproducción visual

**Fase 2A.0 · 14 de diciembre de 2026 · Propuesta para el montaje en Godot**

Al abrir el libro, Kalin reconoce el camino que dibujó en su cuarto. Al otro lado
del portal, una rama enorme asoma sobre los techos. Se oyen platos en el patio
de Kaax y, más lejos, el agua bajo un puente. Desde aquí ya puede elegir entre
buscar a sus amigos, seguir el río o ir a ver qué hay detrás de la puerta turquesa.

Esta escena de llegada propone cómo continuar el epílogo. La historia ya establece
los encuentros, el regreso a casa y la posibilidad de volver. La ubicación de los
hogares, los detalles de las fachadas y las actividades siguientes son propuestas.

### 1. Un mundo que se aprende caminando

La aldea reúne a los doce amigos de la isla. Tres viven en el barrio central y
los otros nueve se distribuyen entre bosque, monte y orilla. Cada uno tiene un
lugar reconocible donde encontrarlo. La merienda comunitaria puede celebrarse
en el embarcadero, con Kay en el agua y sitio para los demás en tierra.

**Estilo B para habitar el mundo.** Vista superior inclinada, fachadas verticales
y formas redondeadas. Separar luz, tono base y sombra. Dibujar la palma en grupos,
las piedras en bloques y las hojas en masas. Concentrar los detalles en lo que
Kalin puede tocar. El suelo junto a sus pies debe permanecer despejado.

**Estilo A para encontrar el camino.** Reducir cada destino a una silueta clara.
El mismo dibujo se repite en el mapa, el poste del cruce y la entrada. Una casa
con un libro cerrado identifica el hogar de Kalin. Un libro abierto identifica
la biblioteca. La tienda lleva un pergamino enrollado y el santuario, un arco.
Comprobar que se distinguen sin texto y en escala de grises.

El acabado pictórico C queda fuera de esta ronda. Usar la [paleta y escala de la
primera ronda](aldea_visual.md) y conservar los personajes actuales. La vida
cotidiana se reconoce en la sombra del porche, las albarradas, la hamaca, las
macetas y los patios compartidos. Los símbolos mágicos pertenecen al libro de
Kalin. Evitar atribuir significados culturales a adornos inventados.

### 2. Mapa general

**Encuadre para ilustración.** Vista elevada de toda la isla habitada. La ceiba
ocupa el centro. A la izquierda, los patios se convierten en senderos de bosque.
Al norte, la piedra clara emerge entre las copas y lleva al santuario. El río
entra por el este, pasa bajo dos puentes y sale hacia el sur. La casa de Kalin
se reconoce abajo a la izquierda por su puerta y el espacio abierto del jardín.
Dejar visibles los cruces aun cuando las copas se toquen.

El esquema muestra conexiones transitables en ambos sentidos. La tabla fija la
orientación y los accesos aproximados para el primer montaje.

```mermaid
flowchart TD
    Monte["Monte de los guardianes"] --- Santuario["Santuario"]
    Monte --- Bosque["Bosque"]
    Claro["Claro secreto"] --- Bosque
    Santuario --- Biblioteca["Biblioteca"]
    Bosque --- Barrio["Barrio"]
    Santuario --- Plaza["Plaza de la ceiba"]
    Biblioteca --- Tienda["Tienda"]
    Barrio --- Plaza
    Plaza --- Tienda
    Barrio --- Casa["Casa de Kalin"]
    Casa --- Plaza
    Casa --- Jardin["Jardín"]
    Jardin --- Sur["Puente sur"]
    Tienda --- Este["Puente este"]
    Sur --- Orilla["Embarcadero"]
    Este --- Orilla
    Orilla --- Poza["Poza escondida"]
```

Terreno de **80 × 60 celdas de 64 px**, equivalente a 5 120 × 3 840 px. El origen
está al noroeste. X crece hacia el este, Y hacia el sur. Las parejas indican
puntos de llegada a pie, no centros de edificios. Moverlos en el editor mediante
Marker2D. Reservar 3 o 4 celdas de ancho en caminos principales y 2 en senderos.

| Zona | Accesos de referencia en celdas | Señal que se ve al acercarse |
|---|---|---|
| Aldea central | Barrio (16, 27), plaza (40, 30), biblioteca (62, 15), tienda (64, 29) | Copa de ceiba, caliza clara y toldo a rayas |
| Hogar dentro de la aldea | Casa (18, 44), jardín (26, 49) | Techo de huano, puerta turquesa y libro |
| Bosque | Arco de ramas (19, 12), claro (8, 8) | Dos ramas entrelazadas y mariposas |
| Monte | Paso de piedra (32, 13), santuario (40, 11) | Tres piedras escalonadas y arco luminoso |
| Orilla | Puentes (48, 47) y (71, 36), embarcadero (59, 44), poza (68, 50) | Barandal de madera, ondas y lirios |

**Tres recorridos para probar la distribución**

1. De casa a la tienda por la ceiba. Al volver, seguir los libros cerrados de los postes.
2. De casa a la tienda por el jardín, el puente sur, el embarcadero y el puente este.
   El sendero público bordea la cerca, de modo que llenar el jardín nunca corta el paso.
3. Desde la plaza, recorrer barrio, bosque, monte y santuario. Volver directamente
   por el camino de piedra o desviarse por la biblioteca y la tienda.

El mapa del jugador muestra la posición de Kalin, los hitos descubiertos y las
salidas. Los secretos aparecen después de encontrarlos. Al acercar la vista,
sustituir los símbolos de zona por retratos de los vecinos disponibles.

### 3. Cuatro zonas y doce viviendas

Cada ficha se lee de lejos a cerca. Primero debe reconocerse el perfil del hogar,
después el detalle que identifica a su habitante y finalmente el lugar de encuentro.
El pictograma A se deriva de un objeto visible en la escena B.

#### I · Aldea central — La sombra de la ceiba

**Vista jugable.** Kalin entra desde el sur. Las raíces dividen el camino en dos
brazos que vuelven a encontrarse. Una banca queda a la sombra. A la izquierda
asoman las primeras albarradas del barrio y a la derecha un poste señala el
pergamino de la tienda. El encuadre deja ver un tramo del camino norte entre raíces.

Usar caliza marfil, madera miel y acentos turquesa. Reservar las flores intensas
para puertas y cruces. La copa de la ceiba se atenúa al ocultar a Kalin. En el
tianguis, dejar espacio para mesas y canastas móviles. Se oyen hojas, pasos en
piedra y el trabajo de la cocina al acercarse al barrio.

| Hogar | Silueta y rasgo propio en B | Encuentro y símbolo A |
|---|---|---|
| 01 · Peek' · Perro | Techo a dos aguas y porche bajo abierto hacia el sendero. Una pelota junto a la entrada y una banca para observar el camino. | Al pie del porche, Peek' indica el sendero que cuida. Huella. |
| 02 · Miis · Gato | Casa alta color durazno, balcón de madera y hamaca a rayas. Un escalón ancho recibe el sol de la tarde. | Bajo el balcón, Miis invita a descansar. Hamaca curva. |
| 03 · Kaax · Gallina | Cocina de patio con alero largo, nido de paja, comal y canastas de semillas. Una mesa abierta hacia el tianguis. | Al lado de la mesa, Kaax propone preparar la merienda juntos. Canasta con asa. |

#### II · Bosque — Las casas entre las hojas

**Vista jugable.** Desde el arco de ramas se ve una escalera de cuerda a la derecha
y un sendero de tierra que se bifurca junto a un tronco. A la izquierda, una
hilera de flores conduce a los patios. Arriba, la tierra da paso a piedra clara.

Combinar verdes profundos con brotes amarillos. Usar manchas amplias de luz y
mantener los cruces libres de follaje. Se oyen hojas y el crujido de la cuerda.
Las mariposas del desvío al claro también aparecen posadas cuando se reduce el movimiento.

| Hogar | Silueta y rasgo propio en B | Encuentro y símbolo A |
|---|---|---|
| 04 · Kéej · Venado | Cubierta alargada y vivero bajo una pérgola. La entrada es amplia para sus astas. Macetas de distintas alturas marcan el borde. | En el vivero, Kéej muestra una hoja nueva. Brote de dos hojas. |
| 05 · K'éek'en · Cerdo | Casa redonda con techo bajo de palma, ventana circular y arriates de flores alrededor del patio de tierra. | Frente al arriate, K'éek'en invita a elegir una flor. Flor de cinco pétalos. |
| 06 · Ma'ax · Mono | Habitación elevada entre dos ramas, terraza ligera, escalera de cuerda y una cesta que baja al suelo. | Junto a la cesta, Ma'ax puede conversar sin que Kalin tenga que trepar. Escalera de cuerda. |

#### III · Monte — Los tres guardianes

**Vista jugable.** Una subida corta de piedra caliza descubre tres terrazas bajas.
En primer plano hay un jardín, a media altura un mirador y al fondo una fachada
de piedra. El arco del santuario se reconoce entre las ramas. El monte se percibe
por la superposición de terreno, vegetación y roca, sin grandes picos.

Usar verdes azulados y caliza gris cálida. Limitar la niebla al fondo para que
los obstáculos se vean. El viento y una nota cristalina tenue anuncian el portal.
Conservar el tramo de regreso a la ceiba a la vista desde el santuario.

| Hogar | Silueta y rasgo propio en B | Encuentro y símbolo A |
|---|---|---|
| 07 · Báalam · Jaguar | Refugio de piedra con dintel ancho y patio sombreado. Unas huellas entre rocas guían hasta la puerta. | Al borde del paso, Báalam invita a recordar el camino entre rocas. Tres piedras. |
| 08 · Kuuts · Pavo | Terraza semicircular orientada al sol, con hojas en abanico detrás del tejado y un mirador de madera. | En la baranda, Kuuts señala algo que se ve a lo lejos. Abanico de plumas. |
| 09 · T'u'ul · Conejo | Casa pequeña al pie de la loma, arco de entrada alto y huerto en bancales con cerca baja. | En la puerta del huerto, T'u'ul muestra un sendero entre plantas. Dos orejas sobre una cerca. |

#### IV · Orilla — Agua y cielo

**Vista jugable.** El puente sur deja ver, a través de la baranda, una estela
que acompaña a Kalin. La rampa de Áak conduce al embarcadero. Sobre el agua se
inclina el árbol de Ch'íich'. El puente este queda al fondo como referencia de vuelta.

Alternar turquesa profundo, agua clara y arena pálida. La espuma define el límite
transitable incluso con las ondas desactivadas. El sonido del agua aumenta al
acercarse. Tras los lirios, un reflejo entre piedras insinúa la entrada a la poza.

| Hogar | Silueta y rasgo propio en B | Encuentro y símbolo A |
|---|---|---|
| 10 · Kay · Pez | Refugio sumergido bajo un arco de roca visible a través del agua. Un círculo de burbujas marca su entrada. | Kalin se queda en el muelle y Kay se acerca nadando. Pez sobre una onda. |
| 11 · Ch'íich' · Pájaro | Nido tejido en la bifurcación de un árbol sobre la ribera. Una rama baja sirve de segundo posadero. | Al pie del árbol, Ch'íich' baja para saludar. Nido con una pluma. |
| 12 · Áak · Tortuga | Casa ancha y baja con cubierta redondeada, rampa suave y estanque comunicado con el río. Una mesa para compartir. | En el descanso de la rampa, Áak ofrece un sitio en la mesa. Caparazón. |

Los encuentros son sugerencias opcionales. Si un vecino sale de paseo, su
pictograma indica adónde fue. El cambio de hora nunca debe obligar a esperar
para hablar con él. Reservar el encuentro de Kay en un borde accesible del agua.

### 4. La casa de Kalin — Un segundo hogar

El epílogo termina en el cuarto de Kalin. La casa de la isla es el lugar que sus
amigos preparan para sus visitas. Un pequeño dibujo del camino a la ceiba conecta
ambos hogares. Conservar la despedida original y presentar esta llegada una sola vez.

**Fachada.** Volumen ovalado de cal clara, cubierta de huano en tres franjas,
puerta turquesa con un libro azul y cierre dorado. A un lado, una bugambilia.
Al otro, una ventana desde la que se ve la luz de la habitación. Dejar el frente
libre para que se distingan Kalin, la entrada y el camino.

**Jardín.** Una albarrada curva separa el sendero público de la parcela.
Abrir un acceso hacia la plaza y otro hacia el puente sur. Situar los primeros
brotes en las esquinas y conservar el centro vacío. El primer objeto que coloque
el jugador debe verse al regresar desde la plaza.

**Interior.** Probar una estancia de 14 × 10 celdas. Al entrar por el sur, la
ventana enmarca la ceiba. A la izquierda, la cama permite elegir la hora. A la
derecha, un atril abre el libro. Una silla y una mesa bastan para sugerir escala.
Reservar el centro para decorar y un paso continuo hacia la salida. Mostrar la
cuadrícula solo durante la edición. El libro de la puerta se repite junto a la salida.

**Luz y sonido.** Por la mañana, sombra fresca en el porche. Al atardecer,
una franja ámbar cruza el suelo. De noche, la ventana y el farol guían el regreso.
Permitir hora fija o ciclo automático desde la cama y los ajustes. Conservar la
música si continúa la misma pieza. Usar el fundido de AudioManager al cambiarla
y atenuar progresivamente el ambiente exterior al entrar.

### 5. Encargo para el primer montaje

| Lámina o escena | Qué comparar antes de producir variantes |
|---|---|
| Mapa A | Cuatro siluetas de zona, dos puentes, dos rutas casa–tienda y vuelta desde el santuario. |
| Cuatro vistas B | Una por zona a 1280 × 720, con Kalin, un vecino, una bifurcación y una señal A. Revisar también en 16:10. |
| Cuatro láminas de viviendas | Tres hogares por entorno a escala común. Mostrar cada fachada sin el animal y su pictograma al lado. |
| Hogar de Kalin | Fachada y parcela antes y después de decorar, interior y cambios de iluminación con el mismo encuadre. |

Empezar en Godot por un tramo entre el porche de Peek' y la plaza. Colocar a
Kalin de 144 px junto a una puerta de 160 px, una casa de 384 × 384 px, un árbol
de 256 × 320 px y un camino de 192 px. Revisar el encuadre desde el editor y con
F6 antes de producir las otras once casas. Mantener fachada, sombra, colisión,
acceso y objetos móviles en nodos separados. Comprobar que al mover la instancia
también se trasladan la interacción y el obstáculo.

**Prueba de lectura con niñas y niños de 10 a 12 años.** Pedirles que encuentren
la tienda, vuelvan por otro camino, identifiquen dónde vive un guardián y saluden
a Kay. Observar el primer cruce donde dudan y qué señal usan. Probar primero sin
ayuda verbal. Estos recorridos son criterios de evaluación pendientes.

### Referencias narrativas del proyecto

[La isla de los animales](../scenes/worlds/world1/historia1_isla_animales.tscn) ·
[Voces del bosque](../scenes/worlds/world1/historia2_voces_bosque.tscn) ·
[Los guardianes del monte](../scenes/worlds/world1/historia3_guardianes_monte.tscn) ·
[Agua y cielo](../scenes/worlds/world1/historia4_agua_cielo.tscn) ·
[El reencuentro](../scenes/worlds/world1/historia5_fiesta_isla.tscn) ·
[Despedida](../scenes/worlds/world5/historia9_despedida.tscn) ·
[Epílogo](../scenes/worlds/world5/cine3_regreso_a_casa.tscn) ·
[Diálogos de los vecinos](../scripts/features/village/data/village_dialogue_catalog.gd).
