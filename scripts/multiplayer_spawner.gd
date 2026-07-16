extends MultiplayerSpawner

@export var network_player: PackedScene

func _ready():

	multiplayer.peer_connected.connect(spawn_player)
	pass
func spawn_player(id:int):
	print("peer connected for multiplayer")
	if !multiplayer.is_server(): return
	print("Im gonna spawn at: ", spawn_path)
	var player:Node = network_player.instantiate()
	
	get_node(spawn_path).call_deferred("add_child", player)
	print("spawned??")

func make_token():
	print("peer connected for multiplayer")
	if !multiplayer.is_server(): return
	print("Im gonna spawn at: ", spawn_path)
	var player:Node = network_player.instantiate()
	
	get_node(spawn_path).call_deferred("add_child", player, true)
	print("spawned??")
