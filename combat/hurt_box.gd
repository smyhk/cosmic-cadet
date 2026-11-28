class_name HurtBox extends Area2D

signal damage_applied

@export var damage: float = 10.0
@export var one_shot: bool = true

var is_active: bool = true
var to_damage: HitBox = null


func apply_damage(hitbox: HitBox) -> bool:
	var success: bool = hitbox.take_damage(damage)
	if success:
		damage_applied.emit()
		
	return success

func _on_area_entered(area: Area2D) -> void:
	if !is_active:
		return
	
	if area is HitBox:
		var success = apply_damage(area)
		
		if one_shot:
			if success:
				is_active = false
		else:
			to_damage = area
			print("Player entered")


func _on_area_exited(area: Area2D) -> void:
	if area is HitBox:
		if area == to_damage:
			to_damage = null
			print("Player exited")


func _process(_delta: float) -> void:
	if is_active && (to_damage != null):
		apply_damage(to_damage)
