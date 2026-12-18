extends CharacterBody3D


const SPEED = 6
const JUMP_VELOCITY = 6.2
signal health_changed(current_health: float)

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

@export var player_health: float = 100.0:
	set(new_value):
		player_health = clamp(new_value, 0.0, max_health)
		update_health_label()
		
@export var player_ammo: int = 40
@export var reserve_ammo: int = 120

func _enter_tree():
	set_multiplayer_authority(name.to_int())
	
	
func _ready():
	player_health = max_health
	if is_multiplayer_authority():
		
		var health_bar = get_tree().get_first_node_in_group("health_bar")
		if health_bar:
			health_changed.connect(health_bar.update_bar)
			
		update_health_label()
		
		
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
	if Input.is_action_pressed("shoot"):
		shoot_bullet()
		play_gun()
		
	if not Input.is_action_pressed("shoot") and gunshot.playing or reloading or player_ammo == 0:
		gunshot.stop()
	
	if Input.is_action_pressed("rsp"):
		respawn.rpc()
	if Input.is_action_just_pressed("reload"):
		reload()
	if Input.is_action_pressed("zoom"):
		$Node3D/Camera3D.fov = lerp($Node3D/Camera3D.fov, 30.0, 0.2)
	else:
		$Node3D/Camera3D.fov = lerp($Node3D/Camera3D.fov, 75.0, 0.2)
	if reloading and reload_timer != null:
		reload_label.show()
		# Displays remaining time like "2.4" (use "%.0f" for whole numbers like "2")
		reload_label.text = "%.1f" % reload_timer.time_left
	else:
		reload_label.hide()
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
	if shoot_timer.time_left != 0:
		return
	if player_ammo >= 1:
		player_ammo -= 1
		update_ammo_label()
	
		raycast.force_raycast_update()
		
		if raycast.is_colliding():
			var point = raycast.get_collision_point()
			var collider: Object = raycast.get_collider()
			print(collider)
			if collider.has_method("take_damage"):
				collider.take_damage.rpc(2)
				
		shoot_timer = get_tree().create_timer(0.05)
	else:
		reload()
	
			
			
			
			
@rpc("any_peer", "call_local", "reliable")
func take_damage(val: float) -> void:
	player_health -= val
	update_health_label()
	
	
	if player_health <= 0:
		if is_multiplayer_authority():
			respawn.rpc()
		
@rpc("any_peer", "call_local", "reliable")
func play_gun() -> void:
	if Input.is_action_pressed("shoot"):
		if not gunshot.playing:
			gunshot.play()
	else:
		gunshot.stop()


		
		
@rpc("any_peer", "call_local", "reliable")
func respawn() -> void:
	visible = false
	$CollisionShape3D.set_deferred("disabled", true)
	await get_tree().create_timer(3.0).timeout #3 second delay
	player_health = 100
	Global.local_player_hp = player_health
	player_ammo = 20
	Global.local_player_ammo = player_ammo
	global_position = Vector3(0, 2, 0)
	score += 1;

@rpc("any_peer", "call_local", "reliable")
func finish_respawn() -> void:
	visible = true
	$CollisionShape3D.set_deferred("disabled", false)
	
	
func update_ammo_label() -> void:
	ammo_label.text = "%d / %d" % [player_ammo, reserve_ammo]
func update_health_label() -> void:
	if is_multiplayer_authority():
		health_label.text = "%d" % [player_health]
		health_changed.emit(player_health)
		
	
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
