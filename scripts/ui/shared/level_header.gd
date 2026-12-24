extends Panel
class_name LevelHeader

signal menu_pressed
signal book_pressed

@export var title: String = "Nivel"

@onready var navigation: NavigationIcon = NavigationIcon.new()
@onready var title_label: Label = $Bar/TitleLabel
@onready var magic_label: Label = $Bar/MagicLabel
@onready var menu_button: Button = $Bar/MenuButton
@onready var book_button: Button = $Bar/BookButton


func _ready() -> void:
	title_label.text = ""
	accessibility_name = title
	navigation.attach(menu_button, NavigationIcon.Action.MENU)
	NavigationIcon.new().attach($Bar/HelpButton, NavigationIcon.Action.HELP)
	NavigationIcon.new().attach(book_button, NavigationIcon.Action.BOOK)
	menu_button.pressed.connect(menu_pressed.emit)
	book_button.pressed.connect(book_pressed.emit)
	GameManager.magic_points_changed.connect(set_magic_points)
	set_magic_points(GameManager.session.magic_points)


func use_return_button() -> void:
	navigation.set_action(menu_button, NavigationIcon.Action.BACK)


func set_title(value: String) -> void:
	title = value
	if is_node_ready():
		accessibility_name = value


func set_magic_points(_value: int) -> void:
	magic_label.text = GameManager.recovered_pages_text()
