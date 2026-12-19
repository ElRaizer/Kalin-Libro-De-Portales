# Aldea 2.0 · Plan de desarrollo

**Estado, 15 de diciembre de 2026.** Prototipo jugable con F6 en
[Aldea libre](../scenes/features/village/aldea_libre.tscn). La primera visita permite
hablar con los doce vecinos, elegir entre cuatro retos de Caminos, comprar y decorar tres espacios.
F6 ofrece dos pruebas y, tras terminar la historia, acceso opcional a la economía de la aventura. La campaña sigue usando el postjuego anterior.

**Meta de una visita de cinco minutos.** Un niño de 10 a 12 años reconoce un destino
sin leer instrucciones, elige una actividad, usa una palabra en maya y ve el efecto
de su decisión. Puede salir en cualquier momento y encontrar sus cambios al volver.

## Cómo continuar

Lee [AGENTS.md](../AGENTS.md), la [arquitectura](architecture.md), el
[mantenimiento](maintenance.md) y la [guía técnica](technical_guide.md).
Comprueba la rama, los cambios locales y el último registro. Trabaja sobre la primera
tarea pendiente viable. Si es grande, divídela en entregas jugables y registra la
siguiente acción concreta. Antes de repetir una tarea, verifica qué existe en disco.
Marca una casilla solo al comprobar su resultado. Documenta los bloqueos y continúa
con otra tarea independiente si es posible.

Conserva el arte, la historia, el vocabulario canónico y los perfiles existentes.
Usa el motor fijado y perfiles de prueba aislados. Mantén F6 disponible durante el
desarrollo. No sustituyas el acceso normal hasta verificar la compatibilidad.

## Fases y criterios de aceptación

- [x] **0 · Prototipo.** Recorrido y recompensa verificados con validate_free_walk.
      La validación inicial aprobó 62 suites.
- [x] **1A · Movimiento.** Soltar una tecla detiene a Kalin sin deslizamiento.
      Camina en cuatro direcciones con animación, pies firmes, cámara suave y
      movimiento reducido. Cambiar entre ratón y teclado cancela el destino anterior.
- [x] **1B · Recorridos.** Colisiones a la altura de los pies, profundidad y rutas
      por clic alrededor de edificios, muebles y agua. Probar todos los destinos
      desde ambos lados del estanque, cancelar el trayecto y salir de casa.
- [x] **2A.0 · Preproducción.** [Dirección visual y plano](aldea_visual.md).
      [Segunda ronda escrita · cuatro zonas y trece hogares](aldea_preproduccion_02.md).
