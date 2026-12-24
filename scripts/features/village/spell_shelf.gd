extends HBoxContainer

signal purchased(word: String)
const FRAMES: Array[Texture2D] = [
	preload("res://Arte/aldea/spells/forest.svg"),
	preload("res://Arte/aldea/spells/sun.svg"),
	preload("res://Arte/aldea/spells/moon.svg"),
	preload("res://Arte/aldea/spells/water.svg")
]

const TABS: Array[String] = ["Objetos", "Alimentos", "Atributos"]
const ATTRIBUTES: Dictionary = {
	"mejen": preload("res://Arte/aldea/spells/small.svg"),
	"nojoch": preload("res://Arte/aldea/spells/large.svg"),
	"Jats'uts": preload("res://Arte/aldea/spells/pretty.svg"),
	"chich": preload("res://Arte/aldea/spells/strong.svg"),
	"ki'": preload("res://Arte/aldea/spells/tasty.svg")
}


static func words_for(page: int) -> Array[String]:
	var words: Array[String] = []
	for word: String in MagicEconomy.design_words():
		var category: int = 2
		if word in CombinationCatalog.BASICS:
			category = 0 if word in CombinationCatalog.FURNITURE and word != "janal" else 1
		if category == page:
			words.append(word)
	return words


static func translation(word: String) -> String:
	if word == "ja'":
		return "Vaso de agua"
	return GameContent.VOCABULARY[word].spanish


static func name_for(item: int) -> String:
	var key: String = GladeProgress.ITEMS[item]
	if key.ends_with("|"):
		return translation(key.get_slice("|", 0))
	return CombinationCatalog.row(key)[2]


static func texture(key: String) -> Texture2D:
	var noun: String = key.get_slice("|", 0)
	var quality: String = key.get_slice("|", 1)
	var base: Texture2D = VillageUseArt.object_texture(noun, quality)
	if noun != "k'áan" and quality not in ["ki'", "Jats'uts"]:
		return base
	if noun != "k'áan" and key in VillageUseArt.OBJECTS:
		return base
	var image: Image = base.get_image()
	if noun == "k'áan":
		var front: Texture2D = VillageUseArt.HAMMOCK_FRONTS.get(
			quality, VillageUseArt.HAMMOCK_FRONT
		)
		var cloth: Image = front.get_image()
		image.blend_rect(cloth, Rect2i(Vector2i.ZERO, cloth.get_size()), Vector2i.ZERO)
	else:
		var badge: Image = ATTRIBUTES[quality].get_image()
		badge.resize(72, 72, Image.INTERPOLATE_LANCZOS)
		image.blend_rect(badge, Rect2i(0, 0, 72, 72), Vector2i(image.get_width() - 76, 0))
	return ImageTexture.create_from_image(image)


static func needs_review(session: GameSession, word: String) -> bool:
	if word in session.glade.reviewed or word in session.economy.designs:
		return false
	var key: String = VocabularyCatalog.resolve(word)
	var record: Dictionary = LearningProgress.sanitize(session.learning_progress.get(key))
	return record.writing == 0 and int(session.economy.awards.get(key, 0)) < 10


func populate(session: GameSession, page: int) -> void:
	add_theme_constant_override("separation", 12)
	var words: Array[String] = words_for(page)
	for i: int in words.size():
		var word: String = words[i]
		var card: PanelContainer = PanelContainer.new()
		add_child(card)
		var paper: StyleBoxFlat = StyleBoxFlat.new()
		paper.bg_color = Color("fff3d1")
		paper.set_corner_radius_all(22)
		paper.set_content_margin_all(12)
		card.add_theme_stylebox_override("panel", paper)
		var column: VBoxContainer = VBoxContainer.new()
		column.add_theme_constant_override("separation", 6)
		card.add_child(column)
		var frame: TextureRect = TextureRect.new()
		frame.texture = FRAMES[(i + page) % FRAMES.size()]
		frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		frame.custom_minimum_size = Vector2(186, 132)
		column.add_child(frame)
		var sprite: TextureRect = TextureRect.new()
		sprite.texture = ATTRIBUTES[word] if page == 2 else texture(CombinationCatalog.key(word))
		sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		frame.add_child(sprite)
		sprite.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		sprite.offset_top = 8
		sprite.offset_bottom = -8
		_label(column, word, 23)
		_label(column, translation(word), 18)
		var cost: int = MagicEconomy.price(word)
		if word in session.economy.designs:
			_badge(frame, preload("res://Arte/aldea/spells/owned.svg"))
			_label(column, "Ya es tuyo", 20, Color("176848"))
		elif word not in session.words_learned:
			_badge(frame, preload("res://Arte/aldea/spells/locked.svg"))
			sprite.modulate = Color(0.45, 0.51, 0.52, 0.64)
			_label(column, "Por aprender", 20, Color("6a5361"))
		elif not session.economy.built and word not in MagicEconomy.FIRST_DESIGNS:
			_label(column, "Primero la mesa", 19)
		elif session.magic_points < cost:
			_label(
				column,
				"%d pts · Faltan %d" % [cost, cost - session.magic_points],
				18,
				Color("993822")
			)
		elif MagicEconomy.FIRST_PROJECT not in session.economy.preparations:
			_label(column, "Prepara el rincón", 18)
		else:
			var button: Button = Button.new()
			button.text = (
				("Practicar · %d pts" if needs_review(session, word) else "Comprar · %d pts") % cost
			)
			button.custom_minimum_size.y = 46
			button.add_theme_font_size_override("font_size", 19)
			button.pressed.connect(purchased.emit.bind(word))
			column.add_child(button)


func _label(parent: Control, value: String, pixels: int, ink: Color = Color("194942")) -> void:
	var label: Label = Label.new()
	label.text = value
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_color_override("font_color", ink)
	label.add_theme_font_size_override("font_size", pixels)
	parent.add_child(label)


func _badge(frame: Control, badge_texture: Texture2D) -> void:
	var icon: TextureRect = TextureRect.new()
	icon.texture = badge_texture
	icon.position = Vector2(144, 6)
	frame.add_child(icon)
