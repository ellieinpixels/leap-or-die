extends Area2D
## An optional pickup. Grab it and reach the door to keep it; die and it
## comes back.

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	Game.fruit_changed.connect(_on_fruit_changed)


func _on_body_entered(_body: Node2D) -> void:
	if Game.has_fruit:
		return
	Game.collect_fruit()
	sprite.play("collected")
	await sprite.animation_finished
	if Game.has_fruit:
		sprite.visible = false


func _on_fruit_changed() -> void:
	# Dropped it by dying: put it back.
	if not Game.has_fruit:
		sprite.visible = true
		sprite.play("idle")
