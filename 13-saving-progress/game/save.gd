extends Node
## Autoload: the best result for each room, kept in a ConfigFile on disk.

var path := "user://save.cfg"

var _file := ConfigFile.new()


func _ready() -> void:
	_file.load(path)


## Points the save somewhere else, used by the tests so they never touch
## the real save.
func use_file(new_path: String) -> void:
	path = new_path
	_file = ConfigFile.new()
	_file.load(path)


func clear() -> void:
	_file = ConfigFile.new()
	_file.save(path)


func completed(room: int) -> bool:
	return _file.get_value(_section(room), "completed", false)


## Fewest deaths, or -1 if the room has never been finished.
func fewest_deaths(room: int) -> int:
	return _file.get_value(_section(room), "fewest_deaths", -1)


func has_fruit(room: int) -> bool:
	return _file.get_value(_section(room), "fruit", false)


func record(room: int, deaths: int, fruit: bool) -> void:
	var section := _section(room)
	_file.set_value(section, "completed", true)
	var fewest := fewest_deaths(room)
	if fewest < 0 or deaths < fewest:
		_file.set_value(section, "fewest_deaths", deaths)
	if fruit:
		_file.set_value(section, "fruit", true)
	_file.save(path)


func _section(room: int) -> String:
	return "room_%02d" % (room + 1)
