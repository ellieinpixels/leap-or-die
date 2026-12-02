extends Area2D
## Blows anything in its column upward.

## The upward speed it pushes towards, in pixels per second.
@export var lift_speed := 220.0
## How hard it pushes, in pixels per second squared. Must beat gravity.
@export var push := 3200.0


func _physics_process(delta: float) -> void:
	for body in get_overlapping_bodies():
		if body is CharacterBody2D:
			body.velocity.y = move_toward(body.velocity.y, -lift_speed, push * delta)
