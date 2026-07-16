extends Node2D
var dragging := false
var drag_offset := Vector2.ZERO
var current_dragger_id := 0

var pending_drag := false
var pending_drag_start_pos := Vector2.ZERO

@onready var label: Label = $Label

@onready var area: Area2D = $Area2D
@onready var synchronizer: MultiplayerSynchronizer = $MultiplayerSynchronizer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print("Icon path: ", get_path())
	print("Synchronizer path: ", $MultiplayerSynchronizer.get_path())
	print("Synchronizer root: ", $MultiplayerSynchronizer.root_path)
	
	#area.input_event.connect(_on_area_input_event)
	#area.mouse_entered.connect(_on_mouse_entered)
	#area.mouse_exited.connect(_on_mouse_exited)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	label.text = str(current_dragger_id) + " - " + str(is_multiplayer_authority())
	if not dragging:
		return
	# Move the icon to follow the mouse
	global_position = get_global_mouse_position() + drag_offset

	


# inputs here:

func _on_area_input_event(_viewport, event: InputEvent, _shape_idx):
	
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				if not is_multiplayer_authority():
					#not the owner, so request authority from server
					pending_drag_start_pos =get_global_mouse_position()
					pending_drag = true
					rpc_id(1, "_request_drag_ownership", multiplayer.get_unique_id())
				else:
					#owner already so can drag
					start_drag(get_global_mouse_position())
			else:
				#mouse release
				if dragging:
					print("4.1")
					stop_drag()
				elif pending_drag:
					print("4.2")
					pending_drag = false
					rpc_id(1, "_cancel_drag_ownership", multiplayer.get_unique_id())

func start_drag(mouse_global_pos: Vector2):
	print("3")
	dragging=true
	drag_offset = global_position - mouse_global_pos
	#if synchronizer:
		#synchronizer.set_multiplayer_authority(multiplayer.get_unique_id())

func stop_drag():
	dragging = false
	print("releasing drag1")
	rpc_id(1, "_release_drag_ownership")
	current_dragger_id=0
	set_multiplayer_authority(1)#server has it so it can give others authority again
	synchronizer.set_multiplayer_authority(1)


#authority stuff serverside
@rpc("any_peer", "call_remote")
func _request_drag_ownership(peer_id: int):
	if not multiplayer.is_server():
		return
	
	#make sure only 1 person is dragging
	if current_dragger_id == 0:
		current_dragger_id = peer_id
		set_multiplayer_authority(peer_id)
		synchronizer.set_multiplayer_authority(peer_id)
		rpc_id(peer_id, "_on_drag_ownership_granted", peer_id)
		print("granted ownership to peer ", peer_id)

@rpc("any_peer","call_local")
func _release_drag_ownership():
	print("releasing drag2")
	if not multiplayer.is_server():
		return
	current_dragger_id=0
	set_multiplayer_authority(1)#server has it so it can give others authority again
	synchronizer.set_multiplayer_authority(1)
	print("released drag ownership back to the server")

@rpc("authority","call_remote")
func _on_drag_ownership_granted(peer_id: int):
	print("test")
	if peer_id != multiplayer.get_unique_id(): return
	print("on granted ", pending_drag)
	current_dragger_id = peer_id
	set_multiplayer_authority(peer_id)
	synchronizer.set_multiplayer_authority(peer_id)
	if pending_drag:
		pending_drag=false
		start_drag(get_global_mouse_position())

@rpc("any_peer","call_local")
func _cancel_drag_ownership(peer_id:int):
	if not multiplayer.is_server():
		return
	if current_dragger_id == peer_id:
		current_dragger_id = 0
		set_multiplayer_authority(1)
		print("canceled pending drag from peer ", peer_id)
#cursor decor
func _on_mouse_entered():
	if is_multiplayer_authority() or current_dragger_id == 0:
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)

func _on_mouse_exited():
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)
