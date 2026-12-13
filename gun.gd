extends Node2D

const bullet_scene = preload("res://gun/bullet.tscn")

const IS_PLAYER = true

@onready var RotationOffset: Node2D = $RotationOffset
@onready var SpriteShadow: Node2D = $RotationOffset/Sprite2D/Shadow
@onready var ShootPos: Marker2D = $RotationOffset/Sprite2D/shootpos
@onready var camera: Camera2D = $Camera2D

var speed: float = 120.0
var time_between_shoot: float = 0.25
var can_shoot: bool = true
var bullets: int = 0
var max_bullets: int = 5

func _ready() -> void:
	Events.leaf_collected.connect(collect_leaf)
	$ShootTimer.wait_time = time_between_shoot

func _physics_process(delta: float) -> void:
	RotationOffset.rotation = lerp_angle(RotationOffset.rotation, (get_global_mouse_position() - global_position).angle(), 6.5*delta)
	SpriteShadow.position = Vector2(-2, 2).rotated(-RotationOffset.rotation)
	if Input.is_action_pressed("shoot") and can_shoot and bullets > 0:
		_shoot()
		can_shoot = false
		$ShootTimer.start()
		
func _shoot():
	if bullets <= 0:
		return
	var new_bullet = bullet_scene.instantiate()
	get_tree().current_scene.add_child(new_bullet)
	new_bullet.global_position = ShootPos.global_position
	new_bullet.global_rotation = ShootPos.global_rotation
	new_bullet.speed = 120.0
	bullets -= 1
	Events.leaf_used.emit()
	
#func set_damage():
	#var current_damage_to_deal = 10
	#Global.playerDamageAmount = current_damage_to_deal

func _on_shoot_timer_timeout() -> void:
	can_shoot = true
	
func collect_leaf():
	bullets = min(bullets + 1, max_bullets)
	
