extends Button

@export var action: StringName

func _ready() -> void:
	set_process_input(false)
	pressed.connect(_start_listening)
	Keybinds.changed.connect(_refresh)
	_refresh()

func _start_listening() -> void:
	text = "Press a key... (Esc cancels)"
	release_focus()
	set_process_input(true)

func _input(event: InputEvent) -> void:
	var new_event: InputEvent

	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_ESCAPE:
			_stop_listening()
			get_viewport().set_input_as_handled()
			return
		new_event = InputEventKey.new()
		new_event.physical_keycode = event.physical_keycode
	elif event is InputEventMouseButton and event.pressed:
		new_event = InputEventMouseButton.new()
		new_event.button_index = event.button_index
	else:
		return

	new_event.device = -1  # match all devices
	get_viewport().set_input_as_handled()
	set_process_input(false)
	Keybinds.rebind(action, new_event)

func _stop_listening() -> void:
	set_process_input(false)
	_refresh()

func _refresh() -> void:
	var e := Keybinds.get_bind(action)
	var label := "Unbound"
	if e is InputEventKey and e.physical_keycode != KEY_NONE:
		var code := DisplayServer.keyboard_get_keycode_from_physical(e.physical_keycode)
		label = OS.get_keycode_string(code)
	elif e:
		label = e.as_text()
	text = "%s: %s" % [action.capitalize(), label]
