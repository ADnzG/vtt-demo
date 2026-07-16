extends MultiplayerSpawner

@export var network_player: PackedScene

func _ready():
	multiplayer.peer_connected.connect(spawn_player)
	
func spawn_player(id:int):
	print("peer connected for multiplayer")
	if !multiplayer.is_server(): return
	print("Im gonna spawn")
	var player:Node = network_player.instantiate()
	player.name = str(id)
	
	get_node(spawn_path).call_deferred("add_child", player)
	print("spawned??")
