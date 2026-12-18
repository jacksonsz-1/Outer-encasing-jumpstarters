extends Node3D

var peer = ENetMultiplayerPeer.new()
@export var player_scene : PackedScene
@onready var ip_input: LineEdit = $CanvasLayer/IPInput

func _on_host_pressed() -> void:
	peer.create_server(1050)
	multiplayer.multiplayer_peer = peer
	multiplayer.peer_connected.connect(add_player)
	add_player()
	$CanvasLayer.hide()

func _on_join_pressed() -> void:
	var target_ip := ip_input.text.strip_edges()
	if target_ip.is_empty():
		target_ip = "127.0.0.1"
	peer.create_client("10.176.33.215", 1050) #local is 127.0.0.1, jackson's is 10.176.33.215
	multiplayer.multiplayer_peer = peer
	$CanvasLayer.hide()


func add_player(id = 1):
	var player = player_scene.instantiate()
	player.name = str(id)
	call_deferred("add_child", player)
	
	
func exit_game(id):
	multiplayer.peer_diconnected.connect(del_player)
	del_player(id)
	
func del_player(id):
	rpc("_del_player", id)
	
@rpc("any_peer", "call_local")
func _del_player(id):
	get_node(str(id)).queue_free()


func _on_h_slider_value_changed(value: float) -> void:
	Global.sens = value


func _on_booster_pad_body_entered(body: Node3D) -> void:
	pass # Replace with function body.


func _on_button_pressed() -> void:
	pass # Replace with function body.
