extends Node

const IP_ADRESS: String ="localhost"
const PORT: int = 42069





func start_server()-> void:

	var peer = ENetMultiplayerPeer.new()
	peer.create_server(PORT)
	multiplayer.multiplayer_peer = peer
	print("hosting")

func start_client()-> void:
	var peer = ENetMultiplayerPeer.new()
	peer.create_client(IP_ADRESS, PORT)
	multiplayer.multiplayer_peer = peer
	print("Joining ")

func _on_peer_connected(id:int):
	print("peer connected: ", id)
	if multiplayer.is_server():
		pass
	pass

func _on_peer_disconnected(id: int):
	print("peer disconnected: ", id)
	pass

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
