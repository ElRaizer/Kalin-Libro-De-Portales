extends Control

signal change(amount: int)
var buttons: Dictionary = {}
var total: Label
var note: Label
var tray: CountingProvision
var top: NumeralView
var bottom: NumeralView
var arrival: Tween


func setup(sample: CountingProvision, reference: NumeralView) -> void:
	size = Vector2(868, 456)
	for i: int in 3:
		var value: int = [1, 5, 20][i]
		var x: int = 25 + 275 * i
		label_at(["Semilla", "Cucharada", "Canasta"][i], Rect2(x, 310, 265, 40), 24)
		for sign_value: int in [-1, 1]:
			var button: Button = Button.new()
			button.theme_type_variation = &"KalinPrimaryButton"
			button.text = ("+ " if sign_value > 0 else "− ") + str(value)
			button.add_theme_font_size_override("font_size", 26)
			button.position = Vector2(x + (136 if sign_value > 0 else 0), 357)
			button.size = Vector2(126, 72)
			button.pressed.connect(change.emit.bind(value * sign_value))
			buttons[value * sign_value] = button
			add_child(button)
	note = label_at("", Rect2(12, 4, 844, 48), 26)
	var stone: TextureRect = TextureRect.new()
	stone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stone.texture = preload("res://Arte/numeros/tablilla.svg")
	stone.position = Vector2(55, 62)
	stone.size = Vector2(320, 233)
	add_child(stone)
	top = floor_view(reference, 81, 60)
	bottom = floor_view(reference, 162, 106)
	tray = CountingProvision.new()
	tray.tray_texture = sample.tray_texture
	tray.seed_texture = sample.seed_texture
	tray.position = Vector2(432, 58)
	tray.size = Vector2(238, 242)
	add_child(tray)
	total = label_at("", Rect2(660, 102, 202, 140), 42)
	hide()


func floor_view(sample: NumeralView, y: int, height: int) -> NumeralView:
	var view: NumeralView = NumeralView.new()
	view.dot_texture = sample.dot_texture
	view.bar_texture = sample.bar_texture
	view.shell_texture = sample.shell_texture
	view.position = Vector2(90, y)
	view.size = Vector2(250, height)
	view.gap = 5.0
	view.piece_scale = 0.72
	add_child(view)
	return view


func label_at(title: String, rect: Rect2, font_size: int) -> Label:
	var label: Label = Label.new()
	label.text = title
	label.position = rect.position
	label.size = rect.size
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color("16574b"))
	add_child(label)
	return label


func update_amount(session: CountingSession, content: CountingSet, animate: bool) -> void:
	var amount: int = session.numeral_value()
	var start: int = session.initial_amount(content)
	var target: int = session.target(content)
	note.text = (
		"Lee la tablilla y llena la canasta"
		if start == 0
		else "Ya tienes %d semillas. Completa la canasta." % start
	)
	show_target(target)
	total.text = str(amount)
	total.position.y = 95
	var old: float = tray.revealed
	if arrival:
		arrival.kill()
	tray.show_quantity(amount, false)
	if animate and not AccessibilityManager.reduced_motion:
		arrival = create_tween()
		arrival.tween_property(tray, "revealed", float(amount), 0.3).from(old)
	for delta: int in buttons:
		buttons[delta].disabled = amount + delta < start or amount + delta > MayaNumeral.max_value()


func show_target(target: int) -> void:
	top.show_value(MayaNumeral.twenties_of(target))
	bottom.show_value(MayaNumeral.units_of(target), MayaNumeral.needs_shell(target))
	# Ajusta el conjunto completo al piso, incluida la fila de puntos sobre tres barras.
	var rows: int = bottom.bars + int(bottom.dots > 0)
	var height: float = bottom.bars * bottom.bar_texture.get_height()
	if bottom.dots > 0:
		height += bottom.dot_texture.get_height()
	bottom.piece_scale = minf(
		0.72, (bottom.size.y - bottom.gap * maxi(0, rows - 1)) / maxf(1.0, height)
	)
