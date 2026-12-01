extends CharacterBody2D

@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var muzzle_left: Marker2D = $MuzzleLeft
@onready var muzzle_right: Marker2D = $MuzzleRight
@onready var animation_player: AnimationPlayer = $AnimationPlayer

@export var is_facing_left: bool = true
@export var fireball_speed: float = 200.0

var muzzle: Marker2D = null
var fireball_dir: Vector2 = Vector2.ZERO


func _ready() -> void:
	sprite_2d.flip_h = !is_facing_left
	
	if is_facing_left:
		muzzle = muzzle_left
		fireball_dir = Vector2.LEFT
	else:
		muzzle = muzzle_right
		fireball_dir = Vector2.RIGHT


func _physics_process(delta: float) -> void:
	# Only apply gravity if shooting enemy is in the air
	if !is_on_floor():
		velocity += get_gravity() * delta
	
	move_and_slide()


func _on_hit_box_died() -> void:
	Instancer.instance_scene_to_level(Instancer.explosion_effect_scene, global_position)
	AudioPlayer.play_sfx("explosion")
	queue_free()


func _on_hit_box_was_damaged(_amount: float) -> void:
	AudioPlayer.play_sfx("hurt")


func shoot() -> void:
	var fireball = Instancer.instance_scene_to_level(Instancer.fireball_scene, muzzle.global_position)
	AudioPlayer.play_sfx("shock")
	fireball.launch(fireball_dir, fireball_speed)


func _on_shoot_timer_timeout() -> void:
	animation_player.play("shoot")
