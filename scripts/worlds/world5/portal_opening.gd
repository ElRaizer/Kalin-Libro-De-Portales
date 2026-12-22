extends RefCounted

const HOME = preload("res://scripts/ui/shared/home_symbol.gd")

const DURATION = 8.4
const CENTER = Vector2(640, 146)
const GOLD = Color("ffe49b")
const AQUA = Color("87f3e7")


static func draw(canvas: CanvasItem, time: float, calm: bool) -> void:
	var t: float = 3.5 if calm else time * 3.6 / DURATION
	var awake: float = smoothstep(0, 0.8, t)
	var radius: float = 94 * smoothstep(0.7, 2.5, t)
	for side: int in [-1, 1]:
		var route: PackedVector2Array = PackedVector2Array(
			[
				Vector2(640, 498),
				Vector2(640 + side * 132, 498),
				Vector2(640 + side * 236, 390),
				Vector2(640 + side * 236, 186),
				Vector2(640 + side * 116, 146)
			]
		)
		for i: int in 4:
			var end: Vector2 = route[i].lerp(route[i + 1], clampf(awake * 4 - i, 0, 1))
			if end != route[i]:
				canvas.draw_line(route[i], end, Color(AQUA, 0.19), 11, true)
				canvas.draw_line(route[i], end, Color(AQUA, 0.89), 3, true)
	if not calm:
		for i: int in 44:
			var f: float = fposmod(time * 0.32 + i * 0.618, 1.0)
			var angle: float = TAU * i / 44 + f * 1.4
			var mote: Vector2 = CENTER + Vector2.from_angle(angle) * lerpf(208, 92, f)
			var light: float = sin(f * PI) * smoothstep(0.2, 1.8, t)
			canvas.draw_circle(mote, 6, Color(GOLD, light * 0.13))
			canvas.draw_circle(mote, 2, Color(GOLD, light))
		for i: int in 3:
			var wave: float = clampf((time - 4.3 - i * 0.8) / 2.0, 0, 1)
			if wave > 0 and wave < 1:
				canvas.draw_arc(
					CENTER,
					108 + wave * 215,
					0,
					TAU,
					96,
					Color(AQUA, 0.52 * sin(wave * PI)),
					4,
					true
				)
	if radius > 1:
		for i: int in 12:
			var f: float = i / 12.0
			canvas.draw_circle(CENTER, radius * (1.0 - f), Color("27849c").lerp(Color("c5faf0"), f))
		for i: int in 3:
			var phase: float = t * 1.6 + i * TAU / 3.0
			canvas.draw_arc(
				CENTER, radius * 0.87, phase, phase + 1.25, 32, Color(AQUA, 0.8), 4, true
			)
		var home: float = smoothstep(2.05, 3.0, t)
		if home > 0:
			HOME.paint(canvas, CENTER, 0.59, home)
	for i: int in 8:
		var angle: float = -PI * 0.5 + TAU * i / 8
		var socket: Vector2 = CENTER + Vector2.from_angle(angle) * 116
		var travel: float = smoothstep(0.15 + 0.1 * i, 1.5 + 0.1 * i, t)
		var pos: Vector2 = Vector2(640, 288).lerp(socket, travel)
		pos.x += sin(PI * travel) * (-85 if i < 4 else 85)
		if travel > 0 and travel < 1:
			canvas.draw_rect(Rect2(pos - Vector2(7, 10), Vector2(14, 20)), GOLD)
		canvas.draw_circle(socket, 22, Color(GOLD, 0.22 * travel))
		canvas.draw_circle(socket, 15, Color(GOLD, 0.34 * travel))
