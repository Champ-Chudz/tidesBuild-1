extends Label3D

func _process(_delta: float) -> void:
	text = "Press %s to put down loot\nLoot down: %d" % [Keybinds.get_bind_text(&"Activate"), Global.lootInBoat]
