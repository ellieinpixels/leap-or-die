extends Control
## The title screen: start the game, pick a level, or quit.

@onready var play: Button = %Play
@onready var levels: Button = %Levels
@onready var quit: Button = %Quit


func _ready() -> void:
	play.pressed.connect(func(): Game.play_room(0))
	levels.pressed.connect(func(): Game.go_to(Game.LEVEL_SELECT))
	quit.pressed.connect(get_tree().quit)
	play.grab_focus()
