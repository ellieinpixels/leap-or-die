extends CanvasLayer
## Autoload: the list of rooms, the death counts, the fruit, and moving
## between rooms behind a screen wipe.

signal deaths_changed
signal fruit_changed

const ROOMS: Array[String] = [
	"res://rooms/room_01.tscn",
	"res://rooms/room_02.tscn",
	"res://rooms/room_03.tscn",
	"res://rooms/room_04.tscn",
	"res://rooms/room_05.tscn",
	"res://rooms/room_06.tscn",
	"res://rooms/room_07.tscn",
	"res://rooms/room_08.tscn",
	"res://rooms/room_09.tscn",
	"res://rooms/room_10.tscn",
	"res://rooms/room_11.tscn",
	"res://rooms/room_12.tscn",
	"res://rooms/room_13.tscn",
	"res://rooms/room_14.tscn",
	"res://rooms/room_15.tscn",
	"res://rooms/room_16.tscn",
	"res://rooms/room_17.tscn",
	"res://rooms/room_18.tscn",
	"res://rooms/room_19.tscn",
	"res://rooms/room_20.tscn",
]

var room := 0
var deaths := 0
var room_deaths := 0
## Holding this room's fruit. It only counts once you reach the door.
var has_fruit := false

var _busy := false

@onready var wipe: Control = $Wipe


const TITLE := "res://ui/title.tscn"
const LEVEL_SELECT := "res://ui/level_select.tscn"
const CONFETTI := preload("res://effects/confetti.tscn")


func _unhandled_input(event: InputEvent) -> void:
	# Restart and back only mean something inside a room.
	if not in_room():
		return
	if event.is_action_pressed("restart"):
		restart_room()
	elif event.is_action_pressed("back"):
		go_to(LEVEL_SELECT)


func in_room() -> bool:
	var scene := get_tree().current_scene
	return scene != null and scene.scene_file_path in ROOMS


## Called by each room as it starts, so running one room with F6 still
## knows which room it is.
func enter_room(path: String) -> void:
	if path in ROOMS:
		room = ROOMS.find(path)
	room_deaths = 0
	has_fruit = false


func add_death() -> void:
	deaths += 1
	room_deaths += 1
	deaths_changed.emit()
	if has_fruit:
		has_fruit = false
		fruit_changed.emit()
	await hit_stop(0.08)
	shake(6.0, 0.25)


## Freezes the game for a moment so a hit lands.
func hit_stop(seconds: float) -> void:
	Engine.time_scale = 0.05
	await get_tree().create_timer(seconds, true, false, true).timeout
	Engine.time_scale = 1.0


## Jolts the whole room around, settling back over the given time.
func shake(strength: float, seconds: float) -> void:
	var scene := get_tree().current_scene as Node2D
	if scene == null:
		return
	var tween := scene.create_tween()
	var steps := 6
	for i in steps:
		var fade := 1.0 - float(i) / steps
		var offset := Vector2(randf_range(-1, 1), randf_range(-1, 1)) * strength * fade
		tween.tween_property(scene, "position", offset.round(), seconds / steps)
	tween.tween_property(scene, "position", Vector2.ZERO, seconds / steps)


## A burst of confetti, used when the frog reaches the door.
func celebrate(at: Vector2) -> void:
	var confetti := CONFETTI.instantiate()
	confetti.global_position = at
	get_tree().current_scene.add_child(confetti)


func collect_fruit() -> void:
	has_fruit = true
	fruit_changed.emit()


func next_room() -> void:
	Save.record(room, room_deaths, has_fruit)
	if room == ROOMS.size() - 1:
		await go_to(LEVEL_SELECT)
		return
	room += 1
	await go_to(ROOMS[room])


func play_room(index: int) -> void:
	room = index
	await go_to(ROOMS[room])


func restart_room() -> void:
	await go_to(ROOMS[room])


## The first room not finished yet, where Play picks up.
func first_unfinished() -> int:
	for i in ROOMS.size():
		if not Save.completed(i):
			return i
	return 0


func go_to(path: String) -> void:
	await _go(path)


func _go(path: String) -> void:
	if _busy:
		return
	_busy = true
	await wipe.cover()
	get_tree().change_scene_to_file(path)
	await get_tree().process_frame
	await get_tree().process_frame
	await wipe.reveal()
	_busy = false
