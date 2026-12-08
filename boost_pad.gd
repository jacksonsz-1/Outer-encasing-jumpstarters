extends Area3D

signal boost_pad(peer_id: int)
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	


func _on_body_entered(body: Node3D) -> void:
	print("on pad")
	if body.is_in_group("players"):
		var player_node = body
		player_node.velocity.y += 15
		print("recognized player")
		
		
		
