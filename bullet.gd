extends Node2D

@onready var Shadow: Sprite2D = $Bullet/shadow
@onready var AnimPlayer: AnimationPlayer = $Bullet/AnimationPlayer
@onready var RayCast: RayCast2D = $Bullet/RayCast2D

var speed: float = 120.0
var has_hit: bool = false

func _physics_process(delta: float) -> void:
	global_position += Vector2(1,0).rotated(global_rotation) * speed * delta
	Shadow.position = Vector2(-2,2).rotated(-rotation)
	if RayCast.is_colliding() and !has_hit:
		var collider = RayCast.get_collider()
		if collider is AngelEnemy:
			has_hit = true
			collider.take_damage(10)
			AnimPlayer.play("remove")
		#AnimPlayer.play("remove")
		#if !collider.get("IS_PLAYER"):
			#has_hit = true
			#set_damage()
			#AnimPlayer.play("remove")
	

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "remove":
		queue_free()


func _on_distance_timeout_timeout() -> void:
	if !has_hit:
		AnimPlayer.play("remove")
	queue_free()
	#set_damage()
	
func set_damage():
	var collider = RayCast.get_collider()
	if collider is AngelEnemy:
		collider.take_damage(Global.playerDamageAmount)
		#var camera = get_tree().get_first_node_in_group("Camera") as Camera2D
		#
		#if camera:
			#camera.trigger_shake()
		
	#var current_damage_to_deal = 10
	#Global.playerDamageAmount = 10
	#print("damage dealt:", Global.playerDamageAmount)
