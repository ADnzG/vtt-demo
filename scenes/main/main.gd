extends Node2D

@onready var ip_input := $Control/LineEdit
@onready var host_button := $Control/HostBtn
@onready var join_button := $Control/JoinBtn
@onready var spawner := $MultiplayerSpawner
@onready var spawnbutton: Button = $GameWorld/Button

var token_scene = preload("res://scenes/token/token.tscn")
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	host_button.pressed.connect(_on_host_pressed)
	join_button.pressed.connect(_on_join_pressed)
	spawnbutton.pressed.connect(_on_spawn_pressed)
	
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)

func _on_spawn_pressed():
	spawner.make_token()
	
func _on_host_pressed():
	var peer = ENetMultiplayerPeer.new()
	peer.create_server(3008)
	multiplayer.multiplayer_peer = peer
	print("hosting on port 3008")
	spawn_token()
	pass

func _on_join_pressed():
	var ip = ip_input.text
	if ip == "": ip = "127.0.0.1"
	var peer = ENetMultiplayerPeer.new()
	peer.create_client(ip, 3008)
	multiplayer.multiplayer_peer = peer
	print("Joining ", ip)
	pass

func _on_peer_connected(id:int):
	print("peer connected: ", id)
	spawn_token()
	if multiplayer.is_server():
		pass
	pass

func _on_peer_disconnected(id: int):
	print("peer disconnected: ", id)
	pass
	
func spawn_token():
	if not multiplayer.is_server():
		return
	#spawner.make_token()
