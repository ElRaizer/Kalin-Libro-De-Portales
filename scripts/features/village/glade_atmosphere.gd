extends Node2D

const WIND: Shader = preload("res://Arte/aldea/breeze.gdshader")
const WALK: AudioStream = preload("res://Audio/musica/musica_aldea_animales.ogg")
const HOME: AudioStream = preload("res://Audio/musica/musica_regreso_casa.ogg")
const MARKET: AudioStream = preload("res://Audio/musica/musica_tianguis.ogg")
const DAY: AudioStream = preload("res://Audio/ambiente/ambiente_aldea_dia.ogg")
const FOREST: AudioStream = preload("res://Audio/ambiente/ambiente_selva_pajaros.ogg")
const BREEZE: AudioStream = preload("res://Audio/ambiente/ambiente_viento_suave.ogg")
const HILLS: AudioStream = preload("res://Audio/ambiente/ambiente_milpa_manana.ogg")
const NIGHT: AudioStream = preload("res://Audio/ambiente/ambiente_grillos_atardecer.ogg")
const COLORS: Array[Color] = [Color.WHITE, Color("ffbf8e"), Color("7886c5"), Color("ffdcbd")]
const PERIODS: Array[String] = ["Día", "Atardecer", "Noche", "Amanecer"]
@export_range(60, 3600) var cycle_seconds: float = 720.0
var automatic: bool = false
var phase: float = 0
var target: float = 0
var seconds: float = 0
var foliage: ShaderMaterial = ShaderMaterial.new()
var ripples: ShaderMaterial = ShaderMaterial.new()
var world: Node2D
var actors: Node2D
var signs: Array[Label] = []
var accents: Array[Node2D] = []
@onready var lights: Node2D = Node2D.new()
var sources: Array[AudioStreamPlayer2D] = []
var gains: Array[float] = []
var zone: String = ""
var candidate: String = ""
var dwell: float = 0
var practice: bool = false
var outdoors: float = 0
var reduced: bool = false


func setup(terrain: Node2D) -> void:
	world = terrain
	actors = world.get_node("Actors")
	for destination: Node2D in world.destinations:
		var label: Label = destination.get_node_or_null("Name") as Label
		if label:
			signs.append(label)
	for place: String in ["Kitchen", "Workshop"]:
		var accent: Node2D = Node2D.new()
		var region: Node2D = world.south if place == "Kitchen" else world.forest
		region.get_node(place).add_child(accent)
		accent.position = Vector2(-43, -80) if place == "Kitchen" else Vector2(0, -86)
		accent.draw.connect(_draw_accent.bind(accent, place == "Kitchen"))
		accents.append(accent)
	foliage.shader = WIND
	ripples.shader = WIND
	ripples.set_shader_parameter("current", true)
	for source: Node in get_children():
		if source is AudioStreamPlayer2D:
			sources.append(source)
			gains.append(source.volume_linear)
			source.volume_linear = 0
			if AudioServer.get_driver_name() != "Dummy":
				source.play()
	$Portal.global_position = world.destinations[1].global_position
	add_child(lights)
	lights.z_index = 3800
	var gradient: GradientTexture2D = GradientTexture2D.new()
	gradient.fill = GradientTexture2D.FILL_RADIAL
	gradient.fill_from = Vector2(0.5, 0.5)
	gradient.fill_to = Vector2(1, 0.5)
	gradient.width = 192
	gradient.height = 192
	gradient.gradient = Gradient.new()
	gradient.gradient.offsets = PackedFloat32Array([0, 0.12, 0.48, 1])
	gradient.gradient.colors = PackedColorArray(
		[Color("ffefaa"), Color("ffba5080"), Color("ff9f4026"), Color("ff922300")]
	)
	var blend: CanvasItemMaterial = CanvasItemMaterial.new()
	blend.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	lights.material = blend
	for region: Node2D in world.regions:
		for item: Node in region.get_children():
			if item is not StaticBody2D:
				continue
			var art: Sprite2D = item.get_node("Art")
			if (
				("/flora/" in item.scene_file_path and art.texture.get_height() > 180)
				or item.name == "PlazaTree"
			):
				art.material = foliage
			if item.scene_file_path.ends_with("/lantern.tscn"):
				var halo: Sprite2D = Sprite2D.new()
				halo.texture = gradient
				halo.scale = Vector2.ONE * 1.8
				halo.use_parent_material = true
				lights.add_child(halo)
				halo.global_position = item.to_global(Vector2(0, -140))
	for line: Node in world.shore.get_node("Ground").get_children():
		if line is Line2D and str(line.name).begins_with("Ripple"):
			line.material = ripples
	lights.hide()


