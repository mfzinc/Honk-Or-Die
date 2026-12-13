extends Path2D

@onready var path_follow_2d: PathFollow2D = %PathFollow2D

var tween: Tween
var used = false
#var already_used = false

#func _input(event: InputEvent):
	#if not inRange: return
	#
	#if Input.is_action_just_pressed("interaction") and not used:
		#_use_rope()
	#elif Input.is_action_just_pressed("interaction") and used:
		#_leave_rope()
	#
		#
		
func _use_rope():
	#if already_used:
	if used:
		return
	
	#already_used = true
	used = true
	
	var player = get_tree().get_first_node_in_group("player")

	player.reparent(path_follow_2d, true)
	player.global_position = path_follow_2d.global_position
	player.velocity = Vector2.ZERO
	player.set_physics_process(false)
	#player.set_physics_input(false)
	
	tween = create_tween()
	tween.tween_property(path_follow_2d, "progress_ratio", 1, 0.7)
	tween.finished.connect(_leave_rope)
	


func _leave_rope(jump_off = false):
	var player = get_tree().get_first_node_in_group("player")
	var current_position = player.global_position
	
	player.reparent(get_tree().current_scene, true)
	player.global_position = current_position
	player.set_physics_process(true)
	
	player.speed_boost()

func _on_area_2d_body_shape_entered(body_rid: RID, body: Node2D, body_shape_index: int, local_shape_index: int) -> void:
	if body.is_in_group("player"):
		_use_rope()
