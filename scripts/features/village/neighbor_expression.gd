extends Node2D

# Las viñetas se dibujan aparte para conservar collares, accesorios y sombras.
const ICONS: Dictionary = {
	3: preload("res://Arte/aldea/uso/comida.svg"),
	4: preload("res://Arte/ilustraciones/objeto_hamaca.svg"),
	7: preload("res://Arte/numeros/milpa_maiz.svg"),
	9: preload("res://Arte/aldea/flora/bloom_03.svg"),
	10: preload("res://Arte/aldea/flora/bloom_08.svg"),
	11: preload("res://Arte/aldea/uso/platano.svg"),
	12: preload("res://Arte/aldea/details/ruin.svg"),
	13: preload("res://Arte/aldea/details/lantern.svg"),
	14: preload("res://Arte/aldea/uso/calabaza.svg"),
	15: preload("res://Arte/aldea/uso/agua.svg"),
	16: preload("res://Arte/aldea/details/reeds.svg"),
	17: preload("res://Arte/aldea/details/canoe.svg")
}
var idle_id: int = -1
var remaining: float = 0.0
var duration: float
var icon: Texture2D
var grateful: bool


func _ready() -> void:
	z_index = 5
	hide()
	set_process(false)


func show_topic(subject: int, thanks: bool = false) -> void:
	if AccessibilityManager.reduced_motion:
		return
	idle_id = -1
	icon = ICONS[subject]
	grateful = thanks
	duration = 1.85 if thanks else 1.5
	remaining = duration
	scale = Vector2.ONE * 0.1
	show()
	set_process(true)
	queue_redraw()


func idle(subject: int) -> void:
	if visible or AccessibilityManager.reduced_motion:
		return
	idle_id = subject
	remaining = 2.8
	duration = remaining
	scale = Vector2.ONE
	modulate.a = 0.0
	show()
	set_process(true)
	queue_redraw()


func _process(delta: float) -> void:
	remaining -= delta
	if remaining <= 0 or AccessibilityManager.reduced_motion:
		hide()
		set_process(false)
		return
	var t: float = duration - remaining
	var amount: float = smoothstep(0, 0.2, t) * smoothstep(0, 0.24, remaining)
	if idle_id >= 0:
		modulate.a = amount
		queue_redraw()
		return
	scale = Vector2.ONE * amount * (1.0 + 0.07 * sin(t * 7.0))
	modulate.a = amount


func _draw() -> void:
	if idle_id >= 0:
		_draw_idle(duration - remaining)
		return
	if icon == null:
		return
	var ink: Color = Color("214e48")
	draw_colored_polygon(
		PackedVector2Array([Vector2(-10, 19), Vector2(9, 21), Vector2(-6, 38)]), ink
	)
	draw_circle(Vector2.ZERO, 29, ink)
	draw_circle(Vector2.ZERO, 26, Color("fff2c6"))
	if grateful:
		var rose: Color = Color("df5953")
		draw_circle(Vector2(-7, -4), 9, rose)
		draw_circle(Vector2(7, -4), 9, rose)
		draw_colored_polygon(
			PackedVector2Array([Vector2(-15, 0), Vector2(15, 0), Vector2(0, 16)]), rose
		)
	else:
		var extent: Vector2 = icon.get_size()
		extent *= 41.0 / maxf(extent.x, extent.y)
		draw_texture_rect(icon, Rect2(-extent / 2, extent), false)


func _draw_idle(t: float) -> void:
	var gold: Color = Color("ffde79")
	var water: Color = Color("c3f6ff")
	var at: Vector2 = Vector2(45 * cos(t * 2.2), 19 + 10 * sin(t * 3.4))
	match idle_id:
		3, 10:
			# La mariposa de Peek' y la abeja del jardín.
			var wing: Color = Color("fa9772") if idle_id == 3 else Color("fff6dc")
			var radius: float = 5.0 + 4.0 * absf(sin(13 * t))
			for sign_x: int in [-1, 1]:
				draw_circle(at + Vector2(sign_x * radius, -5), radius, wing)
			draw_circle(at, 6, Color("523b2b"))
			if idle_id == 10:
				draw_line(at + Vector2(-1, -5), at + Vector2(-1, 5), gold, 4)
		4:
			for j: int in 3:
				var z: Vector2 = Vector2(28 + j * 10, 36 - 11 * t - j * 13)
				draw_polyline(
					PackedVector2Array(
						[z, z + Vector2(9, 0), z + Vector2(0, 8), z + Vector2(9, 8)]
					),
					Color("fff3bf"),
					3,
					true
				)
		7:
			for j: int in 3:
				var steam: float = fposmod(t * 0.65 + j * 0.33, 1.0)
				draw_circle(
					Vector2(39 + 6 * sin(steam * 7), 46 - 49 * steam),
					4 + steam * 7,
					Color(1, 0.94, 0.81, 0.82 * (1 - steam))
				)
		9, 11, 14:
			var count: int = 1 if idle_id == 9 else (2 if idle_id == 14 else 3)
			for j: int in count:
				var leaf: Vector2 = Vector2(39 * cos(t * 2.2 + j), 7 + 22 * t + j * 11)
				var axis: Vector2 = Vector2.from_angle(t * 2 + j) * 12
				var width: Vector2 = axis.orthogonal() * 0.5
				draw_colored_polygon(
					PackedVector2Array([leaf + axis, leaf + width, leaf - axis, leaf - width]),
					Color("a3da61") if idle_id != 14 else gold
				)
				draw_line(leaf - axis, leaf + axis, Color("52893f"), 2)
		12, 13:
			for j: int in 3:
				var spark: Vector2 = Vector2(42 * cos(t + j * 2), 18 + sin(t * 3 + j) * 15)
				var size_px: float = 4 + sin(t * 5 + j) * 3
				draw_circle(spark, size_px * 2.3, Color("ffdb7533"))
				draw_circle(spark, size_px * 0.65, gold)
				if idle_id == 13:
					draw_line(
						spark - Vector2(0, size_px * 2), spark + Vector2(0, size_px * 2), gold, 2
					)
					draw_line(
						spark - Vector2(size_px * 2, 0), spark + Vector2(size_px * 2, 0), gold, 2
					)
		15, 17:
			for j: int in 3:
				var f: float = fposmod(t * 0.6 + j * 0.33, 1.0)
				if idle_id == 15:
					draw_arc(
						Vector2(35 + sin(f * 7) * 8, 55 - f * 65), 4 + f * 6, 0, TAU, 16, water, 2
					)
				else:
					draw_arc(
						Vector2(37, 114),
						8 + f * 31,
						0.2,
						2.92,
						18,
						Color(0.76, 0.97, 1.0, 1 - f),
						3
					)
		16:
			for j: int in 3:
				draw_arc(Vector2(33, 60), 9 + j * 9 + 5 * sin(t * 6), -0.78, 0.78, 12, gold, 3)
