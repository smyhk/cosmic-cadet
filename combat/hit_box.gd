class_name HitBox extends Area2D

signal died
signal was_damaged(amount: float)
signal invincibility_ended

@onready var invincibility_timer: Timer = $InvincibilityTimer

@export var max_hp: float = 100.0
var hit_points: float = 100.0

var is_invincible: bool = false


func _ready() -> void:
	hit_points = max_hp


func take_damage(amount: float) -> bool:
	var success: bool = false
	
	if amount > 0.0 && !is_invincible:
		hit_points -= amount
		success = true
		
		if hit_points <= 0.0:
			hit_points = 0.0
			died.emit()
		else:
			was_damaged.emit(amount)
	
	return success


func turn_invinvcible(seconds: float) -> void:
	if !is_invincible:
		is_invincible = true
		invincibility_timer.wait_time = seconds
		invincibility_timer.start()


func _on_invincibility_timer_timeout() -> void:
	is_invincible = false
	invincibility_ended.emit()


func heal(amount: float) -> void:
	if amount > 0.0:
		hit_points += amount
		if hit_points > max_hp:
			hit_points = max_hp


func instant_death() -> void:
	take_damage(hit_points)
