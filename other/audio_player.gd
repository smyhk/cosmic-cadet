extends Node

@onready var sfx_player_container: Node = $SFXPlayerContainer

var sfx_plazyers: Array = []

func _ready() -> void:
	sfx_plazyers = sfx_player_container.get_children()
