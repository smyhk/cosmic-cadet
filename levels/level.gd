class_name Level extends Node2D

@onready var player: Player = $Player
@onready var hud: HUD = $UILayer/HUD
@onready var game_camera: Camera2D = $GameCamera


func _ready() -> void:
	player.remote_transform_2d.remote_path = game_camera.get_path()
	
	player.hp_changed.connect(_on_player_hp_changed)
	
	hud.set_health_bar_values(player.hit_box.max_hp, player.hit_box.hit_points)

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("quit"):
		get_tree().quit()
	
	if Input.is_action_just_pressed("reset_game"):
		get_tree().reload_current_scene()


func _on_player_hp_changed(max_hp: float, hp_remain: float) -> void:
	hud.set_health_bar_values(max_hp, hp_remain)
