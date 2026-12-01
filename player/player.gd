class_name Player extends CharacterBody2D

signal player_died
signal item_collected(item_name: String)
signal hp_changed(max_hp: float, hp_remain: float)

@onready var hit_box: HitBox = $HitBox
@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var muzzle_left: Marker2D = $MuzzleLeft
@onready var muzzle_right: Marker2D = $MuzzleRight
@onready var shoot_cooldown: Timer = $ShootCooldown
@onready var hurt_animation: AnimationPlayer = $HurtAnimation
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var remote_transform_2d: RemoteTransform2D = $RemoteTransform2D

var speed: float = 100.0
var jump_velocity: float = -300.0
var slow_down_delta: float = 10.0
var projectile_speed: float = 300.0
var invincibility_duration: float = 3.0
var double_jump_velocity: float = -250.0

var can_move: bool = true
var can_shoot: bool = true
var is_shooting: bool = false
var is_facing_left: bool = false
var can_double_jump: bool = true
var is_gun_unlocked: bool = false
var is_double_jump_unlocked: bool = false


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("shoot") && is_gun_unlocked:
		if !is_shooting && is_on_floor() && can_shoot:
			is_shooting = true
			animation_player.play("shoot")


func _physics_process(delta: float) -> void:
	# Only apply gravity if player is in the air
	if !is_on_floor():
		velocity += get_gravity() * delta
	
	# Only jump if on a floor surface
	if Input.is_action_just_pressed("jump") && can_move:
		if is_on_floor():
			jump(jump_velocity)
		elif is_double_jump_unlocked && can_double_jump:
			jump(double_jump_velocity)
			can_double_jump = false
	
	# Player movement
	var direction: float = Input.get_axis("move_left", "move_right")
	
	# Disable movement when player is shooting or immobilized
	if is_shooting || !can_move:
		direction = 0.0
		
	var is_moving: bool = (direction < 0.0) || (direction > 0.0)
	
	if is_moving:
		velocity.x = speed * direction
	else:
		# Creates sliding effect when stop moving
		velocity.x = move_toward(velocity.x, 0.0, slow_down_delta)
	
	# Used to determine if player jumped or fell from a height
	var was_on_floor: bool = is_on_floor()
	
	move_and_slide()
	
	# Indicates player jumped or fell if both true
	if !was_on_floor && is_on_floor():
		Instancer.instance_scene_to_level(Instancer.dust_effect_scene,
		global_position)
		AudioPlayer.play_sfx("land")
	
	if is_double_jump_unlocked:
		if is_on_floor() && !can_double_jump:
			can_double_jump = true
	
	if is_moving:
		is_facing_left = direction < 0.0
		sprite_2d.flip_h = is_facing_left
	
	# Play animation based off player's movement state
	if !is_shooting:
		if is_on_floor():
			if is_moving:
				animation_player.play("run")
			else:
				animation_player.play("idle")
		else:
			if velocity.y < 0.0:
				animation_player.play("jump")
			elif velocity.y > 0.0:
				animation_player.play("fall")


func jump(force: float) -> void:
	velocity.y = force
	is_shooting = false


func shoot() -> void:
	var muzzle_position = muzzle_left.global_position if is_facing_left else muzzle_right.global_position
	
	var laser_bolt = Instancer.instance_scene_to_level(Instancer.laser_effect_scene, muzzle_position)
	
	var laser_direction = Vector2.LEFT if is_facing_left else Vector2.RIGHT
	
	laser_bolt.launch(laser_direction, projectile_speed)
	
	can_shoot = false
	is_shooting = Input.is_action_pressed("shoot")
	shoot_cooldown.start()
	AudioPlayer.play_sfx("laser_shoot")


func _on_shoot_cooldown_timeout() -> void:
	can_shoot = true
	
	if is_shooting && Input.is_action_pressed("shoot"):
		shoot()
	else:
		is_shooting = false


func _on_hit_box_died() -> void:
	Instancer.instance_scene_to_level(Instancer.big_explosion_effect_scene, global_position)
	hp_changed.emit(hit_box.max_hp, hit_box.hit_points)
	player_died.emit()
	AudioPlayer.play_sfx("explosion")
	queue_free()


func _on_hit_box_was_damaged(_amount: float) -> void:
	hit_box.turn_invinvcible(invincibility_duration)
	hurt_animation.play("hurt")
	hp_changed.emit(hit_box.max_hp, hit_box.hit_points)
	AudioPlayer.play_sfx("hurt")


func _on_hit_box_invincibility_ended() -> void:
	hurt_animation.stop()


func collect_item(item_name: String) -> void:
	match item_name:
		"gun_item":
			is_gun_unlocked = true
		"double_jump_item":
			is_double_jump_unlocked = true
		"health_pack_item":
			var heal_amount: float = 10.0
			hit_box.heal(heal_amount)
			hp_changed.emit(hit_box.max_hp, hit_box.hit_points)
	
	item_collected.emit(item_name)
	AudioPlayer.play_sfx("pickup")


func immobilize() -> void:
	can_move = false
	hit_box.turn_invinvcible(99.0)
	
