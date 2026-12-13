extends Node

#var checkpoint_pos: Vector2 = Vector2(-999,-999)
#var previous_checkpoint_node: Sprite2D = null
var gameStarted: bool

var playerBody: CharacterBody2D

var playerAlive: bool
var playerDamageZone: Area2D
var playerDamageAmount: int

var enemyDamageZone: Area2D
var enemyDamageAmount: int


var can_shoot: bool


var speedrun_time:float = 0

signal run_finished
