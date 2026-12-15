# Aldea 2.0 · Dirección visual y plano de trabajo

Fase 2A.0, 14 de diciembre de 2026. Referencia de producción para el
[plan de la aldea](aldea_libre.md). Las cuatro ilustraciones conceptuales se
presentaron en el chat. Las medidas siguientes son ajustables durante el montaje.

## Qué debe reconocer el jugador

Al salir de casa se ve el camino claro y una señal con la ceiba. En el primer cruce,
la copa indica el centro y el sonido del agua invita a tomar la ruta larga.
En la plaza, el pergamino del letrero se repite en el toldo de la tienda y en el
mostrador. Al volver, la puerta turquesa con el emblema del libro identifica el hogar.

| Propuesta | Lenguaje visual | Aplicación sugerida |
|---|---|---|
| A · Vector plano | Siluetas grandes, pocas sombras | Iconos, mapa y lectura a distancia |
| B · Vector con volumen | Tres tonos por material, luz cálida y bordes limpios | Mundo y viviendas |

Dirección elegida para esta etapa: A y B. Buscar el aspecto de un libro infantil
con detalles selectivos y siluetas legibles. Dejar fuera el acabado pictórico C.

En B, agrupar hojas en masas y dibujar detalle cerca de puertas y objetos útiles.
Conservar los personajes de Kalin. Reservar el suelo más claro y despejado para
caminar. La magia se concentra en el libro, el portal y puntos de interés de la ceiba.
Probar sin color si los destinos siguen siendo reconocibles. Las casas son
invenciones del juego. Revisar referencias lingüísticas y culturales con el equipo
de la facultad antes de atribuir significado a signos o motivos decorativos.

## Paleta y proporciones

| Uso | Oscuro | Base | Luz |
|---|---|---|---|
| Vegetación | #185847 | #4C9449 | #AAD45E |
| Caliza y caminos | #BE966D | #F2D49A | #FFF2CE |
| Huano y madera | #784222 | #CD8739 | #FFCE65 |
| Agua y carpintería | #145C60 | #159E91 | #85DECA |
| Flores | #A32C51 | #E55265 | #FF9772 |
| Magia | #B96919 | #FFBA36 | #FFF4AE |

Base de 64 px. A zoom 1, una ventana de 1280 × 720 muestra 20 × 11,25 unidades.
Kalin ocupa 80 × 144 px, un quinto del alto. Probarlo junto a una puerta de
96 × 160, un animal de 64 × 64 o 112 × 112 y una casa de 384 × 384.
Casa grande de 512 × 448, edificio especial de 640 × 512. Árboles de 160 × 224
y 256 × 320, arbusto de 96 × 80, flor de 32 × 32. Comparar 16:9 y 16:10 en F6.

Ceiba de prueba de 768 × 640 con raíces anchas, copa horizontal en tres capas,
sombra separada y anillo de paso de al menos 192 px libres. Atenuar la copa
al pasar detrás. Comprobar que se ven los pies, el aro y las señales.
La vista artística de la plaza reúne fachadas para comparar tamaños. El plano
separa los edificios y la cámara solo encuadra una parte de la aldea.

## Plano de 80 × 60 unidades

5 120 × 3 840 px. Origen noroeste, X hacia el este e Y hacia el sur.
Las coordenadas sitúan accesos aproximados en el editor. En ejecución, obtenerlos
de Marker2D. Una línea recta de 5 120 px a 285 px/s tomaría 18 s. Medir los
rodeos reales antes de ampliar. Reservar salidas al norte y al este.

| Acceso | X, Y | Referencia |
|---|---|---|
| Claro escondido | 8, 8 | Mariposas y flores |
| Bosque | 19, 12 | Arco de ramas |
| Santuario | 40, 11 | Portal turquesa |
| Biblioteca | 62, 15 | Libro abierto |
| Barrio | 16, 27 | Patios individuales |
| Plaza | 40, 30 | Ceiba |
| Tienda | 64, 29 | Toldo y pergamino |
| Casa | 18, 44 | Libro en la puerta |
| Jardín | 26, 49 | Cerca y brotes |
| Puente sur | 48, 47 | Madera y lirios |
| Puente este | 71, 36 | Faroles |
| Poza escondida | 68, 50 | Reflejo entre hojas |

- Ruta corta de casa a tienda por la plaza. Ruta panorámica por jardín, puente sur,
  orilla y puente este. Mantener ambas transitables con el jardín amueblado.
- Circuito norte desde plaza por barrio, bosque, santuario y biblioteca hasta plaza.
  El claro y la poza son desvíos opcionales. Señalar siempre la vuelta.
- Caminos principales de 3 o 4 unidades y senderos de 2. Comprobar que la silueta
  del siguiente hito se vea al llegar a cada bifurcación.

## Casas y biblioteca visual

