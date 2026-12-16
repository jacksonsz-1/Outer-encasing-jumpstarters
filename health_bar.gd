extends ProgressBar
@onready var player: CharacterBody3D = $"../../.."

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass



func update_bar(current_health: float, max_health: float) -> void:
	max_value = max_health
	value = current_health


func _on_player_1_health_changed(current_health: float, max_health: float) -> void:
	update_bar(current_health, max_health)
