extends Label3D

func _ready() -> void:
	Keybinds.changed.connect(_refresh)
	_refresh()

func _refresh() -> void:
	text = "Press %s to put down loot\nLoot down: %d" % [Keybinds.get_bind_text(&"Activate"), Global.lootInBoat]