- [x] **2A.1a · Muestra.** [Porche de Peek' y ceiba](../scenes/features/village/porch/porch_lane.tscn)
      editables en 2D. Ejecutar AldeaLibre con F6.
- [x] **2A.1b · Editor.** Migrar el resto del escenario del prototipo a nodos visibles
      tras revisar el recorrido y las proporciones de la muestra.
- [x] **2A.2 · Arte.** Crear los primeros SVG y el catálogo visual por categorías.
- [x] **2A.3 · Escenas.** Instancias reutilizables con colisión y navegación derivadas.
- [x] **2A.4 · Terreno.** TileSet y capas editables de suelo, caminos y agua.
- [x] **2A.5 y 2A.6 · Espacios.** Construir una aldea mediana de vista superior con plaza,
      barrio, casa, jardín, tienda con interior y mostrador, y santuario. Señalar
      puertas, destinos y regreso con símbolos compartidos. Probar ida y vuelta. Revisar la continuidad del suelo, los caminos y el follaje desde ambos sentidos en cada unión.
- [x] **2B.1 — Territorio.** Bosque, monte y orilla conectados al centro y al barrio.
      Dos puentes, un muelle y claros entre los senderos.
- [x] **2B.2 — Vecinos.** Nueve hogares adicionales, sus encuentros y rutas desde los letreros.
- [x] **2B.2b – Senderos.** Priorizar caminos visibles en los recorridos guiados largos.
- [x] **2B.2c – Ambiente.** Añadir detalles regionales, tres bancas y tres hamacas interactivas.
- [x] **2B.3 — Orientación.** Añadir un secreto opcional por zona y un mapa con
      ubicación. Aprovechar los hitos actuales y señalar los caminos de vuelta.
- [x] **2B.4 — Ambiente.** Música continua con fundidos, tres emisores espaciales,
      copas y ondulaciones con movimiento reducido, faroles y ciclo manual o automático.
      F3 muestra el rendimiento en depuración. La hora se conserva en 3A.
- [x] **3A · Progreso.** Separar reglas de visita y presentación. Integrar el estado
      en GameSession y el esquema vigente. Probar dos perfiles, reinicio, escritura
      fallida y partidas existentes sin perder datos. No escribir en partidas reales.
- [x] **3B · Economía.** Compartir puntos mágicos y diseños con la campaña. Compra física única por
      hechizo, copias ilimitadas, precio visible, saldo insuficiente y doble clic
      seguros. Diferenciar palabra pendiente, disponible y aprendida con imágenes.
- [x] **4A · Caminos.** Reutilizar controles, arte y enseñanza con desafíos exclusivos.
  - [x] **4A.1** Cuatro escenas en el santuario con recorridos propios y regreso al origen.
  - [x] **4A.2** Integrar los accesos de los vecinos y sus diálogos.
  - [x] **4A.3** Variar tríos de animales, orígenes y destinos interiores y periféricos.
        Combinar obstáculos, casillas invisibles y puentes con mayor dificultad.
        Verificar soluciones y excluir tableros de la aventura.
  - [x] **4A.4** Revisar recompensas, aprendizaje y retorno en todos los accesos.
- [ ] **4B · Otros juegos.** Inventariar y probar por separado laberintos, palabras,
      adjetivos, números y demás ejercicios de la campaña. Reutilizar sus escenas
      desde vecinos y portales sin repetir cinemáticas ni alterar la historia.
      Registrar cada juego probado y sus rutas de cancelación, repetición y éxito.
  - [x] **4B.1** La casa maya (`world2_level1`). Reconocer y recordar objetos.
  - [ ] **4B.2** Hechizos de adjetivos (`world3_level1`).
  - [ ] **4B.3** Yo quiero (`world4_level1`). Peticiones y alimentos.
  - [ ] **4B.4** Las piedras que cuentan (`world4_level2`).
  - [ ] **4B.5** El portal de regreso (`world5_level1`). Aislar el cierre de historia.
  - [ ] Revisar las tres misiones y los paseos por separado. El registro de niveles
        actual no identifica un minijuego independiente de laberintos.
- [ ] **4C · Amistad.** Alternar desafíos por vecino y desbloquear regalos exclusivos.
- [ ] **5A · Decoración.** Casa, jardín y espacios públicos con selección fija,
      vista previa, mover, girar cuando proceda, duplicar, retirar, cancelar y
      deshacer. Evitar superposiciones y salidas bloqueadas. Probar tras recargar.
- [ ] **5B · Colección.** Habilitar todos los objetos colocables y sus variantes
      aprendidas. Indicar cómo conseguir cada uno. Reutilizar pronunciaciones
      disponibles, permitir sentarse y descansar, y probar una mesa con objetos.
- [ ] **6A · Vecinos.** Incorporar los animales existentes con identidad, paseos,
      conversaciones breves y reacciones a la decoración. Cada uno debe ser localizable.
- [ ] **6B · Vida comunitaria.** Amistad sin penalización por ausencia, encargos
      opcionales y un proyecto comunitario con cambio visible y persistente.
      Permitir jugar o decorar sin aceptar ninguna misión.
- [ ] **7 · Integración.** Verificar equivalencia del progreso anterior y acceso a
      niveles desde el mapa. Conectar la nueva aldea tras terminar la historia.
      Probar entrada, salida guardando, regreso, audio, pausa y cambio de perfil.
      Si algún dato antiguo carece de correspondencia segura, conservar el acceso
      actual y documentar la decisión pendiente antes de sustituirlo.
- [ ] **8 · Cierre.** Revisar capturas 16:9, 16:10 y compacto, teclado, ratón,
      foco, contraste y tiempos de carga. Ejecutar la validación completa y documentar
      cómo probar una visita desde cero y otra con progreso. Distinguir las pruebas
      técnicas de la observación futura con niños. Cerrar la automatización.

## Registro de entregas

Añade una línea por avance con fecha, tarea, resultado observable, pruebas ejecutadas,
pendientes y próximo paso. Si hay un error, conserva la casilla abierta.

| Fecha | Tarea | Resultado y pruebas | Siguiente paso |
|---|---|---|---|
| 2026-12-14 | 0 | Prototipo F6 validado en Godot 4.6.3. Sin guardado permanente. | 1A · Revisar movimiento al soltar WASD y al cambiar de dispositivo. |
| 2026-12-14 | 1A y 1B | Marcha, cámara, rutas y profundidad. Godot 4.6.3 aprobó 62/62 suites, incluidas 14 rutas desde las dos orillas, cancelación, muebles y salida de casa. | 2A · Distribuir el barrio y los interiores de la tienda y del santuario. |
| 2026-12-14 | 2A.0 | Mapa, plaza, tres estilos y seis viviendas conceptuales. Guía de escala, audio y rendimiento. | 2A.1 · Comparar escala en el editor y en F6. |
| 2026-12-14 | 2A.1a | Porche, letrero y ceiba conectados al prototipo. 62/62 suites, capturas de 1280 × 720 y 1280 × 800, traslado de colisión y acceso comprobado. | 2A.1b · Revisar la escala y extender la edición por nodos al resto del prototipo. |
| 2026-12-14 | 2A.1b y 2A.2 | Patio e interior editables, rutas de ratón suavizadas y [catálogo](../scenes/features/village/flora_gallery.tscn) con 46 variantes naturales y cinco piezas del porche. | 2A.3 — Extender las escenas reutilizables y sus colisiones a los edificios. |
| 2026-12-14 | 2A.3 | Casa del libro azul, tienda y santuario como escenas independientes con su base y acceso. | 2A.4 — Conectar el terreno. |
| 2026-12-14 | 2A.4 | Suelo, adoquines y agua en capas de 64 px. Pruebas de cruce directo en ambos sentidos y de colocar y retirar un estanque. | 2A.5 — Ampliar la plaza y el barrio sin cortes entre sectores. |
| 2026-12-14 | 2A.5 | Barrio de Miis y Kaax con dos senderos al norte. Verificados los accesos desde el patio y el porche, la interacción por fachada y el letrero de regreso. | 2A.6 — Abrir el interior de la tienda. |
| 2026-12-14 | 2A.6 | Tienda del pergamino con mostrador y salida propia. Probados teclado, clic, compra única y vuelta a la puerta exterior. | 2B — Trazar los dos accesos al bosque y a la orilla. |
| 2026-12-14 | 2B.1 y 2B.2 | Exterior de 7680 × 3584 px, doce vecinos, nueve nuevos hogares, dos puentes y muelle. Recorridos desde las dos orillas del estanque, regreso a Peek' y encuentros verificados en Godot. | 2B.3 — Mapa con ubicación y secretos por zona. |
| 2026-12-14 | 2B.2b y 2B.2c | Rutas guiadas por senderos, dos páginas de recursos y seis descansos. Pruebas de cuatro recorridos y de cada asiento. | 2B.3 - Mapa y secretos. |
| 2026-12-15 | 2B.3 | Mapa con posición, dieciséis destinos y cuatro estrellas opcionales con pistas y notas. Registro durante la sesión. | 2B.4 - Ambiente. |
| 2026-12-15 | 2B.4 | Audio, brisa, río y luz exterior. Muestra de 120 cuadros en la orilla con OpenGL Intel, 31 FPS en movimiento con sincronización y 807 sin ella. Comprobar 60 FPS en el destino real. | 3A - Guardado por perfil y hora. |
| 2026-12-15 | 3A | Dos perfiles independientes para F6. Guardado de ubicación, hora, hallazgos, compras y decoración con el esquema vigente y reintento. | 3B - Economía y catálogo de hechizos. |
| 2026-12-15 | 3B | Saldo y diseños compartidos con Mi aventura. 9 objetos y alimentos, 5 atributos globales y 37 variantes compatibles. Compra única por palabra. | 4A - Los cuatro niveles de Caminos. |
| 2026-12-15 | 4A.1 | Cuatro retos exclusivos en el santuario con dos orientaciones por recorrido. | 4A.2 - Accesos desde los vecinos. |
| 2026-12-15 | 4A.2 | Los doce vecinos ofrecen su reto desde el diálogo. Al salir o terminar, Kalin vuelve junto al vecino. | 4A.3 - Variedad y dificultad. |
| 2026-12-15 | 4A.3 | 64 tableros exclusivos, rotación de acompañantes y anfitrión fijo al repetir. | 4A.4 - Recompensas, aprendizaje y regreso. |
| 2026-12-15 | 4A.4 | Bonos decrecientes, repaso en tienda, resultados, agradecimientos y selección adaptativa guardada. | 4B - Otros minijuegos. |
| 2026-12-16 | 4B.1 | La casa maya desde el santuario y cinco vecinos. Cancelación, repetición, premios y regreso al origen. | 4B.2 - Hechizos de adjetivos. |
