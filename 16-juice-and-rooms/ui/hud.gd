extends CanvasLayer
## Room number, deaths, the fruit, and the room's best result.

@onready var label: Label = $Label
@onready var best: Label = $Best
@onready var fruit: TextureRect = $Fruit


func _ready() -> void:
	Game.deaths_changed.connect(_refresh)
	Game.fruit_changed.connect(_refresh)
	# The room sets the room number after its children (us) are ready.
	_refresh.call_deferred()


func _refresh() -> void:
	label.text = "ROOM %d   DEATHS: %d" % [Game.room + 1, Game.deaths]
	var fewest := Save.fewest_deaths(Game.room)
	best.text = "BEST: %d" % fewest if fewest >= 0 else ""
	# Faint until you're holding it, or if you've kept it before.
	var kept: bool = Game.has_fruit or Save.has_fruit(Game.room)
	fruit.modulate.a = 1.0 if kept else 0.3
