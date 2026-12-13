extends CharacterBody2D

class_name Player


@onready var camera: Camera2D = $Camera2D
@onready var dash: GPUParticles2D = $DashParticles

signal respawned
const SPEED = 300.0
const DASH_SPEED = 500
const DASH_DURATION = 0.35
const DASH_COOLDOWN = 1
const JUMP_VELOCITY = -400.0

const coyote_time = 0.15
var coyote_timer = 0

const jump_buffer_time = 0.15
var jump_buffer_timer = 0 
const jump_pad_height = -500


var dash_timer = 0
var dash_cooldown_timer = 0
var dash_direction = 1
var is_dashing = false

var leaf_count = 0 
var health = 50
var health_max = 50
var health_min = 0
var can_take_damage: bool
var dead: bool

#var rope_jump_pending = false
var BOOST_SPEED = 450
var current_speed = SPEED

func _ready():
	add_to_group("player")
	#$Gun.visible = true
	#$Gun.can_process()
	#if Global.checkpoint_pos != Vector2(-999, -999):
		#global_position = Global.checkpoint_pos
	Global.playerBody = self
	dead = false
	can_take_damage = true
	Global.playerAlive = true
	Events.leaf_used.connect(_on_leaf_used)

func _physics_process(delta: float) -> void:
	#gravity
	if not is_on_floor():
		coyote_timer -= delta
		velocity += get_gravity() * delta
	else:
		coyote_timer = coyote_time
	if !dead:
		# Handle jump.
		if Input.is_action_just_pressed("ui_accept"):
			jump_buffer_timer = jump_buffer_time
		else:
			jump_buffer_timer -= delta
			
		if jump_buffer_timer > 0  and coyote_timer > 0:
			velocity.y = JUMP_VELOCITY
			$AnimatedSprite2D.play("jumping")
			$AudioStreamPlayer2D.play()
			jump_buffer_timer = 0
			coyote_timer = 0
			
		#if rope_jump_pending:
			#velocity.y = JUMP_VELOCITY
			#rope_jump_pending = false
		
		var direction := Input.get_axis("ui_left", "ui_right")
		
		if dash_cooldown_timer > 0:
			dash_cooldown_timer -= delta
			
		if Input.is_action_just_pressed("dash") and direction != 0:
			if dash_timer <= 0 and dash_cooldown_timer <= 0:
				dash_timer = DASH_DURATION
				dash_cooldown_timer = DASH_COOLDOWN
				dash_direction = direction
				$AudioStreamPlayer2D2.play()
		if dash_timer > 0:
			dash_timer -= delta
			velocity.x = dash_direction * DASH_SPEED
			
			dash.emitting = true
			$AnimatedSprite2D.flip_h = dash_direction < 0 
			dash.scale.x = -1 if dash_direction <0 else 1
			$AudioStreamPlayer2D2.play()
		else:
			dash.emitting = false
			if direction !=0:
			#if is_dashing:
				velocity.x = direction * current_speed
				$AnimatedSprite2D.flip_h = direction<0 
				$AnimatedSprite2D.play("running")
				#velocity.x = direction * SPEED
				#$AnimatedSprite2D.flip_h = direction<0
				#$AnimatedSprite2D.play("running")
			else:
				velocity.x = move_toward(velocity.x, 0, SPEED)
				#$AnimatedSprite2D.flip_h = direction<0
				$AnimatedSprite2D.play("idle")
			dash.emitting = false
				#$AnimatedSprite2D.flip_h = direction<0
				#dash.scale.x  = -1 if direction<0 else 1
		#else:
			#velocity.x = move_toward(velocity.x, 0, SPEED)
			#$AnimatedSprite2D.play("idle")
			#dash.emitting = false
		check_hitbox()

	move_and_slide()

func check_hitbox():
	#var hitbox_areas = $PlayerHitbox.get_overlapping_areas()
	#var damage: int
	if !can_take_damage:
		return
	var hitbox_areas = $PlayerHitbox.get_overlapping_areas()
	for hitbox in hitbox_areas:
		if hitbox == Global.enemyDamageZone:
			take_damage(Global.enemyDamageAmount)
			return
		#var hitbox = hitbox_areas.front()
		#if hitbox.get_parent() is AngelEnemy:
			#damage = Global.enemyDamageAmount
	#if can_take_damage:
		#take_damage(damage)

func handle_death_animation():
	dash.emitting = false
	
	#$Gun.hide()
	
	$AnimatedSprite2D.play("death")
	var tween = create_tween()
	
	tween.tween_property(
		camera,
		"zoom",
		Vector2(3, 3),
		2
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	#$Camera2D.zoom.x = 3
	#$Camera2D.zoom.y = 3
	await get_tree().create_timer(4).timeout
	Global.playerAlive = false
	await get_tree().create_timer(0.5).timeout
	self.queue_free()
	
	
func take_damage(damage):
	print("player received damage",damage)
	if damage != 0:
		if health > 0:
			health -= damage
			camera.trigger_shake()
			
			if health <= 0:
				health = 0
				dead = true
				can_take_damage = true
				handle_death_animation()
			take_damage_cooldown(1)

func take_damage_cooldown(wait_time):
	can_take_damage = false
	await get_tree().create_timer(wait_time).timeout
	can_take_damage = true
	
func _on_pickup_areaa_area_entered(area: Area2D) -> void:
	if area.is_in_group("leaf"):
		Events.leaf_collected.emit()
		area.queue_free()
		leaf_count = min(leaf_count + 1,5)
		print(leaf_count)
		$CanvasLayer/TextureRect/Label.text = str(leaf_count)
		
func _on_leaf_used():
	leaf_count = max(leaf_count -1, 0)
	$CanvasLayer/TextureRect/Label.text = str(leaf_count)
	
func speed_boost():
	current_speed = BOOST_SPEED
	await get_tree().create_timer(0.35).timeout
	current_speed = SPEED
