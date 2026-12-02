extends Area2D
## Throws the frog straight up when it lands on the pad.

## Launch speed in pixels per second; higher goes higher.
@export var bounce_speed := 540.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("bounce") and body.velocity.y >= 0.0:
		body.bounce(bounce_speed)
		sprite.play("jump")
		await sprite.animation_finished
		sprite.play("idle")
