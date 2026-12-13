extends Node
## Opens the title screen with music, then asks to close the window the way
## the red close button does. Run and check the output for leak warnings:
##   godot --path . res://tests/quit_check.tscn


func _ready() -> void:
	add_child(load("res://scenes/title.tscn").instantiate())
	await get_tree().create_timer(1.0).timeout
	print("music playing: ", Audio.current_music)
	get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
