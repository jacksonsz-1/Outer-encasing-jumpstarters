extends Area3D


@export var spin_speed: float = 2.0

@onready var ground: CSGBox3D = $"../../general_map_features/ground"



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	rotate_y(spin_speed)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	rotate_y(spin_speed * delta)



func _on_body_entered(body: Node3D) -> void:
	print("bullet area entered")
	if body.has_method("ammo_hit"):
		print("body has method")
		body.ammo_hit()
	respawn()
		
		
func respawn() -> void:
	if not ground:
		return
		
	var global_aabb: AABB = ground.global_transform * ground.get_aabb()

	var random_x: float = randf_range(global_aabb.position.x, global_aabb.end.x)
	var random_z: float = randf_range(global_aabb.position.z, global_aabb.end.z)

	global_position = Vector3(random_x, 1, random_z)
