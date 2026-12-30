extends Node3D

signal ammo

var reloading: bool = false
var reload_timer: SceneTreeTimer = null
@onready var shoot_timer: SceneTreeTimer = get_tree().create_timer(0.1)

@export var mouse_sensitivity: float = Global.sens
@export var damage: float = 25.0
@onready var head: Node3D = $"../.."
@onready var raycast: RayCast3D = $"../bullet"
@onready var gunshot: AudioStreamPlayer3D = $"../../../gunshot"
@onready var reload_label: Label = $"../../../CanvasLayer/reloadTimerLabel"
@onready var ammo_label: Label = $"../../../CanvasLayer/ammoLabel"
@onready var health_label: Label = $"../../../CanvasLayer/healthLabel"

@onready var cam: Camera3D = $".."
@export var max_health: int = 100

@export var player_health: float = 100.0
		
@export var player_ammo: int = 40
@export var reserve_ammo: int = 120
@export var player_ammo_start: int = 40
@export var reserve_ammo_start: int = 120

@onready var bullet = $bullet

@onready var static_body_3d: StaticBody3D = $Cylinder/StaticBody3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("reload"):
		reload()
	if reloading and reload_timer != null:
		reload_label.show()
		# Displays remaining time like "2.4" (use "%.0f" for whole numbers like "2")
		reload_label.text = "%.1f" % reload_timer.time_left
	else:
		reload_label.hide()
	
func _on_player_1_gun_1_shoot() -> void:
	
	if shoot_timer.time_left != 0:
		return
	if player_ammo >= 1:
		player_ammo -= 1
		update_ammo_label()
	
	
		raycast.force_raycast_update()
		
		if raycast.is_colliding():
			var point = raycast.get_collision_point()
			var collider: Object = raycast.get_collider()
			if collider.has_method("take_damage"):
				collider.take_damage.rpc(2)

				
				
		shoot_timer = get_tree().create_timer(0.05)
	else:
		reload()
	
func reload() -> void:	
	if reloading:
		return
	if reserve_ammo <= 0:
		return
	reloading = true
	reload_timer = get_tree().create_timer(3.0)
	await reload_timer.timeout
	
	reserve_ammo = reserve_ammo - (20 - player_ammo)
	player_ammo = 20
	update_ammo_label()
	
	reload_timer = null
	reloading = false
	
func update_ammo_label() -> void:
	ammo_label.text = "%d / %d" % [player_ammo, reserve_ammo]
	
func ammo_hit():
	if reserve_ammo < reserve_ammo_start:
		reserve_ammo = reserve_ammo_start
		update_ammo_label()
