extends Node2D

func _on_button_2_pressed() -> void:
	LoadingScene.load_scene("res://main.tscn")


func _on_button_pressed() -> void:
	if OS.has_feature("web"):
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		get_tree().quit()


func _on_button_3_pressed() -> void:
	LoadingScene.load_scene("res://keybind_screen.tscn")

func _ready():
	if OS.has_feature("web"):
		$Button.text = "Fullscreen"
