extends Node2D

const leaf_scene = preload("res://leaf/leaf.tscn")

@export var leaf_count: int = 4
@export var spawn_area: Rect2 = Rect2(Vector2(-300, 0), Vector2(350, 0))
@export var player: Node2D
@export var respawn_delay: float = 2


func _ready() -> void:
	Events.leaf_collected.connect(func(): spawn_leaves(1))	
	spawn_leaves(leaf_count)

func _on_player_collected():
	await get_tree().create_timer(respawn_delay).timeout
	spawn_leaves(1)
	

func spawn_leaves(amount: int) -> void:
	for i in range(amount):
		var new_leaf = leaf_scene.instantiate()
		
		var random_x = randf_range(spawn_area.position.x, spawn_area.end.x)
		var random_y = randf_range(spawn_area.position.y, spawn_area.end.y)
		new_leaf.position = Vector2(random_x, random_y)
		await get_tree().create_timer(respawn_delay).timeout
		add_child(new_leaf)
