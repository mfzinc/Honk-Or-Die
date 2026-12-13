extends CharacterBody2D

#class AngelEnemy
class_name AngelEnemy


const speed = 50
var dir: Vector2

var is_enemy_chase: bool
var is_attacking = false

var player: CharacterBody2D
@onready var animated_sprite = $AnimatedSprite2D
var health = 50
var health_max = 50
var health_min = 0
var dead = false
var taking_damage = false
var is_roaming: bool
var damage_to_deal = 20

func _ready():
	is_enemy_chase = true
	
func _process(delta):
	Global.enemyDamageAmount = damage_to_deal
	Global.enemyDamageZone = $EnemyDealDamageArea
	
	if Global.playerAlive:
		is_enemy_chase = true
	elif !Global.playerAlive:
		is_enemy_chase = false
		
	if is_on_floor() and dead:
		damage_to_deal = 0
		await get_tree().create_timer(3).timeout
		self.queue_free()
		
	move(delta)
	handle_animation()

func move(delta):
	player = Global.playerBody
	if !dead:
		is_roaming = true
		if !taking_damage and is_enemy_chase and Global.playerAlive:
			player = Global.playerBody
			velocity = global_position.direction_to(player.global_position) * speed
			#velocity = position.direction_to(player.position) * speed
		
			
			#var distance = global_position.distance_to(player.global_position)
			#if distance > 10:
				#velocity = position.direction_to(player.position) * speed
			#else:
				#velocity = Vector2.ZERO
			
			dir.x = abs(velocity.x) / velocity.x
			
		elif taking_damage:
			var knockback_dir = position.direction_to(player.position) * -50
			velocity = knockback_dir
		elif !is_enemy_chase:
			velocity += dir * speed * delta
	elif dead:
		velocity.y += 10 * delta
		velocity.x = 0
	move_and_slide()
	
func _on_timer_timeout() -> void:
	$Timer.wait_time = choose([0.5, 0.8])
	#$Timer.wait_time = choose([1,1.5,2])
	if !is_enemy_chase:
		dir = choose([Vector2.RIGHT, Vector2.UP, Vector2.LEFT, Vector2.DOWN])
		print(dir)
		
func handle_animation():
	if dead:
		if is_roaming:
			is_roaming = false
			animated_sprite.play("death")
			set_collision_layer_value(1, true)
			set_collision_layer_value(2, false)
			set_collision_mask_value(1, true)
			set_collision_mask_value(2, false)
		
	elif is_attacking:
		return
	
	elif taking_damage:
		if animated_sprite.animation != "hurt":
			animated_sprite.play("hurt")
		#await animated_sprite.animation_finished
		await get_tree().create_timer(0.5).timeout
		taking_damage = false
		
	elif !dead:
		if animated_sprite.animation != "fly":
			animated_sprite.play("fly")
		if player != null:
			animated_sprite.flip_h = player.global_position.x < global_position.x
				
func choose(array):
	array.shuffle()
	return array.front()


func _on_enemy_hitbox_area_entered(area: Area2D) -> void:
	if area.name == "PlayerHitbox" and !dead and !is_attacking:
		var target_player = area.get_parent()
		if target_player is Player and target_player.can_take_damage:
			is_attacking = true
			animated_sprite.play("attack")
			target_player.take_damage(damage_to_deal)
			is_attacking = false
	#if area == Global.playerDamageZone and !is_attacking and !dead:
		#is_attacking = true
		#taking_damage = false
		#animated_sprite.play("attack")
		#
		#
		#var damage = Global.playerDamageAmount
		#take_damage(damage)
		#
		#await animated_sprite.animation_finished
		#is_attacking = false

func take_damage(damage):
	health -= damage
	taking_damage = true
	if health <= 0:
		health = 0
		dead = true
	print(str(self), "current health is ", health)