### Distribución propuesta en la segunda ronda

Consultar el [mapa de recorridos y las fichas de las viviendas](aldea_preproduccion_02.md)
para el montaje. El circuito norte incorpora el monte entre el bosque y el santuario.

Los capítulos 1 a 4 del mundo 1 presentan cuatro grupos. El capítulo 5 reúne
a los vecinos y el capítulo 9 vuelve a distinguir a los amigos del monte y del
agua. Conservar las referencias a los hogares del catálogo de diálogos existente.
La ubicación de cada vivienda es una propuesta de diseño.

| Lugar | Referencias para reconocer a sus habitantes |
|---|---|
| Barrio junto a la plaza | Peek' y su porche, Miis y su balcón con hamaca, Kaax y su cocina con nido de paja |
| Bosque | Kéej y sus plantas, K'éek'en y su casa redonda, Ma'ax y su escalera de cuerda |
| Monte sobre el sendero norte | Báalam y su casa de piedra, Kuuts y el follaje, T'u'ul y su jardín |
| Orilla y cielo | Kay en el agua, Áak junto a una rampa, Ch'íich' en un nido sobre la ribera |

Cada hogar conserva un punto de encuentro. Permitir visitas a la plaza sin exigir
esperas y reunir a los doce junto al agua para que Kay pueda participar.

El estanque bajo de la tortuga, la fachada de piedra del jaguar, el huerto del
conejo, la terraza elevada del mono, la hamaca del gato y el patio abierto del
perro deben distinguirse incluso en miniatura. Variar puertas, materiales y alturas.
Reservar corredores despejados a las puertas. Separar los animales de las fachadas.

Primera muestra para comparar escala en el editor: Kalin, dos animales, una vivienda,
una puerta, un tramo de camino, un árbol y una señal. Después, catálogo independiente
por categorías con instancias copiables, nombre técnico y escala real. Objetivo
orientativo de 104 variantes, sujeto a reutilización y pruebas.

| Grupo | Variantes |
|---|---|
| Vegetación | 8 árboles, 8 arbustos, 12 flores y 10 hierbas |
| Terreno | 8 rocas, 5 caminos y 8 elementos acuáticos |
| Construcción | 12 casas, 6 cercas y 3 puentes |
| Mobiliario | 5 faroles, 4 bancas y 15 adornos |

SVG como fuente principal y PNG para texturas que lo requieran. Verificar la
importación al zoom máximo. Usar escenas reutilizables con origen en el suelo,
sombra, colisión al pie y puntos de interacción. Separar TileMapLayer de terreno,
caminos y agua de los actores con Y-sort. Mantener los interiores independientes.
El catálogo y el mundo deben mostrar las mismas instancias al abrirlos en Godot.
Mover una casa, duplicar un árbol y cambiar un camino sin editar scripts será la
prueba de autoría. Derivar navegación y límites de los nodos. Guardar identificadores
estables de instancias persistentes, separados de sus posiciones.

## Sistemas previstos y pruebas de aceptación

- **Tiempo.** Mañana inicial. Elegir mañana, tarde, noche o automático desde la cama
  y desde ajustes durante el paseo. Al fijar una hora se detiene el ciclo. En automático,
  continuar desde la fase actual, pausar con el juego y guardar preferencia y fase por
  perfil. Mantener tiendas, vecinos y juegos disponibles. Probar contraste nocturno.
- **Audio.** Reutilizar AudioManager.play_music con el mismo recurso para continuar
  la pieza y el fundido cruzado existente al cambiarla. Probar 1,2 s para música y
  1,6 s para ambiente. Reservar AudioStreamPlayer2D para río, aves y campanillas.
  Recorrer plaza, tienda, plaza, santuario y casa con cambios rápidos. Escuchar si
  reinicia, se corta, duplica o cambia de volumen de golpe. Respetar los ajustes.
- **Modo desarrollador.** Solo en depuración y desactivado al iniciar. Capas de
  colisiones, rutas, IDs y parcelas, teletransporte a entradas, reloj, catálogo
  temporal y monitor de rendimiento. Probar que la exportación de distribución no
  ofrece atajos ni escribe desbloqueos de prueba.
- **Rendimiento.** Meta de 60 FPS, 16,67 ms por cuadro. Medir compilación de
  distribución en Compatibility sin editor, tras calentar 30 s. Repetir tres veces
  el mismo recorrido de 90 s por plaza, tienda, bosque y río, con jardín lleno
  y ciclo automático. Registrar equipo, resolución, VSync, mediana, p95, p99,
  porcentaje de cuadros sobre 16,67 ms, máximos y cargas por separado. Repetir
  con partículas y luces reducidas. Investigar picos y comparar con la base.
  En la laptop se fija una referencia. Para equipos escolares, entregar el recorrido
  y un informe local exportable sin datos personales. Verificar en hardware real.
