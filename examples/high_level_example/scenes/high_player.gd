extends CharacterBody2D


const SPEED = 300.0

func _enter_tree():
	print("ENTERED")
	set_multiplayer_authority(name.to_int())

func _physics_process(delta: float) -> void:
	if not is_multiplayer_authority():return
	
	velocity = Input.get_vector("ui_left","ui_right","ui_up","ui_down")

	move_and_slide()
