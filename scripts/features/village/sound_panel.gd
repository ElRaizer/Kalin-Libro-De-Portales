extends PanelContainer

signal closed
const SPEAKER: Texture2D = preload("res://Arte/aldea/sound/speaker.svg")
const MUTED: Texture2D = preload("res://Arte/aldea/sound/muted.svg")
@onready var card: Panel = $Center/Card
@onready var sliders: Array[HSlider] = [
	card.get_node("Music"), card.get_node("Effects"), card.get_node("Ambience")
]
@onready var toggle: Button = $Center/Card/Toggle


func _ready() -> void:
	sliders[0].value_changed.connect(AudioManager.set_music_volume)
	sliders[1].value_changed.connect(AudioManager.set_effects_volume.bind(false))
	sliders[2].value_changed.connect(AudioManager.set_ambience_volume)
	sliders[1].drag_ended.connect(_preview)
	toggle.pressed.connect(_toggle)
	$Center/Card/Close.pressed.connect(closed.emit)
	AudioManager.volume_changed.connect(_refresh)
	_refresh()
	if AudioManager.muted:
		toggle.grab_focus()
	else:
		sliders[0].grab_focus()


func _toggle() -> void:
	AudioManager.set_muted(not AudioManager.muted)


func _preview(changed: bool) -> void:
	if changed and not AudioManager.muted:
		AudioManager.play_sfx("acierto")


func _refresh() -> void:
	var values: Array[float] = [
		AudioManager.music_volume, AudioManager.effects_volume, AudioManager.ambience_volume
	]
	for i: int in sliders.size():
		sliders[i].set_value_no_signal(values[i])
		var level: Label = card.get_node(str(sliders[i].name) + "Level")
		level.text = "%d%%" % roundi(values[i] * 100)
	toggle.icon = MUTED if AudioManager.muted else SPEAKER
	toggle.text = "Activar sonido" if AudioManager.muted else "Silenciar todo"
	$Center/Card/Title.text = "En silencio" if AudioManager.muted else "Sonido"
