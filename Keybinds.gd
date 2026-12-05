extends Node

signal changed

const PATH := "user://keybinds.cfg"
# List your rebindable actions here
const ACTIONS: Array[StringName] = [&"Move_Forward", &"Move_Back", &"Move_Left", &"Move_Right", &"Activate"]

func _ready() -> void:
	load_binds()

func get_bind(action: StringName) -> InputEvent:
	for e in InputMap.action_get_events(action):
		if e is InputEventKey or e is InputEventMouseButton:
			return e
	return null

func rebind(action: StringName, event: InputEvent) -> void:
	var old := get_bind(action)
	# If another action uses this input, swap them
	for other in ACTIONS:
		if other != action and InputMap.action_has_event(other, event):
			InputMap.action_erase_event(other, event)
			if old:
				InputMap.action_add_event(other, old)
	if old:
		InputMap.action_erase_event(action, old)
	InputMap.action_add_event(action, event)
	save_binds()
	changed.emit()

func save_binds() -> void:
	var cfg := ConfigFile.new()
	for action in ACTIONS:
		cfg.set_value("input", action, InputMap.action_get_events(action))
	cfg.save(PATH)

func load_binds() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(PATH) != OK:
		return
	for action in ACTIONS:
		if cfg.has_section_key("input", action):
			InputMap.action_erase_events(action)
			for e in cfg.get_value("input", action):
				InputMap.action_add_event(action, e)

func reset_defaults() -> void:
	InputMap.load_from_project_settings()
	if FileAccess.file_exists(PATH):
		DirAccess.remove_absolute(PATH)
	changed.emit()

func get_bind_text(action: StringName) -> String:
	var e := get_bind(action)
	if e == null:
		return "Unbound"
	if e is InputEventKey and e.physical_keycode != KEY_NONE:
		var code := DisplayServer.keyboard_get_keycode_from_physical(e.physical_keycode)
		return OS.get_keycode_string(code)
	return e.as_text()
