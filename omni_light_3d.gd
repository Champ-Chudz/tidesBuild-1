extends OmniLight3D

@export var player: Node3D
@export var max_range := 1000.0   # at top_y or above
@export var min_range := 20.0     # at bottom_y or below
@export var top_y := 0.0
@export var bottom_y := -200.0

func _process(_delta: float) -> void:
	if not player:
		return
	var t := clampf(inverse_lerp(top_y, bottom_y, player.global_position.y), 0.0, 1.0)
	omni_range = max_range * pow(min_range / max_range, t)
