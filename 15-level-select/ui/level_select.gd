extends Control
## A button for every room. A room unlocks once the one before it is done,
## and a strawberry marks the rooms where you kept the fruit.

const BERRY := preload("res://assets/items/strawberry.png")

@onready var grid: GridContainer = %Grid
@onready var back: TextureButton = %Back


func _ready() -> void:
	back.pressed.connect(func(): Game.go_to(Game.TITLE))
	for i in Game.ROOMS.size():
		grid.add_child(_make_button(i))
	# Start on the furthest room you can play.
	grid.get_child(Game.first_unfinished()).grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("back"):
		Game.go_to(Game.TITLE)


func _make_button(i: int) -> TextureButton:
	var button := TextureButton.new()
	button.texture_normal = load("res://assets/ui/levels/%02d.png" % (i + 1))
	button.ignore_texture_size = true
	button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	button.custom_minimum_size = Vector2(38, 34)
	button.pivot_offset = button.custom_minimum_size / 2
	var unlocked := i == 0 or Save.completed(i - 1)
	if unlocked:
		button.pressed.connect(Game.play_room.bind(i))
		button.focus_entered.connect(_grow.bind(button, 1.2))
		button.focus_exited.connect(_grow.bind(button, 1.0))
		button.mouse_entered.connect(button.grab_focus)
	else:
		button.disabled = true
		button.focus_mode = Control.FOCUS_NONE
		button.modulate = Color(0.35, 0.35, 0.45)
	if Save.has_fruit(i):
		var berry := TextureRect.new()
		var icon := AtlasTexture.new()
		icon.atlas = BERRY
		icon.region = Rect2(8, 8, 16, 16)
		berry.texture = icon
		berry.position = Vector2(26, 22)
		button.add_child(berry)
	return button


func _grow(button: Control, size: float) -> void:
	button.create_tween().tween_property(button, "scale", Vector2.ONE * size, 0.08)