func choose(index: int) -> void:
	automatic = index == PERIODS.size()
	if not automatic:
		target = index


func period() -> int:
	return roundi(phase) % 4


func set_practice(active: bool, music_key: String = "") -> void:
	practice = active
	zone = ""
	if active:
		AudioManager.apply_scene_key(music_key)


func _region(point: Vector2) -> String:
	if world.indoors:
		return "Tienda" if world.shopping else "Casa"
	if point.x < -1600:
		return "Bosque"
	if point.x > 1600:
		return "Orilla"
	if point.y < 0:
		return "Monte"
	return "Barrio" if point.y > 1008 else "Plaza"


func _sound(point: Vector2, delta: float) -> void:
	var next: String = _region(point)
	if next != candidate:
		candidate = next
		dwell = 0
	dwell += delta
	if zone.is_empty() or dwell >= 0.45 or world.indoors or zone in ["Casa", "Tienda"]:
		zone = next
	var track: AudioStream = WALK
	var bed: AudioStream = DAY
	match zone:
		"Bosque":
			bed = FOREST
		"Monte":
			bed = HILLS
		"Orilla":
			bed = BREEZE
		"Casa", "Tienda":
			track = MARKET if world.shopping else HOME
			bed = null
	if not world.indoors and period() == 2:
		bed = NIGHT
	if AudioManager.current_music != track:
		AudioManager.play_music(track, 1.6)
	if AudioManager.current_ambience != bed:
		AudioManager.play_ambience(bed, 1.4)


func _draw_accent(art: Node2D, steam: bool) -> void:
	if reduced:
		return
	for i: int in 3:
		var t: float = fposmod(seconds * 0.42 + i / 3.0, 1.0)
		var center: Vector2 = Vector2((i - 1) * 16 + sin(t * TAU) * 4, -42 * t)
		var fade: float = sin(PI * t)
		if steam:
			var points: PackedVector2Array = []
			for step: int in 9:
				points.append(center + Vector2(3 * sin(step * 0.6 + t * TAU), -step * 2))
			art.draw_polyline(points, Color(1, 0.96, 0.8, fade * 0.65), 3.0, true)
		else:
			var radius: float = 6 * fade
			var ink: Color = Color(1, 0.93, 0.54, fade)
			art.draw_circle(center, radius * 1.7, Color(1, 0.78, 0.1, 0.22 * fade))
			art.draw_line(center - Vector2.UP * radius, center + Vector2.UP * radius, ink, 2, true)
			art.draw_line(
				center - Vector2.RIGHT * radius, center + Vector2.RIGHT * radius, ink, 2, true
			)


func advance(delta: float, point: Vector2, paused: bool, low_motion: bool) -> void:
	var outside: bool = not practice and not world.indoors
	outdoors = move_toward(outdoors, 1.0 if outside else 0.0, delta * 1.5)
	for i: int in sources.size():
		var gain: float = outdoors
		if sources[i] == $Canopy and period() == 2:
			gain = 0
		sources[i].volume_linear = move_toward(
			sources[i].volume_linear, gains[i] * gain, delta * gains[i]
		)
	if practice:
		return
	if low_motion != reduced:
		reduced = low_motion
		for accent: Node2D in accents:
			accent.queue_redraw()
		for effect_material: ShaderMaterial in [foliage, ripples]:
			effect_material.set_shader_parameter("strength", 0.0 if reduced else 1.0)
	if not paused:
		if automatic:
			phase = fposmod(phase + delta * 4.0 / cycle_seconds, 4)
		else:
			var difference: float = wrapf(target - phase, -2.0, 2.0)
			if is_equal_approx(difference, -2.0):
				difference = 2.0
			phase = fposmod(phase + clampf(difference, -delta, delta), 4)
		if not reduced and outside:
			seconds += delta
			for accent: Node2D in accents:
				if actors.to_local(accent.global_position).distance_squared_to(point) < 1200000:
					accent.queue_redraw()
			for effect_material: ShaderMaterial in [foliage, ripples]:
				effect_material.set_shader_parameter("seconds", seconds)
	var start: int = floori(phase) % 4
	var mix_value: float = smoothstep(0.0, 1.0, phase - floorf(phase))
	var tint: Color = COLORS[start].lerp(COLORS[(start + 1) % 4], mix_value)
	var light: Color = tint if outside else Color.WHITE
	if actors.modulate != light:
		actors.modulate = light
		for label: Label in signs:
			label.self_modulate = Color(1.0 / light.r, 1.0 / light.g, 1.0 / light.b)
	lights.visible = outside and tint.g < 0.99
	lights.modulate.a = clampf((1.0 - tint.g) * 2.2, 0, 1)
	_sound(point, delta)
