extends CharacterBody3D


const SPEED = 6
const JUMP_VELOCITY = 6.2
signal health_changed(current_health: float)
signal gun_1_shoot
signal gun_2_shoot

@onready var score = 0;
var reloading: bool = false
var reload_timer: SceneTreeTimer = null
@onready var shoot_timer: SceneTreeTimer = get_tree().create_timer(0.1)

@export var mouse_sensitivity: float = Global.sens
@export var damage: float = 25.0
@onready var head: Node3D = $Node3D
@onready var raycast: RayCast3D = $Node3D/Camera3D/bullet
@onready var gunshot: AudioStreamPlayer3D = $gunshot
@onready var reload_label: Label = $CanvasLayer/reloadTimerLabel
@onready var ammo_label: Label = $CanvasLayer/ammoLabel
@onready var health_label: Label = $CanvasLayer/healthLabel

@onready var cam: Camera3D = $Node3D/Camera3D
@export var max_health: int = 100

@export var player_health: float = 100.0
		
@export var player_ammo: int = 40
@export var player_ammo_start: int = 40
@export var reserve_ammo: int = 120
@export var reserve_ammo_start: int = 120


@onready var halo: MeshInstance3D = $Node3D/Camera3D/Halo
@onready var gun_1: Node3D = $Node3D/Camera3D/MGP7_gun

@onready var health_bar: Sprite3D = $Sprite3D


func _enter_tree():
	set_multiplayer_authority(name.to_int())
	
	
func _ready():
	
	if is_multiplayer_authority():
		health_bar.hide()
	
	player_health = max_health
	if is_multiplayer_authority():
		
		var health_bar = get_tree().get_first_node_in_group("health_bar")
		if health_bar:
			health_changed.connect(health_bar.update_bar)
			
		update_health_label()
		health_changed.emit(player_health)
		
		
	update_ammo_label()
	if not is_multiplayer_authority():
		$CanvasLayer.hide()
		set_process(false)
	raycast.target_position = Vector3(0, 0, -100.0)
	raycast.enabled = true 
	raycast.add_exception(self)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	cam.current = is_multiplayer_authority()
	
	
func _physics_process(delta: float) -> void:
	
		
	if not Input.is_action_pressed("shoot") and gunshot.playing:
		gunshot.stop()
		
	elif reloading:
		gunshot.stop()
		
	elif player_ammo == 0:
		gunshot.stop()
		
	elif Input.is_action_pressed("shoot"):
		shoot_bullet()
		play_gun()
		
	if Input.is_action_pressed("rsp"):
		respawn.rpc()
	if Input.is_action_pressed("zoom"):
		$Node3D/Camera3D.fov = lerp($Node3D/Camera3D.fov, 30.0, 0.2)
	else:
		$Node3D/Camera3D.fov = lerp($Node3D/Camera3D.fov, 75.0, 0.2)
	
	if is_multiplayer_authority():
		if not is_on_floor():
			velocity += get_gravity() * delta

		# Handle jump.
		if Input.is_action_just_pressed("ui_accept") and is_on_floor():
			velocity.y = JUMP_VELOCITY

		# Get the input direction and handle the movement/deceleration.
		# As good practice, you should replace UI actions with custom gameplay actions.
		var input_dir := Input.get_vector("left", "right", "up", "down")
		var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		if direction:
			velocity.x = direction.x * SPEED
			velocity.z = direction.z * SPEED
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)
			velocity.z = move_toward(velocity.z, 0, SPEED)

		move_and_slide()

func _input(event: InputEvent) -> void:
	if not is_multiplayer_authority():
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		head.rotate_x(-event.relative.y * mouse_sensitivity)
		head.rotation.x = clamp(head.rotation.x, deg_to_rad(-89), deg_to_rad(89))
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if event is InputEventMouseButton and event.pressed:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _on_h_slider_value_changed(value: float) -> void:
	mouse_sensitivity = value
	
func shoot_bullet() -> void:
	gun_1_shoot.emit()
			
@rpc("any_peer", "call_local", "reliable")
func take_damage(val: float) -> void:
	player_health -= val
	update_health_label()
	health_changed.emit(player_health)
	
	
	if player_health <= 0:
		if is_multiplayer_authority():
			respawn.rpc()
		
@rpc("any_peer", "call_local", "reliable")
func play_gun() -> void:
	if Input.is_action_pressed("shoot") && not reloading:
		if not gunshot.playing:
			gunshot.play()
	else:
		gunshot.stop()


		
		
@rpc("any_peer", "call_local", "reliable")
func respawn() -> void:
	visible = false
	$CollisionShape3D.disabled = true
	await get_tree().create_timer(3.0).timeout #3 second delay
	visible = true
	$CollisionShape3D.disabled = false
	player_health = reserve_ammo_start
	player_ammo = player_ammo_start
	global_position = Vector3(0, 2, 0)
	score += 1;
	health_changed.emit(player_health)

@rpc("any_peer", "call_local", "reliable")
func finish_respawn() -> void:
	visible = true
	$CollisionShape3D.set_deferred("disabled", false)
	
	
func update_ammo_label() -> void:
	
	print("player ammo: ", player_ammo)
	print("player ammo start: ", player_ammo_start)
	print("player ammo reserve : ", reserve_ammo)
	print("player ammo reserve : ", reserve_ammo_start)
	
	ammo_label.text = "%d / %d" % [player_ammo, reserve_ammo]
func update_health_label() -> void:
	if is_multiplayer_authority():
		health_label.text = "%d" % [player_health]


func _on_mgp_7_gun_ammo() -> void:
	print("ammo hit recieved")
	if reserve_ammo < reserve_ammo_start:
		reserve_ammo = reserve_ammo_start
	update_ammo_label()





func _on_mgp_7_gun_ammo_update(player_ammo1: Variant, reserve_ammo1: Variant) -> void:
	player_ammo = player_ammo
	reserve_ammo = reserve_ammo
	
func ammo_hit():
	if not is_multiplayer_authority():
		return
	else:
		gun_1.ammo_hit()
		

func teleport():
	global_position = Vector3(0, 100, 100)
		
