extends Node3D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.




@export var speed_degrees := Vector3(10, 100, 10)

func _process(delta: float) -> void:
	rotation_degrees += speed_degrees * delta * 3
