extends Control




func _on_server_pressed() -> void:
	HlNetworkHandler.start_server()


func _on_client_pressed() -> void:
	HlNetworkHandler.start_client()
