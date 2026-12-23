# C9.0 · Inventario y reorganización de Kalin

Base revisada en Deivee, commit 20993a6. Esta fase documenta propuestas. No cambia rutas de juego ni partidas.

## Dónde empezar

- Para seguir una escena desde el menú, busca su clave en [GameContent](../scripts/core/content/game_content.gd). Mantén la clave aunque cambie el archivo.
- Para editar una actividad, abre su escena en `scenes/worlds` y revisa su controlador en `scripts/worlds`. Los componentes que usan varios mundos viven en `features`.
- Para probar la aldea directamente o consultar los recursos gráficos, sigue las entradas F6 de la [guía técnica](technical_guide.md). Conserva las dos escenas aunque el menú no las cargue.
- Antes de editar datos generados, consulta [las fuentes generadas](../tools/generated-files.txt) y [Mantenimiento](maintenance.md).

## Propuestas para C9.9

Las rutas de escena se expresan desde `scenes/worlds/`. Cada fila se revisa y valida por separado.

| Actual | Propuesta | Motivo y comprobaciones |
|---|---|---|
| world5/despedida_los_recuerdos.tscn | world5/seleccion_recuerdo.tscn | Distinguir el selector de la despedida coral. Mantener world5_farewell, comprobar la guía, las doce opciones, el guardado y el dibujo. |
| world4/exploracion4_camino_portal.tscn | world5/camino_al_santuario.tscn | La pantalla anuncia Mundo 5. Revisar también el controlador sanctuary_twilight, conservar world4_explore1, comprobar música, entrada desde la misión, cuatro luces y reanudación. |
| world4/level4_yo_quiero.tscn | world4/cocina_pedidos.tscn | El prefijo level4 se usa en dos actividades. Mantener world4_level1 y revisar capturas, pruebas, ayuda y práctica con tarjetas. |
| world4/level4_piedras_que_cuentan.tscn | world4/tianguis_numeros.tscn | Facilitar la búsqueda por actividad. Mantener world4_level2 y el título narrativo. Probar ambos accesos y el patio. |

Para contenido nuevo, usar minúsculas y guiones bajos. Nombrar las escenas por actividad y los scripts por responsabilidad. Evitar repetir el mundo en el nombre si ya lo indica la carpeta. Conservar los nombres mostrados, la ortografía maya y los nombres de nodos usados por el código. No traducir de golpe todo el árbol.

## Hallazgos

- Hay 177 escenas versionadas y 294 scripts GDScript en la base. La búsqueda estática inicial dejó 34 SVG sin consumidor de juego detectado. Incluyen 24 variantes de alcance y consumo. Revisar sus generadores y cargas dinámicas antes de decidir.
- Dos pares de SVG tienen los mismos bytes. Son hamaca_bonita y hamaca_fondo, y silla_fuerte y cualidad_jach. Comprobar si deben evolucionar por separado.
- Revisar las plantillas de sillas y mesas de garden_object y las partes de animales de species_action_rig. Cambiar una carpeta o prefijo puede afectar a una familia completa.
- Mantener por ahora Arte/audio para pronunciación y Audio para la música y los efectos. No confundir una carpeta prevista para grabaciones con un residuo.
- Revisar aparte los campos históricos de la despedida y la compensación de índices del epílogo. El formato vigente ya rechaza otras versiones. Preservar respaldo, validación y escritura segura.

## Antes de mover

Ejecutar desde la raíz del repositorio. La herramienta solo lee archivos y escribe en la salida estándar.

```sh
python tools/audit_project.py
python tools/audit_project.py --impact scenes/worlds/world5/despedida_los_recuerdos.tscn
python tools/audit_project.py --json
```

El inventario incluye archivos de Git y nuevos sin ignorar. Las referencias indican archivo, línea y tipo de indicio. Una coincidencia de nombre en documentos o herramientas puede ser ambigua. La lista de cargas dinámicas es global. Un enlace estático no demuestra accesibilidad desde el menú. La herramienta no interpreta código ni determina el contenido final de la exportación.

1. Anotar origen, destino y clave estable. Revisar el impacto, buscar el nombre sin extensión y la clave con Git, comprobar rutas generadas y descartar colisiones de mayúsculas.
2. Mover en el panel de archivos de Godot conservando UID. Verificar metadatos de importación y rutas de texto, incluidas las que construyen herramientas externas. Revisar el diff antes de guardar el lote.
3. Ejecutar las comprobaciones de [Mantenimiento](maintenance.md), abrir la escena con F6 y recorrer su entrada y salida en campaña, con partida nueva y reanudada. Verificar el ejecutable antes de publicar.
4. Registrar cada lote en su propio commit. Separar cambios de nombre, eliminación de recursos y cambios de formato de guardado para poder revertirlos independientemente.

## Pendientes de recorrido

- C9.5. Mantener la pausa y el movimiento reducido al abrir y cerrar las ayudas de cada actividad. La ambientación de C9.4B se describe en la guía técnica.
- C9.9. Retirar la salida «Mi aldea» de Rincones para compartir que abre la aldea anterior. Revisar VillageButton en VillageMission, el foco de teclado y los retornos antes de retirar la ruta. Conservar el acceso a la aldea libre desde el menú.
