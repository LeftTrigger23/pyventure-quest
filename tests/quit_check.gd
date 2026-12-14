extends Node
## Opens the title screen, then the game (with recoloured characters and
## music), then asks to close the window the way the red close button does.
## The output should have no "leaked" or "still in use" warnings:
##   godot --path . res://tests/quit_check.tscn


func _ready() -> void:
	var title: Node = load("res://scenes/title.tscn").instantiate()
	add_child(title)
	await get_tree().create_timer(0.5).timeout
	title.queue_free()
	Game.delete_save(0)
	Game.new_game(0, "Tester")
	Game.level_id = "trail_station"
	add_child(load("res://scenes/main.tscn").instantiate())
	await get_tree().create_timer(1.0).timeout
	print("music playing: ", Audio.current_music)
	Game.delete_save(0)
	get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
