extends Control
## The title screen: play on from where you left off, pick a level, or quit.

@onready var play: Button = %Play
@onready var levels: Button = %Levels
@onready var quit: Button = %Quit


func _ready() -> void:
	play.pressed.connect(func(): Game.play_room(Game.first_unfinished()))
	levels.pressed.connect(func(): Game.go_to(Game.LEVEL_SELECT))
	quit.pressed.connect(get_tree().quit)
	# A web page can't quit, so don't offer it there.
	quit.visible = not OS.has_feature("web")
	play.grab_focus()
